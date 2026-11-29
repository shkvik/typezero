"""The bounds of a walk: how large a program may grow."""

from typing import NamedTuple


class Bounds(NamedTuple):
    variables: int
    depth: int
    levels: int = 40
