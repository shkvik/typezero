"""A step that proves the rules on a model of the language and compares the compiler with it.

node judges only the programs the compiler accepted. The model (evidence/model, in Lean)
answers for every program, so the refusals are checked too. First Lean checks the proof:
a program that the model accepts makes no memory error. Then random programs are given to
the compiler and to the model. A program that the compiler accepts and that the model can
make fail is a hole. A program that only the compiler refuses shows where it is stricter
than it has to be. Every seed goes seven times: with plain calls, with the calls written in many
ways (model/ways.py), with arrays of looks (model/lists.py), twice as pieces of a module, with
functions and constants that all of them see (model/shared.py), and twice as such pieces where
freeing a value runs code (model/guarded.py). Pieces are slow to run, so most of them are only
checked.
"""

import subprocess
import sys
from collections.abc import Iterator
from pathlib import Path

from model.build import kLean
from model.compare import Comparison, kRefused, played, Report
from model.guarded import GuardComparison
from model.lists import ListComparison
from model.meter import FileMeter, Meter
from model.shared import SharedComparison
from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step

kAnswers = 6
kSharedAnswers = 3
kMostRefused = 1  # seed 10: functions that call each other change what a constant looks into
kSharedRunPart = 20  # one program of so many is built and run when it is a piece of a module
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
        run_part = self.programs // kSharedRunPart
        # the model, the compiler and the runs answer for every program
        meter = FileMeter(self.seeds * (13 * self.programs + 6 * run_part))
        holes = 0
        looser = 0
        stricter = 0
        troubles = 0
        refused = 0
        others = 0
        for seed in range(1, self.seeds + 1):
            for said, name, report in self.reports(Path(run.compiler), seed, run_part, meter):
                holes += report.count("HOLE")
                looser += report.count("looser")
                stricter += report.count("stricter") + report.count("stricter because of the way")
                own = [one for one in report.troubles if one.startswith(kRefused)]
                refused += len(own)
                troubles += len(report.troubles) - len(own)
                others += report.others()
                run.say(f"seed {seed}, {said}: {len(report.programs)} programs, "
                        f"{holes} holes so far")
                self.keep(run, f"seed{seed}{name}", report.shown("HOLE", 20) + report.troubles)
        count = self.seeds * (5 * self.programs + 2 * run_part)
        note = (
            f"proved; {count} programs, {holes} holes, "
            f"{troubles} fail when run, {refused} refused by the memory check, "
            f"{looser} looser, {stricter} stricter"
        )
        if others:
            note += f", {others} with other errors"
        is_fine = holes == 0 and troubles == 0 and others == 0 and refused <= kMostRefused
        return Outcome(Status.PASSED if is_fine else Status.FAILED, note)

    def reports(self, tz: Path, seed: int, run_part: int,
                meter: Meter) -> Iterator[tuple[str, str, Report]]:
        """The comparisons of one seed: how the programs are written, the name, the answers."""
        plain = Comparison(tz, seed, self.programs, kAnswers, False, meter)
        yield "plain calls", "", played(plain, True)
        ways = Comparison(tz, seed, self.programs, kAnswers, True, meter)
        yield "many ways to call", "-ways", played(ways, True)
        lists = ListComparison(tz, seed, self.programs, kAnswers, False, meter)
        yield "arrays of looks", "-lists", played(lists, True)
        for kind, said, name in (
            (SharedComparison, "pieces of a module", "-shared"),
            (GuardComparison, "pieces with guards", "-guarded"),
        ):
            pieces = kind(tz, seed, self.programs, kSharedAnswers, False, meter)
            yield f"{said}, checked", name, played(pieces, False)
            again = kind(tz, seed + self.seeds, run_part, kSharedAnswers, False, meter)
            yield f"{said}, run", f"{name}-run", played(again, True)

    def keep(self, run: Run, name: str, found: list[str]) -> None:
        """Writes what was found next to the other files of the run."""
        if found:
            path = Path(run.folder(self.name)) / f"{name}.txt"
            path.write_text("\n\n".join(found), encoding="utf-8")
