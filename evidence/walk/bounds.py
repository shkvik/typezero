"""The bounds of a walk: how large a program may grow."""

from typing import NamedTuple


class Bounds(NamedTuple):
    """`depth` counts blocks and branches that are open at once; `conditions` counts the
    answers a program asks from outside: it is run for every set of answers."""

    variables: int
    depth: int
    levels: int = 40
    conditions: int = 1
