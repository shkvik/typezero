"""A move the compiler has to refuse wherever it stands."""

from walk.body import Body
from walk.bounds import Bounds
from walk.move import Move
from walk.position import Position
from walk.turn import Turn


class Refused(Move):
    """A statement the compiler has to refuse whatever stands around it: its rule looks
    at types and places, not at the order of statements. It is tried once, in the empty
    function; the example of the move is its whole text."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [] if position.turns else [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.example)

    def apply(self, turn: Turn, position: Position) -> None:
        pass
