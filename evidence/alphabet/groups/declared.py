"""The function that is called is found another way than by its name in the module.

A function of the module is called by its name, and the first groups call only such
functions. Here the same four things are done to an array (read it, write to it, give it
away, take a borrow of it back) through the other ways a declaration is reached: a
function declared inside the function, a method that comes from the base class, a method
the class overrides and that is called through the type of the base class, a constructor
that passes the array on to the constructor of the base class, a static method, a
function with a type parameter, a parameter that has a value of its own.

The moves note what the moves of `straight` and `owners` note: only the call differs.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kRead
from walk.turn import Turn

kHead = """class Parent {
  public seen(items: Read<Doc[]>): int {
    return count(items);
  }

  public given(items: Own<Doc[]>): int {
    return items.length;
  }

  public lent(items: Lent<Doc[]>): Read<Doc[]> {
    return items;
  }

  public grown(items: Mut<Doc[]>): int {
    items.push(new Doc("b"));

    return items.length;
  }

  public taken(items: Own<Doc[]>): int {
    return items.length;
  }
}

class Child extends Parent {
  public override taken(items: Own<Doc[]>): int {
    return items.length + 1;
  }
}

class Estate {
  public items: Doc[];

  public constructor(items: Own<Doc[]>) {
    this.items = items;
  }
}

class Heir extends Estate {
  public constructor(items: Own<Doc[]>) {
    super(items);
  }
}

class Desk {
  public static seen(items: Read<Doc[]>): int {
    return count(items);
  }

  public static given(items: Own<Doc[]>): int {
    return items.length;
  }

  public static lent(items: Lent<Doc[]>): Read<Doc[]> {
    return items;
  }

  public static grown(items: Mut<Doc[]>): int {
    items.push(new Doc("d"));

    return items.length;
  }
}

function through<T>(value: Own<T>): T {
  return value;
}

function shown<T>(items: Read<T[]>): int {
  return items.length;
}

function spare(items: Own<Doc[]> = made()): int {
  return items.length;
}

"""

kInnerGrow = (
    "function innerGrow(items: Mut<Doc[]>): int "
    '{ items.push(new Doc("i")); return items.length; }'
)

kLocals = (
    "const child = new Child();",
    "const elder: Parent = new Child();",
    "function inner(items: Read<Doc[]>): int { return count(items); }",
    "function innerGive(items: Own<Doc[]>): int { return items.length; }",
    "function innerLend(items: Lent<Doc[]>): Read<Doc[]> { return items; }",
    kInnerGrow,
)


class Via(Move):
    """A move that does something to the array of a variable through `call`: the text
    that stands before the argument."""

    ready = True
    call = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += {self.call}(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Reads(Via):
    """The function only reads the array."""


class Gives(Via):
    """The function takes the array for its own."""

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class Grows(Via):
    """The function writes to the array."""

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


class Lends(Via):
    """The function gives back a borrow of the array: a new variable holds it."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return super().turns(position, bounds)

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = {self.call}(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kRead))


class SuperGive(Gives):
    """A new object takes the array, and its constructor passes the array on to the
    constructor of the base class."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += new Heir(v{turn.first}).items.length;")


class GenericMove(Move):
    """A new variable takes what a function with a type parameter gives back: the value
    it was given."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = through(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.holds(turn.first))
        position.inherit(position.count() - 1, turn.first)
        position.mark(turn.first, "m")
        position.give(turn.first)


class Alone(Move):
    """A statement that names no variable of the program: it is tried once, in the
    empty function; the example of the move is its whole text."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [] if position.turns else [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.example)

    def apply(self, turn: Turn, position: Position) -> None:
        pass


def via[Some: Via](move: Some, call: str) -> Some:
    """The move, made through the call."""
    move.call = call
    return move


kDeclared = Group(
    "declared",
    "the function that is called is not a function of the module found by its name",
    (
        via(Reads("local-read", "total += inner(v0);"), "inner"),
        via(Gives("local-give", "total += innerGive(v0);", ("TZ4004",)), "innerGive"),
        via(Lends("local-ref", "let v1 = innerLend(v0);", ("TZ4006",)), "innerLend"),
        via(Grows("local-push", "total += innerGrow(v0);", ("TZ4021",)), "innerGrow"),
        via(Reads("inherit-read", "total += child.seen(v0);"), "child.seen"),
        via(
            Gives("inherit-give", "total += child.given(v0);", ("TZ4004",)),
            "child.given",
        ),
        via(
            Lends("inherit-ref", "let v1 = child.lent(v0);", ("TZ4006",)), "child.lent"
        ),
        via(
            Grows("inherit-push", "total += child.grown(v0);", ("TZ4021",)),
            "child.grown",
        ),
        via(
            Gives("override-give", "total += elder.taken(v0);", ("TZ4004",)),
            "elder.taken",
        ),
        SuperGive("super-give", "total += new Heir(v0).items.length;", ("TZ4004",)),
        Alone("super-new", "total += new Heir(made()).items.length;"),
        via(Reads("desk-read", "total += Desk.seen(v0);"), "Desk.seen"),
        via(Gives("desk-give", "total += Desk.given(v0);", ("TZ4004",)), "Desk.given"),
        via(Lends("desk-ref", "let v1 = Desk.lent(v0);", ("TZ4006",)), "Desk.lent"),
        via(Grows("desk-push", "total += Desk.grown(v0);", ("TZ4021",)), "Desk.grown"),
        GenericMove("generic-move", "let v1 = through(v0);", ("TZ4004",)),
        via(Reads("generic-read", "total += shown(v0);"), "shown"),
        via(Gives("default-give", "total += spare(v0);", ("TZ4004",)), "spare"),
        Alone("default-none", "total += spare();"),
    ),
    kHead,
    "",
    kLocals,
)
