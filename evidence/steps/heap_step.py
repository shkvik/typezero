"""A step that makes a read of freed memory crash.

Now such a read shows only as a wrong number, and only when other data took the freed
block. On a heap that takes a freed block away from the process, the read crashes at once.

Only designed: `run` shows how the check goes, the methods it calls are stubs.
"""

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step


class HeapStep(Step):
    name = "heap"
    about = "no accepted program reads memory that was freed"

    def run(self, run: Run) -> Outcome:
        programs = self.accepted_programs(run)
        crashed = [program for program in programs if self.crashes(run, program)]
        note = f"{len(programs)} programs on the strict heap, {len(crashed)} crashed"
        return Outcome(Status.PASSED if not crashed else Status.FAILED, note)

    def accepted_programs(self, run: Run) -> list[str]:
        """The programs the walk steps built and ran."""
        raise NotImplementedError("the walk does not keep the programs it ran")

    def crashes(self, run: Run, program: str) -> bool:
        """Builds the program for the strict heap and runs it."""
        raise NotImplementedError(
            "the runtime has no heap that takes a freed block away"
        )
