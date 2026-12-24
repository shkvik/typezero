"""A step that runs every program of strings up to a number of statements.

The ownership check does not follow strings, so the walk of the other steps, which merges
programs by the state the compiler prints, cannot be used for them. This step runs every
program made of the statements in texts/moves.py, up to `depth` statements: the compiler
has to accept each, and each has to print what node prints, on the strict heap and
without a lost string.
"""

import itertools
import os
import time
from concurrent.futures import ThreadPoolExecutor

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step
from texts.judge import Judge, Program
from texts.moves import kMoves, shown

kBatch = 400
kSlots = 10
kToldEvery = 100
kShown = 20


def programs_of(depth: int) -> list[Program]:
    """Every program of at most `depth` statements, the shortest first."""
    moves = range(len(kMoves))
    found: list[Program] = []
    for length in range(depth + 1):
        found.extend(itertools.product(moves, repeat=length))
    return found


class TextsStep(Step):
    name = "texts"

    def __init__(self, depth: int) -> None:
        self.depth = depth
        self.about = (
            f"no hole in: every program of strings of at most {depth} statements"
        )

    def run(self, run: Run) -> Outcome:
        folder = run.folder(self.name)
        programs = programs_of(self.depth)
        batches = [
            programs[start : start + kBatch]
            for start in range(0, len(programs), kBatch)
        ]
        judges = [Judge(run.compiler, folder, slot) for slot in range(kSlots)]
        judged_batches = itertools.count(1)
        begun = time.monotonic()

        def judged(slot: int) -> list[tuple[Program, str]]:
            holes: list[tuple[Program, str]] = []
            for batch in batches[slot::kSlots]:
                failures = judges[slot].failures(batch)
                for moves, failure in zip(batch, failures):
                    if failure is not None:
                        holes.append((moves, failure))
                        run.say(f"{shown(moves)}: {failure}")
                done = next(judged_batches)
                if done % kToldEvery == 0:
                    spent = time.monotonic() - begun
                    run.say(f"{done} of {len(batches)} files, {spent:.0f} s")
            return holes

        with ThreadPoolExecutor(kSlots) as pool:
            found = [
                hole for holes in pool.map(judged, range(kSlots)) for hole in holes
            ]
        found.sort(key=lambda hole: (len(hole[0]), hole[0]))
        self.report(folder, len(programs), found)
        facts = {"programs": len(programs), "holes": len(found)}
        note = f"{len(programs)} programs run, {len(found)} holes"
        status = Status.PASSED if not found else Status.FAILED
        return Outcome(status, note, facts)

    def report(self, folder: str, count: int, holes: list[tuple[Program, str]]) -> None:
        rows = [
            f"statements {len(kMoves)}, at most {self.depth} in a program",
            f"programs {count}, holes {len(holes)}",
            "",
        ]
        for moves, failure in holes[:kShown]:
            rows.append(failure)
            rows.append("    " + shown(moves))
        path = os.path.join(folder, "report.txt")
        with open(path, "w", encoding="utf-8", newline="") as file:
            file.write("\n".join(rows) + "\n")
