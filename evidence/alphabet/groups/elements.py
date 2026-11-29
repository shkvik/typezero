"""A borrow looks at an item of an array, not at the whole array.

A variable here may be a document, not an array: a borrow of an item (`v0[0]`), or an item
taken out of its array (`v0.pop()`). An item may be absent, so its type is
`Doc | undefined`, and the functions that take one check for that.

Some rules about items look at types and places, not at the order of statements: the
compiler has to refuse their statements whatever stands around them. Those are tried once,
in the empty function.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kDoc, kItem, kOwn
from walk.turn import Turn

kImports = 'import { replace, take } from "tz:mem";\n\n'

kHead = """function size(item: Read<Doc> | undefined): int {
  if (item == undefined) {
    return 0;
  }

  return item.name.length;
}

function touch(item: Doc | undefined): int {
  if (item == undefined) {
    return 0;
  }

  item.visits += 1;

  return item.visits;
}

function keep(item: Own<Doc | undefined>): int {
  if (item == undefined) {
    return 0;
  }

  return item.name.length;
}

"""


class Element(Move):
    """A borrow of an item of an array, in a variable that can take another one later."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first}[0];")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kItem), kDoc)


class First(Move):
    """A borrow of the first item of an array, taken by the shape of the array."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const [{body.variable()}] = v{turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("const", position.looks(turn.first, kItem), kDoc)


class Pull(Move):
    """The last item is taken out of an array: the new variable owns it."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first}.pop();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.declare("let", frozenset({kOwn}), kDoc)


class ElementSet(Move):
    """A variable takes a borrow of another item in place of what it held."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [
            Turn(self.name, target, source)
            for target in position.alive(kDoc)
            if position.kinds[target] == "let"
            for source in position.alive()
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = v{turn.second}[1];")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, position.looks(turn.second, kItem))


class ElementRead(Move):
    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kDoc)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += size(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class ElementTouch(Move):
    """The item is written to, through its owner or through a borrow."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kDoc)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += touch(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")


class ElementGive(Move):
    """The item is given away to a function that takes it for its own."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kDoc)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += keep(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class Put(Move):
    """An item of the array is replaced: the item that was there is freed."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f'v{turn.first}[0] = new Doc("x");')

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")


class Pop(Move):
    """The last item of the array is taken out and freed."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.pop();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")


class Clear(Move):
    """Every item of the array is freed."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.splice(0);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")


class Listed(Move):
    """The array becomes an item of a new array that has no variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += [v{turn.first}, made()].length;")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class Refused(Move):
    """A statement the compiler has to refuse whatever stands around it. It is tried
    once, in the empty function; the example of the move is its whole text."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [] if position.turns else [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.example)

    def apply(self, turn: Turn, position: Position) -> None:
        pass


kElements = Group(
    "elements",
    "a borrow looks at an item of an array, not at the whole array",
    (
        Element("element", "let v1 = v0[0];"),
        First("first", "const [v1] = v0;"),
        Pull("pull", "let v1 = v0.pop();"),
        ElementSet("element-set", "v1 = v0[1];"),
        ElementRead("element-read", "total += size(v1);"),
        ElementTouch("element-touch", "total += touch(v1);"),
        ElementGive("element-give", "total += keep(v1);"),
        Put("put", 'v0[0] = new Doc("x");'),
        Pop("pop", "v0.pop();"),
        Clear("clear", "v0.splice(0);"),
        Listed("list", "total += [v0, made()].length;"),
        Refused(
            "give-item",
            "{ const kept = made(); total += keep(kept[0]); }",
            ("TZ4025",),
        ),
        Refused(
            "take-whole",
            '{ const whole = new Doc("w"); total += take(whole).name.length; }',
            ("TZ4029",),
        ),
        Refused(
            "replace-temp",
            "total += replace(made(), made()).length;",
            ("TZ4033",),
        ),
        Refused(
            "using-item",
            "{ const kept = made(); for (using gone of kept) { total += size(gone); } }",
            ("TZ4032",),
        ),
        Refused(
            "readonly-push",
            '{ const fixed: readonly Doc[] = made(); fixed.push(new Doc("p")); }',
            ("TZ4023",),
        ),
    ),
    kHead,
    kImports,
)
