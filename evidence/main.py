"""The evidence pipeline: the steps run in order, each one is checked before the next.

python evidence/main.py [--list] [--only <step>]... [--keep-going] [--verbose]
                        [--tz <tz.exe>] [--out <folder>] [--variables 2] [--depth 1]
                        [--conditions 1] [--cases 2] [--levels 40]
                        [--short 6] [--shorter 5] [--shortest 4]

A row is printed for each step:
  ok    the step passed
  FAIL  the step found a hole, or could not do its work; the steps after it are skipped
  todo  the step is only designed; the row says what is missing
  skip  a step before it failed

Ends with code 1 when a step failed. The rows are also written to <out>/pipeline.txt;
<out> is build/evidence/pipeline by default, and every step keeps its files in a folder
of its own there. Needs node 24 or newer on PATH.
"""

import argparse
import os
import sys

from alphabet.order import (
    kGroups,
    late,
    late_together,
    mixed_with,
    walked_with,
)
from pipeline.run import Run
from pipeline.runner import run_steps
from pipeline.step import Step
from steps.heap_step import HeapStep
from steps.kinds_step import KindsStep
from steps.model_step import ModelStep
from steps.mutants_step import MutantsStep
from steps.rules_step import RulesStep
from steps.state_step import StateStep
from steps.texts_step import TextsStep
from steps.tools_step import ToolsStep
from steps.walk_step import WalkStep, all_step, late_step, mix_step
from walk.bounds import Bounds

kRoot = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
kRulesReached = 32
kMutantBounds = Bounds(variables=2, depth=1)
kModelPrograms = 10000
kModelSeeds = 5


def steps_of(bounds: Bounds, short: tuple[int, int, int], texts: int) -> list[Step]:
    """The steps in the order they run. Each group of moves is walked together with the
    groups alphabet/order.py names for it, and so is each mutant, with those of its
    group. Then come the walks of short programs, each up to its number of statements
    in `short`: each group after `switch` with the first five, the groups after
    `switch` all together, and every group at once. Strings are not followed by the
    ownership check, so their programs are run one by one, up to `texts` statements."""
    walks = [WalkStep(walked_with(group.name), bounds) for group in kGroups]
    mixed = bounds._replace(levels=min(bounds.levels, short[0]))
    together = bounds._replace(levels=min(bounds.levels, short[1]))
    whole = bounds._replace(levels=min(bounds.levels, short[2]))
    mixes = [mix_step(mixed_with(group.name), mixed) for group in late()]
    return [
        ToolsStep(),
        HeapStep(),
        walks[0],
        MutantsStep(kMutantBounds),
        *walks[1:],
        *mixes,
        late_step(late_together(), together),
        all_step(kGroups, whole),
        TextsStep(texts),
        RulesStep(at_least=kRulesReached),
        KindsStep(),
        StateStep(),
        ModelStep(kModelPrograms, kModelSeeds),
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description="Runs the evidence pipeline.")
    parser.add_argument("--list", action="store_true", help="show the steps and stop")
    parser.add_argument("--only", action="append", help="run this step only")
    parser.add_argument("--keep-going", action="store_true", help="go on after FAIL")
    parser.add_argument(
        "--verbose", action="store_true", help="show the work of a step"
    )
    parser.add_argument(
        "--tz",
        default=os.path.join(kRoot, "build", "bin", "tz.exe"),
        help="the compiler to check",
    )
    parser.add_argument(
        "--out",
        default=os.path.join(kRoot, "build", "evidence", "pipeline"),
        help="folder for the files",
    )
    parser.add_argument("--variables", type=int, default=2, help="in one program")
    parser.add_argument("--depth", type=int, default=1, help="of blocks in one program")
    parser.add_argument(
        "--conditions", type=int, default=1, help="and loops in one program"
    )
    parser.add_argument("--cases", type=int, default=2, help="in one switch")
    parser.add_argument(
        "--levels", type=int, default=40, help="the most statements in one program"
    )
    parser.add_argument(
        "--short", type=int, default=6, help="statements in a mix-<group> program"
    )
    parser.add_argument(
        "--shorter", type=int, default=5, help="statements in a mix-late program"
    )
    parser.add_argument(
        "--shortest", type=int, default=4, help="statements in a mix-all program"
    )
    parser.add_argument(
        "--texts", type=int, default=3, help="statements in a program of strings"
    )
    options = parser.parse_args()
    only: list[str] = options.only or []
    variables: int = options.variables
    depth: int = options.depth
    conditions: int = options.conditions
    cases: int = options.cases
    levels: int = options.levels
    short: int = options.short
    shorter: int = options.shorter
    shortest: int = options.shortest
    texts: int = options.texts
    keep_going: bool = options.keep_going
    verbose: bool = options.verbose
    listed: bool = options.list
    compiler: str = os.path.abspath(options.tz)
    out: str = os.path.abspath(options.out)

    bounds = Bounds(variables, depth, levels, conditions, cases)
    steps = steps_of(bounds, (short, shorter, shortest), texts)
    unknown = sorted(set(only) - {step.name for step in steps})
    if unknown:
        parser.error("no such step: " + ", ".join(unknown))
    if only:
        steps = [step for step in steps if step.name in only]
    if listed:
        for number, step in enumerate(steps, 1):
            print(f"{number:>2}  {step.name:<15} {step.about}")
        return 0

    os.makedirs(out, exist_ok=True)
    return run_steps(steps, Run(kRoot, compiler, out, verbose), keep_going)


sys.exit(main())
