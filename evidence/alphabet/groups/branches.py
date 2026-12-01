"""A value is given away on one way and kept on the other.

The conditions come from outside (`flag()`), so the compiler cannot know them, and every
program is run for every set of answers.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kOwn, kRead, kTemp
from walk.turn import Turn

kHead = """class Flags {
  private static ways: int = 0;

  public static start(ways: int): void {
    Flags.ways = ways;
  }

  public static next(): boolean {
    const isSet = Flags.ways % 2 == 1;

    Flags.ways = Flags.ways >> 1;

    return isSet;
  }
}

function flag(): boolean {
  return Flags.next();
}

function maybe(items: Lent<Doc[]>): Read<Doc[]> | undefined {
  if (flag()) {
    return items;
  }

  return undefined;
}

"""


class If(Move):
    """The first branch of an `if` begins."""

    ready = True
    checked = False
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open("if (flag()) {")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_then()


class Else(Move):
    """The first branch ends and the other one begins."""

    ready = True
    checked = False
    ends = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.top() == "then" else []

    def write(self, turn: Turn, body: Body) -> None:
        body.turn("} else {")

    def apply(self, turn: Turn, position: Position) -> None:
        position.turn_else()


class Return(Move):
    """The function ends inside a block or a branch, with what it gives back: its
    total, a new array, or a borrow of the parameter it names."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth > 0 else []

    def write(self, turn: Turn, body: Body) -> None:
        if body.result == "int":
            body.last("return total;")
        elif body.result == "own":
            body.back("return made();")
        else:
            body.back(f"return v{body.source};")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Choose(Move):
    """A value that is read is a variable on one way and a new array on the other."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += count(flag() ? v{turn.first} : made());")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class ChooseGive(Move):
    """A value that is given away is a variable on one way and a new array on the other."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += consume(flag() ? v{turn.first} : made());")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.maybe_give(turn.first)


class ChooseKeep(Move):
    """A new variable holds a new array on one way and a borrow of a variable on the
    other."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        text = f"flag() ? made() : same(v{turn.first})"
        body.statement(f"let {body.variable()} = {text};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kRead) | {kOwn})


class ChooseSet(Move):
    """A variable takes a new array on one way and a borrow of a variable on the other,
    in place of what it held. The variable may be the same one: then it must not have a
    value of its own."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [
            Turn(self.name, target, source)
            for target in alive
            if position.kinds[target] == "let"
            for source in alive
        ]

    def write(self, turn: Turn, body: Body) -> None:
        text = f"flag() ? made() : same(v{turn.second})"
        body.statement(f"v{turn.first} = {text};")

    def apply(self, turn: Turn, position: Position) -> None:
        if turn.first == turn.second:
            kept = position.looks_on(turn.first, kRead)
            position.hold(turn.first, kept | {kOwn})
            return
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, position.looks(turn.second, kRead) | {kOwn})


class ChooseLook(Move):
    """A new variable borrows from a value that is a new array on one way and a borrow
    of a variable on the other: the new array lives to the end of the block."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        text = f"flag() ? made() : same(v{turn.first})"
        body.statement(f"let {body.variable()} = same({text});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kRead) | {kTemp})


class Default(Move):
    """A value that is read is a borrow of a variable, or a new array when there is none."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += count(maybe(v{turn.first}) ?? made());")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Chain(Move):
    """A borrow that may be absent is read through `?.`."""

    ready = True
    asks = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += maybe(v{turn.first})?.length ?? 0;")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


kBranches = Group(
    "branches",
    "a value is given away on one way and kept on the other",
    (
        If("if", "if (flag()) {"),
        Else("else", "} else {"),
        Return("return", "return total;"),
        Choose("choose", "total += count(flag() ? v0 : made());"),
        ChooseGive("choose-give", "total += consume(flag() ? v0 : made());"),
        ChooseKeep("choose-keep", "let v1 = flag() ? made() : same(v0);", ("TZ4006",)),
        ChooseSet("choose-set", "v1 = flag() ? made() : same(v0);", ("TZ4006",)),
        ChooseLook("choose-look", "let v1 = same(flag() ? made() : same(v0));"),
        Default("default", "total += count(maybe(v0) ?? made());"),
        Chain("chain", "total += maybe(v0)?.length ?? 0;"),
    ),
    kHead,
)
