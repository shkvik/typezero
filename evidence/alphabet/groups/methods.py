"""Arrays change places, or a built-in method moves the items of one array to another.

Two variables swap what they hold, with `swap` or with an assignment by shape; a variable
swaps its array with the array in a field. A method adds an item at the front, turns the
array around, or makes a new array of two: that takes both, and the new array owns their
items.

`swap` exists in the compiler only, so node is given plain statements that do the same.

`swap`, `take` and `replace` move a value out of the place where it lives. A variable that
only looks at a value is not such a place: those statements the compiler has to refuse
wherever they stand, and they are tried once, in the empty function.

A statement reads the array of the pile and, before it uses it, calls a function that
puts another array into the pile: the array that was read is freed by then. That is
refused too, whether the array was read as an argument, as the receiver of a method, as
the array of an index or as the place of an assignment.

Every program of the group has a pile: an object that owns an array in a field.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kFull, kOwn
from walk.refused import Refused
from walk.turn import Turn

kImports = 'import { replace, swap, take } from "tz:mem";\n\n'

kHead = """class Pile {
  public items: Doc[];

  public constructor() {
    this.items = made();
  }
}

"""

kLocals = ("const pile = new Pile();",)

kTakeLook = (
    "{ const kept = made(); let seen = edited(kept); "
    "total += take(seen).length; total += kept.length; }"
)
kReplaceLook = (
    "{ const kept = made(); let seen = edited(kept); "
    "total += replace(seen, made()).length; total += kept.length; }"
)
kSwapLook = (
    "{ const kept = made(); let seen = edited(kept); "
    "swap(seen, pile.items); total += kept.length; }"
)
kTakeLent = (
    "{ function drained(items: Doc[]): int { return take(items).length; } "
    "const kept = made(); total += drained(kept); total += kept.length; }"
)

kRenewed = "function renewed(held: Mut<Pile>): int { held.items = made(); return 1; } "
kFresh = (
    "function fresh(held: Mut<Pile>): Doc "
    '{ held.items = made(); return new Doc("h"); } '
)
kHeldArgument = (
    "{ " + kRenewed + "function pair(items: Read<Doc[]>, more: int): int "
    "{ return items.length + more; } total += pair(pile.items, renewed(pile)); }"
)
kHeldReceiver = "{ " + kFresh + "pile.items.push(fresh(pile)); }"
kHeldIndex = (
    "{ " + kRenewed + "if (pile.items[renewed(pile)] == undefined) { total += 1; } }"
)
kHeldTarget = "{ " + kFresh + "pile.items[0] = fresh(pile); }"

kPile = "pile"


def exchanged(position: Position, first: int, second: int) -> None:
    """Two variables take what the other one held, and what is noted about it."""
    names = (f"v{first}", f"v{second}")
    sizes = (position.sizes_of([names[0]]), position.sizes_of([names[1]]))
    holds = (position.holds(first), position.holds(second))
    dirty = (set(position.dirty[first]), set(position.dirty[second]))
    position.mark(first, "r")
    position.mark(second, "r")
    position.hold(first, holds[1])
    position.hold(second, holds[0])
    position.dirty[first] = dirty[1]
    position.dirty[second] = dirty[0]
    position.size(names[0], sizes[1])
    position.size(names[1], sizes[0])


class Exchange(Move):
    """Two variables that can take another value swap what they hold."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        free = [index for index in position.alive() if position.kinds[index] == "let"]
        return [
            Turn(self.name, first, second)
            for first in free
            for second in free
            if first < second
        ]

    def apply(self, turn: Turn, position: Position) -> None:
        exchanged(position, turn.first, turn.second)


class Swap(Exchange):
    def write(self, turn: Turn, body: Body) -> None:
        first = f"v{turn.first}"
        second = f"v{turn.second}"
        body.statement(
            f"swap({first}, {second});",
            f"{{ const held = {first}; {first} = {second}; {second} = held; }}",
        )


