"""A value changes its owner, or gets a second look that writes.

A variable declared with `let` may own a value at one moment and borrow at another: what
it holds is decided by the last assignment. So every move here that assigns is tried on
every `let` variable, whatever it holds. The compiled program depends on everything the
variable has held, not only on what it holds now, and the printed state does not show
that; the position keeps it itself (`held`).
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kOwn, kWrite
from walk.turn import Turn

kHead = """function edited(items: Lent<Doc[]>): Mut<Doc[]> {
  return items;
}

function mixed(target: Doc[], source: Read<Doc[]>): int {
  target.push(new Doc("m"));

  return count(source);
}

"""


class Var(Move):
    """A new array whose owner can be given another value later."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = made();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({kOwn}))


class Renew(Move):
    """A variable takes a new array; what it held is freed or no longer looked at."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [
            Turn(self.name, index)
            for index in position.alive()
            if position.kinds[index] == "let"
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = made();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, frozenset({kOwn}))


class MoveOver(Move):
    """A new variable takes what another one holds: an owner gives its value away, a
    borrow is copied."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.holds(turn.first))
        position.inherit(position.count() - 1, turn.first)
        position.mark(turn.first, "m")
        position.give(turn.first)


class Back(Move):
    """A variable that exists takes what another one holds, in place of what it held."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [
            Turn(self.name, target, source)
            for target in alive
            if position.kinds[target] == "let"
            for source in alive
            if source != target
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = v{turn.second};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.inherit(turn.first, turn.second)
        position.hold(turn.first, position.holds(turn.second))
        position.mark(turn.second, "m")
        position.give(turn.second)


class Edit(Move):
    """A borrow that may write."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = edited(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "e")
        position.mark_through(turn.first, "e")
        position.declare("let", position.looks(turn.first, kWrite))


class Twice(Move):
    """One call takes a value to write to it and a value to read, which may be the same
    value or a borrow of it."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [Turn(self.name, target, source) for target in alive for source in alive]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += mixed(v{turn.first}, v{turn.second});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


kOwners = Group(
    "owners",
    "a value changes its owner or gets a second look that writes",
    (
        Var("var", "let v0 = made();"),
        Renew("renew", "v0 = made();"),
        MoveOver("move", "let v1 = v0;"),
        Back("back", "v0 = v1;"),
        Edit("edit", "let v1 = edited(v0);"),
        Twice("twice", "total += mixed(v0, v1);", ("TZ4011",)),
    ),
    kHead,
)
