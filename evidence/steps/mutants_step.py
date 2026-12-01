"""A step that checks the walk itself.

"0 holes" means nothing if the walk is blind. So the walk is run on compilers with one
rule switched off: it has to find a hole in every one of them. The walk of a mutant stops
after the first level that has a hole.
"""

import os

from alphabet.order import mixed_with, walked_with
from mutants.builder import BuildFailed, built
from mutants.order import kMutants
from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step
from walk.bounds import Bounds
from walk.report import written
from walk.walker import Walker


class MutantsStep(Step):
    name = "mutants"
    about = (
        "the walk is not blind: it finds holes in compilers with a rule switched off"
    )

    def __init__(self, bounds: Bounds) -> None:
        self.bounds = bounds

    def run(self, run: Run) -> Outcome:
        out = run.folder(self.name)
        caught: list[str] = []
        for mutant in kMutants:
            try:
                compiler = built(mutant, run.root, run.compiler, out)
            except BuildFailed as trouble:
                return Outcome(Status.FAILED, f"{mutant.name}: {trouble}")
            folder = os.path.join(out, mutant.name, "walk")
            groups = walked_with(mutant.group)
            if mutant.mixed:
                groups = mixed_with(mutant.group)
            walker = Walker(groups, self.bounds, compiler, folder, run.say)
            result = walker.walk(enough=lambda found: len(found.holes) > 0)
            written(result, walker.moves, folder)
            if not result.holes:
                return Outcome(
                    Status.FAILED, f"{mutant.name} is not caught: {mutant.what}"
                )
            level = len(result.levels)
            caught.append(f"{mutant.name} ({len(result.holes)} holes at level {level})")
        note = f"{len(caught)} caught of {len(kMutants)}: " + ", ".join(caught)
        return Outcome(Status.PASSED, note)
