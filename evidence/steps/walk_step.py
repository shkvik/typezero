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
    are.

    A walk with a `name` of its own is a walk of short programs: it stops at the length
    its bounds give and claims nothing about longer programs, so positions that are
    left unwalked do not fail it."""

    def __init__(
        self, groups: Sequence[Group], bounds: Bounds, name: str = "", about: str = ""
    ) -> None:
        self.groups = list(groups)
        self.bounds = bounds
        self.short = name != ""
        self.name = name or f"walk-{self.groups[-1].name}"
        self.about = about or f"no hole in: {self.groups[-1].about}"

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
        if self.short:
            note += f", programs of up to {len(result.levels)} statements"
        elif result.left != 0:
            note += f", {result.left} positions left unwalked"
        whole = not result.holes and (self.short or result.left == 0)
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


def mix_step(groups: Sequence[Group], bounds: Bounds) -> WalkStep:
    """The walk of short programs with a group after `switch` and the first five."""
    last = groups[-1]
    about = f"no hole in short programs with branches and loops and: {last.about}"
    return WalkStep(groups, bounds, f"mix-{last.name}", about)


def late_step(groups: Sequence[Group], bounds: Bounds) -> WalkStep:
    """The walk of short programs with the groups after `switch` all together."""
    about = "no hole in short programs with the groups after switch all together"
    return WalkStep(groups, bounds, "mix-late", about)


def all_step(groups: Sequence[Group], bounds: Bounds) -> WalkStep:
    """The walk of short programs with every group at once."""
    about = "no hole in short programs with every group of moves at once"
    return WalkStep(groups, bounds, "mix-all", about)
