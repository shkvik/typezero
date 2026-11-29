"""A move: one kind of statement the walk can add to a program."""

from walk.body import Body
from walk.bounds import Bounds
from walk.position import Position
from walk.turn import Turn


class Move:
    """This class itself is a move that is only planned: it has a name, an example and the
    rules of the ownership check it is added for, and its methods are stubs.

    A move the walk can make is a subclass with `ready = True` that says where the move
    can be made, what text it adds and what it changes in the position. `checked` is False
    for a move after which the compiler is not asked: it only opens something, so the
    state stays as it was.
    """

    ready = False
    checked = True

    def __init__(self, name: str, example: str, rules: tuple[str, ...] = ()) -> None:
        self.name = name
        self.example = example
        self.rules = rules

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        """Every way to make the move from the position."""
        raise NotImplementedError(f"the move '{self.name}' is not made yet")

    def write(self, turn: Turn, body: Body) -> None:
        """Adds the statement of the turn to the text of the function."""
        raise NotImplementedError(f"the move '{self.name}' is not made yet")

    def apply(self, turn: Turn, position: Position) -> None:
        """Changes what the walk itself knows about the position after the turn."""
        raise NotImplementedError(f"the move '{self.name}' is not made yet")
