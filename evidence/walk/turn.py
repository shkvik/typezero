"""A turn: one move made in a program."""

from typing import NamedTuple


class Turn(NamedTuple):
    """Which move was made, and the numbers of the variables it names."""

    move: str
    first: int = -1
    second: int = -1
