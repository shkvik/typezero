"""A step that counts the rules of the ownership check the walk reaches."""

from alphabet.order import kGroups
from alphabet.rules import kRules
from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step


class RulesStep(Step):
    """The count may only grow: `at_least` is raised each time a new group of moves is
    made. The goal is every rule in kRules."""

    name = "rules"
    about = "the walk reaches no fewer rules of the ownership check than before"

    def __init__(self, at_least: int) -> None:
        self.at_least = at_least

    def run(self, run: Run) -> Outcome:
        aimed = {
            rule for group in kGroups for move in group.moves for rule in move.rules
        }
        orphans = sorted(set(kRules) - aimed)
        if orphans:
            return Outcome(Status.FAILED, "no move aims at: " + ", ".join(orphans))
        walked = [outcome for outcome in run.done if outcome.step.startswith("walk-")]
        if all(outcome.status is Status.TODO for outcome in walked):
            return Outcome(Status.SKIPPED, "no walk step ran before it")
        reached: set[str] = set()
        for outcome in walked:
            reached |= outcome.rules & set(kRules)
        note = f"{len(reached)} of {len(kRules)} rules reached"
        if len(reached) < self.at_least:
            return Outcome(Status.FAILED, f"{note}, it was {self.at_least}")
        return Outcome(Status.PASSED, note, {"reached": len(reached)}, reached)
