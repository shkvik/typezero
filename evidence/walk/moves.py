"""The moves of one walk: the groups it is told to walk with, taken together."""

from collections.abc import Sequence

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.position import Position
from walk.program import function_of, kBase, kNoiseFunction
from walk.turn import Turn


class Moves:
    def __init__(self, groups: Sequence[Group]) -> None:
        self.order = [move for group in groups for move in group.moves]
        self.named = {move.name: move for move in self.order}
        heads = "".join(group.head for group in groups)
        self.head = kBase + heads + kNoiseFunction
        self.imports = "".join(group.imports for group in groups)
        self.locals = [row for group in groups for row in group.locals]

    def turns_from(self, position: Position, bounds: Bounds) -> list[Turn]:
        """Every turn that can be made from a position. After a `return` or a jump only
        what is open can be ended; a program has no more conditions and loops than the
        bounds allow."""
        found: list[Turn] = []
        dead = position.is_dead()
        for move in self.order:
            if dead and not move.ends:
                continue
            if position.spent + move.cost() > bounds.conditions:
                continue
            found.extend(move.turns(position, bounds))
        return found

    def after(self, position: Position, turn: Turn) -> Position:
        """The position after a turn, with the state of the position before it."""
        child = position.after(turn)
        move = self.named[turn.move]
        child.asked += move.asks
        child.rounds += move.rounds
        child.spent += move.cost()
        move.apply(turn, child)
        return child

    def is_checked(self, turn: Turn) -> bool:
        """Whether the compiler is asked after the turn."""
        return self.named[turn.move].checked

    def body(self, turns: Sequence[Turn]) -> Body:
        body = Body(self.locals)
        for turn in turns:
            self.named[turn.move].write(turn, body)
        body.end()
        return body

    def function(self, name: str, turns: Sequence[Turn], plain: bool = False) -> str:
        """The text of the function the turns make: as the compiler is given it, or, when
        `plain`, as node is."""
        body = self.body(turns)
        return function_of(name, body.for_node() if plain else body.lines)
