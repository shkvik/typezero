"""Runs the steps in order.

A step that is only designed is shown as "todo", and the run goes on. A step that fails
stops the run: the steps after it are skipped, unless the run is told to keep going.
"""

import os
import time
from collections.abc import Sequence

from pipeline.outcome import Outcome, Status
from pipeline.run import Run
from pipeline.step import Step


def row_of(number: int, outcome: Outcome) -> str:
    spent = f"{outcome.seconds:.0f} s"
    return (
        f"{number:>2}  {outcome.step:<15} {outcome.status.value:<5} "
        f"{spent:>5}  {outcome.note}"
    )


def outcome_of(step: Step, run: Run, stopped: bool) -> Outcome:
    if stopped:
        return Outcome(Status.SKIPPED, "a step before it failed")
    try:
        return step.run(run)
    except NotImplementedError as missing:
        return Outcome(Status.TODO, str(missing))


def run_steps(steps: Sequence[Step], run: Run, keep_going: bool) -> int:
    """Runs the steps and prints a row for each. Returns the exit code: 1 when a step
    failed."""
    stopped = False
    rows: list[str] = []
    for number, step in enumerate(steps, 1):
        started = time.time()
        outcome = outcome_of(step, run, stopped)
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
