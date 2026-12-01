"""A value lives in a field of another value.

A variable here may be a holder: an object that owns an array in its field. The array can
be looked at through the field, replaced, taken out or given away, and the holder can be
given away or replaced with the array inside.

`take` and `replace` exist in the compiler only, so node is given plain statements that do
the same.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kField, kFull, kHolder, kOwn, kTemp
from walk.turn import Turn

kLook = "l"
kUnpacked = "u"
kMethod = "a"

kImports = 'import { replace, take } from "tz:mem";\n\n'

kHead = """class Holder {
  public items: Doc[];

  public constructor(items: Own<Doc[]>) {
    this.items = items;
  }

  public all(): Read<Doc[]> {
    return this.items;
  }

  public reset(): void {
    this.items = made();
  }
}

function shut(holder: Own<Holder>): int {
  return holder.items.length;
}

"""


class Hold(Move):
    """A new holder with a new array inside."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = new Holder(made());")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({kOwn}), kHolder)


class Wrap(Move):
    """A new holder takes the array of a variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = new Holder(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        sizes = position.sizes_of(position.whole(turn.first))
        position.mark(turn.first, "m")
        position.give(turn.first)
        position.declare("let", frozenset({kOwn}), kHolder)
        position.size(f"v{position.count() - 1}", sizes)


class Borrowed(Move):
    """A new variable looks at the array in the field of a holder. The moves of this kind
    differ in how they look: `way` is noted in what the variable holds."""

    ready = True
    way = kField
    kind = "let"

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive(kHolder)]

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare(self.kind, position.looks(turn.first, self.way))


class Field(Borrowed):
    """A borrow of the field for reading."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = same(v{turn.first}.items);")


class Look(Borrowed):
    """The field itself in a variable: the variable only looks at it."""

    way = kLook

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first}.items;")


class Unpack(Borrowed):
    """The field taken by the shape of the holder."""

    way = kUnpacked
    kind = "const"

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const {{ items: {body.variable()} }} = v{turn.first};")


class Method(Borrowed):
    """A borrow of the field that a method of the holder gives."""

    way = kMethod

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first}.all();")


class FieldTemp(Move):
    """A borrow of the field of a holder that has no variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = same(new Holder(made()).items);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({kTemp}))


class FieldSet(Move):
    """A variable takes a borrow of the field in place of what it held."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [
            Turn(self.name, target, source)
            for target in position.alive()
            if position.kinds[target] == "let"
            for source in position.alive(kHolder)
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = same(v{turn.second}.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, position.looks(turn.second, kField))


class OnHolder(Move):
    """A move that is made on a holder."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kHolder)]


class FieldRead(OnHolder):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += count(v{turn.first}.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class FieldPush(OnHolder):
    """The array in the field is written to."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f'v{turn.first}.items.push(new Doc("p"));')

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.grow(position.whole(turn.first))


class FieldPut(OnHolder):
    """The field takes a new array: the array that was there is freed."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.items = made();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "p")
        position.fill(turn.first)
        position.refill(position.whole(turn.first))


class FieldGive(OnHolder):
    """The array in the field is given away: the holder stays without it."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += consume(v{turn.first}.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.part(turn.first)


class Reset(OnHolder):
    """A method of the holder puts a new array into the field."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.reset();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "c")
        position.fill(turn.first)
        position.refill(position.whole(turn.first))


class Shut(OnHolder):
    """The holder is given away with the array inside."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += shut(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class HolderRenew(OnHolder):
    """The variable takes a new holder: the one it held is freed with its array."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = new Holder(made());")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, frozenset({kOwn}))


class FieldMove(Move):
    """The field takes the array of a variable: the array that was there is freed."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [
            Turn(self.name, target, source)
            for target in position.alive(kHolder)
            for source in position.alive()
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.items = v{turn.second};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "p")
        position.fill(turn.first)
        for name in position.whole(turn.first):
            position.carry(name, turn.second)
        position.mark(turn.second, "m")
        position.give(turn.second)


class TakenOut(Move):
    """A new variable takes the array out of the field, and the field gets another
    one, which has `left` items."""

    ready = True
    left = kFull

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive(kHolder)]

    def apply(self, turn: Turn, position: Position) -> None:
        names = position.whole(turn.first)
        sizes = position.sizes_of(names)
        left = self.left
        position.mark(turn.first, "o")
        position.resize(names, lambda size: left)
        position.declare("let", frozenset({kOwn}))
        position.size(f"v{position.count() - 1}", sizes)


class Swap(TakenOut):
    """The field gets a new array."""

    def write(self, turn: Turn, body: Body) -> None:
        name = body.variable()
        field = f"v{turn.first}.items"
        body.statement(
            f"let {name} = replace({field}, made());",
            f"let {name} = {field}; {field} = made();",
        )


class Take(TakenOut):
    """The field gets an empty array."""

    left = 0

    def write(self, turn: Turn, body: Body) -> None:
        name = body.variable()
        field = f"v{turn.first}.items"
        body.statement(
            f"let {name} = take({field});",
            f"let {name} = {field}; {field} = [];",
        )


class Boxed(Move):
    """The array becomes a field of a new object that has no variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += {{ items: v{turn.first} }}.items.length;")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


kFields = Group(
    "fields",
    "a value lives in a field of another value",
    (
        Hold("holder", "let v0 = new Holder(made());"),
        Wrap("wrap", "let v1 = new Holder(v0);"),
        Field("field", "let v1 = same(v0.items);"),
        Look("look", "let v1 = v0.items;"),
        Unpack("unpack", "const { items: v1 } = v0;"),
        Method("method", "let v1 = v0.all();"),
        FieldTemp("field-temp", "let v0 = same(new Holder(made()).items);"),
        FieldSet("field-set", "v1 = same(v0.items);"),
        FieldRead("field-read", "total += count(v0.items);"),
        FieldPush("field-push", 'v0.items.push(new Doc("p"));'),
        FieldPut("field-put", "v0.items = made();"),
        FieldMove("field-move", "v0.items = v1;"),
        FieldGive("field-give", "total += consume(v0.items);"),
        Swap("swap", "let v1 = replace(v0.items, made());"),
        Take("take", "let v1 = take(v0.items);"),
        Reset("reset", "v0.reset();"),
        Shut("shut", "total += shut(v0);"),
        HolderRenew("holder-renew", "v0 = new Holder(made());"),
        Boxed("object", "total += { items: v0 }.items.length;"),
    ),
    kHead,
    kImports,
)
