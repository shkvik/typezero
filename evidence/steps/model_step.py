"""A step that compares the compiler with a model of the language.

node judges only the programs the compiler accepted. A model of the core of the language
(planned in Lean) answers for every program, so the refusals are checked too: a program
the compiler accepts and the model refuses is a hole, and a program the compiler refuses
and the model accepts shows where the compiler is stricter than it has to be.

Only designed: `run` shows how the check goes, the methods it calls are stubs.
"""

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step


class ModelStep(Step):
    name = "model"
    about = "the compiler accepts nothing the model of the language refuses"

    def run(self, run: Run) -> Outcome:
        programs = self.walked_programs(run)
        holes = 0
        strict = 0
        for program in programs:
            compiler = self.compiler_accepts(run, program)
            model = self.model_accepts(run, program)
            if compiler and not model:
                holes += 1
            if model and not compiler:
                strict += 1
        note = (
            f"{len(programs)} programs, {holes} accepted against the model, "
            f"{strict} refused though the model accepts"
        )
        return Outcome(Status.PASSED if holes == 0 else Status.FAILED, note)

    def walked_programs(self, run: Run) -> list[str]:
        """Every program of the walk steps, the refused ones too."""
        raise NotImplementedError("the walk does not keep the programs it checked")

    def compiler_accepts(self, run: Run, program: str) -> bool:
        raise NotImplementedError("one program is not checked outside a walk yet")

    def model_accepts(self, run: Run, program: str) -> bool:
        """Asks the model whether the program can ever touch freed memory."""
        raise NotImplementedError("there is no model of the language yet")