class ShapeSwap(Exchange):
    """The same with an assignment by shape."""

    def write(self, turn: Turn, body: Body) -> None:
        first = f"v{turn.first}"
        second = f"v{turn.second}"
        body.statement(f"[{first}, {second}] = [{second}, {first}];")


class PileSwap(Move):
    """A variable swaps its array with the array in the field of the pile."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [
            Turn(self.name, index)
            for index in position.alive()
            if position.kinds[index] == "let"
        ]

    def write(self, turn: Turn, body: Body) -> None:
        used = f"v{turn.first}"
        body.statement(
            f"swap({used}, pile.items);",
            f"{{ const held = {used}; {used} = pile.items; pile.items = held; }}",
        )

    def apply(self, turn: Turn, position: Position) -> None:
        mine = position.sizes_of(position.whole(turn.first))
        theirs = position.sizes_of([kPile])
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, frozenset({kOwn}))
        position.size(f"v{turn.first}", theirs)
        position.size(kPile, mine)


class PileRead(Move):
    """The array in the field of the pile is read."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += count(pile.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class OnArray(Move):
    """A move that calls a method of the array of a variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]


class Unshift(OnArray):
    """A new item is put at the front of the array."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f'v{turn.first}.unshift(new Doc("u"));')

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


class Reverse(OnArray):
    """The items of the array change places: none is added and none is freed."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.reverse();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "v")
        position.mark_through(turn.first, "v")


class Joined(Move):
    """A new array is made of the array of a variable and a new one: the variable gives
    its array away, and the new array owns the items. The moves of this kind differ in
    how the new array is written."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)
        position.declare("let", frozenset({kOwn}))


class Concat(Joined):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first}.concat(made());")


class Spread(Joined):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = [...v{turn.first}, ...made()];")


class PushAll(Move):
    """Every item of one array is put at the end of another: the first array is given
    away."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [
            Turn(self.name, target, source)
            for target in alive
            for source in alive
            if target != source
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first}.push(...v{turn.second});")

    def apply(self, turn: Turn, position: Position) -> None:
        names = position.whole(turn.first)
        added = position.sizes_of(position.whole(turn.second))
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        for name in names:
            before = position.sizes_of([name])
            after = frozenset(
                min(size + more, kFull) for size in before for more in added
            )
            position.size(name, after if len(names) == 1 else before | after)
        position.mark(turn.second, "m")
        position.give(turn.second)


kMethods = Group(
    "methods",
    "arrays change places, or a built-in method moves the items of one to another",
    (
        Swap("swap-two", "swap(v0, v1);", ("TZ4006", "TZ4009")),
        ShapeSwap("shape-swap", "[v0, v1] = [v1, v0];", ("TZ4006",)),
        PileSwap("pile-swap", "swap(v0, pile.items);", ("TZ4006", "TZ4009")),
        PileRead("pile-read", "total += count(pile.items);"),
        Unshift("unshift", 'v0.unshift(new Doc("u"));', ("TZ4006", "TZ4021")),
        Reverse("reverse", "v0.reverse();", ("TZ4006", "TZ4021")),
        Concat("concat", "let v1 = v0.concat(made());", ("TZ4004",)),
        Spread("spread", "let v1 = [...v0, ...made()];", ("TZ4004",)),
        PushAll("push-all", "v0.push(...v1);", ("TZ4004",)),
        Refused("take-look", kTakeLook, ("TZ4009",)),
        Refused("replace-look", kReplaceLook, ("TZ4009",)),
        Refused("swap-look", kSwapLook, ("TZ4009",)),
        Refused("take-lent", kTakeLent, ("TZ4010",)),
        Refused("held-argument", kHeldArgument, ("TZ4060",)),
        Refused("held-receiver", kHeldReceiver, ("TZ4060",)),
        Refused("held-index", kHeldIndex, ("TZ4060",)),
        Refused("held-target", kHeldTarget, ("TZ4060",)),
    ),
    kHead,
    kImports,
    kLocals,
)
