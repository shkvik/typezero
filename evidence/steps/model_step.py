"""A step that proves the rules on a model of the language and compares the compiler with it.

node judges only the programs the compiler accepted. The model (evidence/model, in Lean)
answers for every program, so the refusals are checked too. First Lean checks the proof:
a program that the model accepts makes no memory error. Then random programs are given to
the compiler and to the model. A program that the compiler accepts and that the model can
make fail is a hole. A program that only the compiler refuses shows where it is stricter
than it has to be. Every seed goes twice: with plain calls, and with the calls written in many
ways (model/ways.py).
"""

import subprocess
import sys
from pathlib import Path

from model.build import kLean
from model.compare import compared
from model.meter import FileMeter
from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step

kAnswers = 6
kBuild = Path(__file__).resolve().parent.parent / "model" / "build.py"


class ModelStep(Step):
    name = "model"
    about = "the rules are proved on a model, and the compiler accepts nothing that fails there"

    def __init__(self, programs: int, seeds: int) -> None:
        self.programs = programs
        self.seeds = seeds

    def run(self, run: Run) -> Outcome:
        if not kLean.exists():
            raise NotImplementedError(f"Lean is not here: {kLean}")
        proved = subprocess.run([sys.executable, str(kBuild)], capture_output=True, text=True)
        if proved.returncode != 0:
            return Outcome(Status.FAILED, "the proof does not pass: " + proved.stdout[-200:])
        kinds = [False, True]
        # the model, the compiler and the runs answer for every program
        meter = FileMeter(3 * self.programs * self.seeds * len(kinds))
        holes = 0
        looser = 0
        stricter = 0
        troubles = 0
        others = 0
        for seed in range(1, self.seeds + 1):
            for has_ways in kinds:
                report = compared(Path(run.compiler), seed, self.programs, kAnswers, True, has_ways,
                                  meter)
                holes += report.count("HOLE")
                looser += report.count("looser")
                stricter += report.count("stricter") + report.count("stricter because of the way")
                troubles += len(report.troubles)
                others += report.others()
                said = "many ways to call" if has_ways else "plain calls"
                run.say(f"seed {seed}, {said}: {self.programs} programs, {holes} holes so far")
                self.keep(run, f"seed{seed}{'-ways' if has_ways else ''}",
                          report.shown("HOLE", 20) + report.troubles)
        count = self.programs * self.seeds * len(kinds)
        note = (
            f"proved; {count} programs, {holes} holes, "
            f"{troubles} fail when run, {looser} looser, {stricter} stricter"
        )
        if others:
            note += f", {others} with other errors"
        is_fine = holes == 0 and troubles == 0 and others == 0
        return Outcome(Status.PASSED if is_fine else Status.FAILED, note)

    def keep(self, run: Run, name: str, found: list[str]) -> None:
        """Writes what was found next to the other files of the run."""
        if found:
            path = Path(run.folder(self.name)) / f"{name}.txt"
            path.write_text("\n\n".join(found), encoding="utf-8")
