"""A step that counts the kinds of statements and expressions the walk touches.

Only designed: `run` shows how the check goes, the methods it calls are stubs.
"""

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step


class KindsStep(Step):
    name = "kinds"
    about = "the walk touches every kind of statement and expression the check knows"

    def run(self, run: Run) -> Outcome:
        known = self.known_kinds(run)
        walked = self.walked_kinds(run)
        note = f"{len(walked & known)} of {len(known)} kinds walked"
        missed = sorted(known - walked)
        if missed:
            return Outcome(Status.FAILED, f"{note}; not walked: {', '.join(missed)}")
        return Outcome(Status.PASSED, note)

    def known_kinds(self, run: Run) -> set[str]:
        """The names in StmtKind and ExprKind, read from the sources of the compiler."""
        raise NotImplementedError("the kinds are not read from the compiler yet")

    def walked_kinds(self, run: Run) -> set[str]:
        """The kinds the ownership check met in the programs of the walk steps."""
        raise NotImplementedError("the compiler cannot say which kinds it walked")
