"""The frame of the evidence pipeline: a step, its outcome and the run in order.

A step checks one thing and answers with an outcome. A step that is only designed raises
NotImplementedError with a line that says what is missing; the run shows it as "todo" and
goes on. A step that fails stops the run, unless the run is told to keep going.
"""

import os
import time
from abc import ABC, abstractmethod
from collections.abc import Sequence
from dataclasses import dataclass, field
from enum import Enum


class Status(Enum):
    PASSED = "ok"
    FAILED = "FAIL"
    TODO = "todo"
    SKIPPED = "skip"


@dataclass
class Outcome:
    status: Status
    note: str
    facts: dict[str, int] = field(default_factory=dict[str, int])
    rules: set[str] = field(default_factory=set[str])
    step: str = ""
    seconds: float = 0.0


@dataclass
class Run:
    """What every step is given: where things are and what the steps before it found."""

    root: str
    compiler: str
    out: str
    done: list[Outcome] = field(default_factory=list[Outcome])

    def folder(self, step: str) -> str:
        """The folder a step keeps its files in."""
        path = os.path.join(self.out, step)
        os.makedirs(path, exist_ok=True)
        return path


class Step(ABC):
    name: str
    about: str

    @abstractmethod
    def run(self, run: Run) -> Outcome:
        """Checks one thing. Raises NotImplementedError while the step is only designed."""


def row_of(number: int, outcome: Outcome) -> str:
    spent = f"{outcome.seconds:.0f} s"
    return (
        f"{number:>2}  {outcome.step:<15} {outcome.status.value:<5} "
        f"{spent:>5}  {outcome.note}"
    )


def run_steps(steps: Sequence[Step], run: Run, keep_going: bool) -> int:
    """Runs the steps in order and prints a row for each. Returns the exit code."""
    stopped = False
    rows: list[str] = []
    for number, step in enumerate(steps, 1):
        started = time.time()
        if stopped:
            outcome = Outcome(Status.SKIPPED, "a step before it failed")
        else:
            try:
                outcome = step.run(run)
            except NotImplementedError as missing:
                outcome = Outcome(Status.TODO, str(missing))
        outcome.step = step.name
        outcome.seconds = time.time() - started
        run.done.append(outcome)
        rows.append(row_of(number, outcome))
        print(rows[-1], flush=True)
        if outcome.status is Status.FAILED and not keep_going:
            stopped = True
    counts = {status: 0 for status in Status}
    for outcome in run.done:
        counts[outcome.status] += 1
    rows.append("")
    rows.append(
        f"passed {counts[Status.PASSED]}, failed {counts[Status.FAILED]}, "
        f"not made yet {counts[Status.TODO]}, skipped {counts[Status.SKIPPED]}"
    )
    print(rows[-1])
    with open(os.path.join(run.out, "pipeline.txt"), "w", encoding="utf-8") as report:
        for row in rows:
            print(row, file=report)
    return 1 if counts[Status.FAILED] > 0 else 0
