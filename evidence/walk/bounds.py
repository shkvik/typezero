"""The bounds of a walk: how large a program may grow."""

from typing import NamedTuple


class Bounds(NamedTuple):
    """`depth` counts blocks, branches and loops that are open at once. `conditions`
    counts the places of a program where a run can go more than one way: a condition
    asked from outside, a loop, a `switch`, a block with a name that a jump can leave. The program
    is run for every set of answers. `cases` counts the cases of one `switch`."""

    variables: int
    depth: int
    levels: int = 40
    conditions: int = 1
    cases: int = 2
