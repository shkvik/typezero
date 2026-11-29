"""A group of moves that are made and walked together."""

from dataclasses import dataclass

from walk.move import Move


@dataclass(frozen=True)
class Group:
    """`head` is the text of the declarations the moves of the group use (functions and
    classes); it stands at the top of every program walked with the group."""

    name: str
    about: str
    moves: tuple[Move, ...]
    head: str = ""

    def ready(self) -> bool:
        """Whether the walk can make every move of the group."""
        return all(move.ready for move in self.moves)
