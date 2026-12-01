"""Code without branches over whole arrays: the moves the walk began with."""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kOwn, kRead, kTemp
from walk.turn import Turn

kHead = """function same(items: Lent<Doc[]>): Read<Doc[]> {
  return items;
}

function count(items: Read<Doc[]>): int {
  let total = 0;

  for (const item of items) {
    total += item.name.length;
  }

  return total;
}

function consume(items: Own<Doc[]>): int {
  return items.length;
}

"""


class New(Move):
    """A new array with an owner."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const {body.variable()} = made();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("const", frozenset({kOwn}))


class Temp(Move):
    """A borrow of a value that has no variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = same(made());")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({kTemp}))


class Ref(Move):
    """A borrow of a variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = same(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kRead))


class Set(Move):
    """A variable takes a borrow of a variable in place of what it held. The variable
    may be the same one: then it must not have a value of its own."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [
            Turn(self.name, target, source)
            for target in alive
            if position.kinds[target] == "let"
            for source in alive
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = same(v{turn.second});")

    def apply(self, turn: Turn, position: Position) -> None:
        if turn.first == turn.second:
            position.hold(turn.first, position.looks_on(turn.first, kRead))
            return
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, position.looks(turn.second, kRead))


class Read(Move):
    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += count(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Give(Move):
    """The value is given away to a function that takes it for its own."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += consume(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class Push(Move):
    """The array is written to, through its owner or through a borrow."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f'v{turn.first}.push(new Doc("p"));')

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


class Open(Move):
    ready = True
    checked = False

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open()

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter()


class Close(Move):
    """Ends what is open: a block, or an `if` with one branch or with two."""

    ready = True
    ends = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth > 0 else []

    def write(self, turn: Turn, body: Body) -> None:
        body.close()

    def apply(self, turn: Turn, position: Position) -> None:
        position.leave()


kStraight = Group(
    "straight",
    "code without branches over whole arrays",
    (
        New("new", "const v0 = made();"),
        Temp("temp", "let v0 = same(made());"),
        Ref("ref", "let v1 = same(v0);"),
        Set("set", "v1 = same(v0);", ("TZ4006",)),
        Read("read", "total += count(v0);"),
        Give("give", "total += consume(v0);", ("TZ4004", "TZ4009")),
        Push("push", 'v0.push(new Doc("p"));', ("TZ4006", "TZ4021")),
        Open("open", "{"),
        Close("close", "}", ("TZ4059",)),
    ),
    kHead,
)
