"""A step that checks that the printed state is complete.

The walk takes two programs with one printed state for one position and walks on from
only one of them. That is right only if the answer of the compiler depends on nothing
but the state. If two ways to one position get different answers to one next statement,
the state misses a fact, and the walk has cut off positions it had to walk.

Only designed: `run` shows how the check goes, the methods it calls are stubs.
"""

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step


class StateStep(Step):
    name = "state"
    about = "the printed state holds everything the answer of the compiler depends on"

    def run(self, run: Run) -> Outcome:
        twins = self.twins(run)
        split = 0
        for first, second in twins:
            for statement in self.next_statements(first):
                one = self.answer(run, first, statement)
                other = self.answer(run, second, statement)
                if one != other:
                    split += 1
        note = f"{len(twins)} pairs of ways to one position, {split} answered apart"
        return Outcome(Status.PASSED if split == 0 else Status.FAILED, note)

    def twins(self, run: Run) -> list[tuple[str, str]]:
        """Pairs of programs the walk reached by different ways and took for one position."""
        raise NotImplementedError("the walk does not keep the second way to a position")

    def next_statements(self, program: str) -> list[str]:
        """Every statement the moves allow after the program."""
        raise NotImplementedError("the next statements of a program are not listed yet")

    def answer(self, run: Run, program: str, statement: str) -> str:
        """What the compiler says to the program with the statement added: its state after
        it, or the code of the error."""
        raise NotImplementedError("one program is not checked outside a walk yet")
