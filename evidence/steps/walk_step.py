"""A step that walks the states of the ownership check with some groups of moves."""

from collections.abc import Sequence

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step
from walk.bounds import Bounds
from walk.group import Group
from walk.report import written
from walk.walker import Walker


class WalkStep(Step):
    """The last group is the new one; the groups before it were walked by the steps
    before, and are walked here together with it. alphabet/order.py says which they
    are."""

    def __init__(self, groups: Sequence[Group], bounds: Bounds) -> None:
        self.groups = list(groups)
        self.bounds = bounds
        self.name = f"walk-{self.groups[-1].name}"
        self.about = f"no hole in: {self.groups[-1].about}"

    def run(self, run: Run) -> Outcome:
        self.refuse_unready()
        folder = run.folder(self.name)
        walker = Walker(self.groups, self.bounds, run.compiler, folder, run.say)
        result = walker.walk(lambda found: written(found, walker.moves, folder))
        facts = {
            "positions": result.positions,
            "pairs": result.pairs,
            "run": result.accepted,
            "holes": len(result.holes),
            "left": result.left,
        }
        note = (
            f"{result.positions} positions, {result.pairs} pairs, "
            f"{result.accepted} programs run, {len(result.holes)} holes"
        )
        if result.left != 0:
            note += f", {result.left} positions left unwalked"
        whole = not result.holes and result.left == 0
        status = Status.PASSED if whole else Status.FAILED
        return Outcome(status, note, facts, set(result.rejected))

    def refuse_unready(self) -> None:
        """Stops the step while the walk cannot make some of its moves."""
        last = self.groups[-1]
        missing = [move.name for move in last.moves if not move.ready]
        if missing:
            raise NotImplementedError("moves not made yet: " + ", ".join(missing))
        before = [group.name for group in self.groups[:-1] if not group.ready()]
        if before:
            raise NotImplementedError("groups not made yet: " + ", ".join(before))
