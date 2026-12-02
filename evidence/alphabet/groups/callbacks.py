"""A method of the array calls a function with the items of the array.

`forEach`, `map`, `filter` and `find` take a function and call it while they go over the
array. The function gets a look at each item. `filter` gives back an array of looks at
the items it chose and `find` gives back a look at one item, so the array cannot be
changed or freed while their result is in use.

The function must not change the array it is called from, and must not keep an item it
is only shown. Those statements the compiler has to refuse wherever they stand: they are
tried once, in the empty function.

`sort` is not here: two items that compare as equal may come out in another order than
node gives them, and a program that reads the first item after that would print another
number without any fault in it.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kDoc, kRead
from walk.refused import Refused
from walk.turn import Turn

kHead = """function heft(item: Read<Doc> | undefined): int {
  if (item == undefined) {
    return 0;
  }

  return item.name.length;
}

function holdOne(item: Own<Doc>): int {
  return item.name.length;
}

"""

kEachClear = (
    "{ const kept = made(); kept.forEach((item) => "
    "{ kept.splice(0); total += item.name.length; }); }"
)
kMapGrow = (
    "{ const kept = made(); let rounds = 0; total += kept.map((item) => "
    '{ if (rounds < 9) { kept.push(new Doc("x")); } rounds += 1; '
    "return item.name.length; }).length; }"
)
kEachKeep = (
    "{ const kept = made(); kept.forEach((item) => { total += holdOne(item); }); }"
)
kMapKeep = "{ const kept = made(); total += kept.map((item) => item).length; }"


class OnArray(Move):
    """A move that calls a method of the array of a variable with a function."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class EachRead(OnArray):
    """The function reads every item."""

    def write(self, turn: Turn, body: Body) -> None:
        used = f"v{turn.first}"
        body.statement(f"{used}.forEach((item) => {{ total += item.name.length; }});")


class MapRead(OnArray):
    """The function makes a number of every item: the new array holds numbers."""

    def write(self, turn: Turn, body: Body) -> None:
        used = f"v{turn.first}"
        body.statement(f"total += {used}.map((item) => item.name.length).length;")


class Chosen(OnArray):
    """A new variable holds what a method gave back: looks at items of the array. The
    function chooses every item, so the walk notes a look at the whole array."""

    method = "filter((item) => item.name.length > 0)"

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return super().turns(position, bounds)

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = v{turn.first}.{self.method};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kRead))


class Sliced(Chosen):
    """The same without a function: a part of the array that is the whole of it."""

    method = "slice(0)"


class Found(OnArray):
    """A new variable holds a look at the first item the function chooses: the first
    item of the array, or nothing when the array is empty."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return super().turns(position, bounds)

    def write(self, turn: Turn, body: Body) -> None:
        found = f"v{turn.first}.find((item) => item.name.length > 0)"
        body.statement(f"let {body.variable()} = {found};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.item_of(turn.first), kDoc)


class FoundRead(Move):
    """The item a variable looks at is read."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kDoc)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += heft(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


kCallbacks = Group(
    "callbacks",
    "a method of the array calls a function with the items of the array",
    (
        EachRead("each-read", "v0.forEach((item) => { total += item.name.length; });"),
        MapRead("map-read", "total += v0.map((item) => item.name.length).length;"),
        Chosen("filter", "let v1 = v0.filter((item) => item.name.length > 0);"),
        Sliced("slice", "let v1 = v0.slice(0);"),
        Found("find", "let v1 = v0.find((item) => item.name.length > 0);"),
        FoundRead("found-read", "total += heft(v1);"),
        Refused("each-clear", kEachClear, ("TZ4022",)),
        Refused("map-grow", kMapGrow, ("TZ4022",)),
        Refused("each-keep", kEachKeep, ("TZ4010",)),
        Refused("map-keep", kMapKeep, ("TZ4010",)),
    ),
    kHead,
)
