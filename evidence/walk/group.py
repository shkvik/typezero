"""A group of moves that are made and walked together."""

from dataclasses import dataclass

from walk.move import Move


@dataclass(frozen=True)
class Group:
    """`head` is the text of the declarations the moves of the group use (functions and
    classes); it stands at the top of every program walked with the group. `imports` are
    the imports of what only the compiler has: node is not given them, so a move that
    uses them is either refused by the compiler or gives node a text of its own. `locals`
    are the lines every function walked with the group begins with, after its total.
    `before` are the statements that run before every run of a program: they put back
    what lives longer than a program, because node runs all the programs in one go.
    `native` are declarations only the compiler is given, and `plain` are the same
    declarations as node is given them: what the compiler has built in and node has not
    (`Result`), or has in another form (`JSON.parse`)."""

    name: str
    about: str
    moves: tuple[Move, ...]
    head: str = ""
    imports: str = ""
    locals: tuple[str, ...] = ()
    before: tuple[str, ...] = ()
    native: str = ""
    plain: str = ""

    def ready(self) -> bool:
        """Whether the walk can make every move of the group."""
        return all(move.ready for move in self.moves)
