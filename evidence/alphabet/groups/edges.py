"""The function begins with parameters and gives a borrow back to its caller.

The moves here shape the function around its body. They come first: the function may be a
method of a class, give back an array or a borrow in place of its total, and take
parameters. A parameter is a variable the function does not declare: its value is given
to keep (`Own`), lent to read (`Read`), lent to write (`Mut`), or lent so that the result
may look at it (`Lent`).

A function that gives back something else than its total puts the total away first
(`Totals.keep`), and the function that calls it adds it to the number.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import (
    Position,
    kLentNamed,
    kLentRead,
    kLentWrite,
    kOwn,
)
from walk.turn import Turn

kHead = """class Totals {
  private static kept: int = 0;

  public static keep(total: int): void {
    Totals.kept = total;
  }

  public static last(): int {
    return Totals.kept;
  }
}

function asked(job: Read<() => int>): int {
  return job();
}

function handed(job: Own<() => int>): int {
  return job();
}

"""

kThis = "this"


def gives_other(position: Position) -> bool:
    """Whether the function gives back something else than its total."""
    return "o" in position.shape or "l" in position.shape


class Method(Move):
    """The function is a method of a class that owns an array in a field."""

    ready = True
    checked = False
    starts = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [] if position.turns else [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.method = True
        body.shape()

    def apply(self, turn: Turn, position: Position) -> None:
        position.shape += "m"


class ReturnsOwn(Move):
    """The function gives back an array of its own."""

    ready = True
    checked = False
    starts = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.begun or position.count() > 0 or gives_other(position):
            return []
        return [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.result = "own"
        body.shape()

    def apply(self, turn: Turn, position: Position) -> None:
        position.shape += "o"


class Param(Move):
    """A new parameter. The moves of this kind differ in how the value is given: `mode`
    is the word in the text, `holds` is what the walk notes."""

    ready = True
    starts = True
    mode = "Own"
    holds = kOwn

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.begun or position.count() >= bounds.variables:
            return []
        return [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.param(self.mode)

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("param", frozenset({self.holds}))


class ParamRead(Param):
    mode = "Read"
    holds = kLentRead


class ParamMut(Param):
    mode = "Mut"
    holds = kLentWrite


class ParamLent(Param):
    """A parameter the result may look at: the function gives back a borrow of it."""

    mode = "Lent"
    holds = kLentNamed

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [] if gives_other(position) else super().turns(position, bounds)

    def write(self, turn: Turn, body: Body) -> None:
        body.result = "lent"
        body.source = body.declared
        body.param(self.mode)

    def apply(self, turn: Turn, position: Position) -> None:
        super().apply(turn, position)
        position.shape += "l"


class Back(Move):
    """The function gives the array of a variable back as its own."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if "o" not in position.shape:
            return []
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.back(f"return v{turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class Lend(Move):
    """The function gives back a borrow of a variable: of the parameter it names, or of
    another one."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if "l" not in position.shape:
            return []
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.back(f"return same(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class LendTemp(Move):
    """The function gives back a borrow of a value that has no variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if "l" in position.shape else []

    def write(self, turn: Turn, body: Body) -> None:
        body.back("return same(made());")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class OnThis(Move):
    """A move that a method makes on the field of its object."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if "m" in position.shape else []

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class ThisRead(OnThis):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += count(this.items);")


class ThisPush(OnThis):
    """The array in the field is written to."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement('this.items.push(new Doc("p"));')

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark_root(kThis, "w")
        position.grow([kThis])


class ThisGive(OnThis):
    """The array in the field is given away: the object would stay without it."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += consume(this.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark_root(kThis, "m")


class ThisPut(OnThis):
    """The field takes a new array: the array that was there is freed."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("this.items = made();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark_root(kThis, "p")
        position.refill([kThis])


class ThisAsked(OnThis):
    """A function that reads the field is given to be called at once and not kept."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += asked(() => count(this.items));")


class ThisHanded(OnThis):
    """A function that reads the field is given away to be kept: it would have to keep
    the object, which the method only borrows."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += handed(() => count(this.items));")


class ThisKeep(Move):
    """The field takes the array of a variable: a parameter that is only lent cannot be
    kept so."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if "m" not in position.shape:
            return []
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"this.items = v{turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark_root(kThis, "p")
        position.carry(kThis, turn.first)
        position.mark(turn.first, "m")
        position.give(turn.first)


class ThisRef(Move):
    """A borrow of the array in the field."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if "m" not in position.shape or position.count() >= bounds.variables:
            return []
        return [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = same(this.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({"r:this"}))


class ThisBack(OnThis):
    """A method gives the array in the field back as its own."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        shape = position.shape
        return [Turn(self.name)] if "m" in shape and "o" in shape else []

    def write(self, turn: Turn, body: Body) -> None:
        body.back("return this.items;")


class ThisLend(OnThis):
    """A method gives back a borrow of the array in the field, not of the parameter it
    names."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        shape = position.shape
        return [Turn(self.name)] if "m" in shape and "l" in shape else []

    def write(self, turn: Turn, body: Body) -> None:
        body.back("return same(this.items);")


kEdges = Group(
    "edges",
    "the function begins with parameters and gives a borrow back to its caller",
    (
        Method("as-method", "public p0(): int {"),
        ReturnsOwn("returns-own", "function p0(): Doc[] {"),
        Param("param-own", "function p0(v0: Own<Doc[]>): int {"),
        ParamRead("param-read", "function p0(v0: Read<Doc[]>): int {", ("TZ4010",)),
        ParamMut("param-mut", "function p0(v0: Mut<Doc[]>): int {"),
        ParamLent("param-lent", "function p0(v0: Lent<Doc[]>): Read<Doc[]> {"),
        Back("give-back", "return v0;", ("TZ4012",)),
        Lend("lend", "return same(v1);", ("TZ4013",)),
        LendTemp("lend-temp", "return same(made());", ("TZ4015",)),
        ThisRead("this-read", "total += count(this.items);"),
        ThisPush("this-push", 'this.items.push(new Doc("p"));'),
        ThisGive("this-give", "total += consume(this.items);", ("TZ4008",)),
        ThisPut("this-put", "this.items = made();"),
        ThisKeep("this-keep", "this.items = v0;"),
        ThisRef("this-ref", "let v1 = same(this.items);"),
        ThisBack("this-back", "return this.items;"),
        ThisLend("this-lend", "return same(this.items);"),
        ThisAsked("this-asked", "total += asked(() => count(this.items));"),
        ThisHanded(
            "this-handed", "total += handed(() => count(this.items));", ("TZ4017",)
        ),
    ),
    kHead,
)
