"""A value is passed to a function that is itself a value.

A function that is called by its name is known where it is called. A function that is a
value is not: a function made in the program and kept in a variable, a constant of the
module, a function given as an argument. The call then goes through the value, and what
the function does with its parameter is known from the type of the value only.

Every program of the group begins with functions kept in variables, one for each way a
parameter is taken: to read, to write, to keep, with no word, two at once, to give a
borrow back, and one that gives back a new array. It also has a rack: an object that owns
an array in a field, which is passed as it stands in the field.

The moves follow the moves of `straight` and `owners` that call a function by its name:
the walk notes the same, only the call differs.
"""

from alphabet.groups.edges import kThis
from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kOwn, kRead
from walk.turn import Turn

kHead = """class Rack {
  public items: Doc[];

  public constructor() {
    this.items = made();
  }
}

const viewer = (items: Read<Doc[]>): int => count(items);

function relayed(items: Mut<Doc[]>, job: Read<(list: Read<Doc[]>) => int>): int {
  return job(items);
}

function freshRead(job: Read<(list: Read<Doc[]>) => int>): int {
  const held = made();

  return job(held);
}

function freshPush(job: Read<(list: Mut<Doc[]>) => int>): int {
  const held = made();

  return job(held) + held.length;
}

function freshGive(job: Read<(list: Own<Doc[]>) => int>): int {
  const held = made();

  return job(held);
}

function reader(): (items: Read<Doc[]>) => int {
  return (items: Read<Doc[]>): int => count(items);
}

function taker(): (items: Own<Doc[]>) => int {
  return (items: Own<Doc[]>): int => consume(items);
}

function eachOf(items: Mut<Doc[]>, action: Read<(item: Read<Doc>) => int>): int {
  let total = 0;

  for (const item of items) {
    total += action(item);
  }

  return total;
}

function touchAll(items: Mut<Doc[]>, action: Read<(item: Mut<Doc>) => void>): int {
  for (const item of items) {
    action(item);
  }

  return items.length;
}

"""

kWrites = (
    "const writes = (items: Mut<Doc[]>): int => "
    '{ items.push(new Doc("f")); return items.length; };'
)

kPairs = (
    "const pairs = (target: Mut<Doc[]>, source: Read<Doc[]>): int => "
    '{ target.push(new Doc("m")); return count(source); };'
)

kJobs = (
    "const jobs: [(items: Read<Doc[]>) => int] = "
    "[(items: Read<Doc[]>): int => count(items)];"
)

kPerhaps = (
    "const perhaps: ((items: Read<Doc[]>) => int) | undefined = "
    "(items: Read<Doc[]>): int => count(items);"
)

kLocals = (
    "const reads = (items: Read<Doc[]>): int => count(items);",
    kWrites,
    "const takes = (items: Own<Doc[]>): int => consume(items);",
    "const looks = (items: Doc[]): int => items.length;",
    kPairs,
    "const lends = (items: Lent<Doc[]>): Read<Doc[]> => items;",
    "const makes = (): Doc[] => made();",
    "const rack = new Rack();",
    kJobs,
    kPerhaps,
)

kFreshRead = "total += freshRead((list) => count(list));"
kFreshPush = (
    'total += freshPush((list) => { list.push(new Doc("w")); return list.length; });'
)
kFreshGive = "total += freshGive((list: Own<Doc[]>): int => consume(list));"


class FnNew(Move):
    """A new array that a function kept in a variable gives back."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const {body.variable()} = makes();")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("const", frozenset({kOwn}))


class FnRef(Move):
    """A borrow of a variable that a function kept in a variable gives back."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = lends(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, kRead))


class Passed(Move):
    """The array of a variable is passed to a function that is a value, which only
    reads it. The moves of this kind differ in what the function is and how it says
    what it does with its parameter."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class FnRead(Passed):
    """The function is kept in a variable and takes its parameter to read."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += reads(v{turn.first});")


class FnPlain(Passed):
    """The function is kept in a variable and has no word at its parameter."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += looks(v{turn.first});")


class FnModule(Passed):
    """The function is a constant of the module."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += viewer(v{turn.first});")


class FnNamed(Passed):
    """A function with a name is given as a value to another one, which calls it with
    the array it was lent."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += relayed(v{turn.first}, count);")


class FnArrow(Passed):
    """A function written in place is given to another one, which calls it with the
    array it was lent. The type of its parameter comes from where it is given."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += relayed(v{turn.first}, (list) => count(list));")


class FnTuple(Passed):
    """The function is an item of a pair of the program: the call names no variable
    that is a function."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += jobs[0](v{turn.first});")


class FnResult(Passed):
    """The function is what another call gave back."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += reader()(v{turn.first});")


class FnChoice(Passed):
    """The function is one of two, chosen where it is called."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += (total >= 0 ? reads : viewer)(v{turn.first});")


class FnMaybe(Passed):
    """The function may be absent: it is called only when it is there."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += perhaps?.(v{turn.first}) ?? 0;")


class FnEach(Passed):
    """A function written in place is given to another one, which calls it with every
    item of the array it was lent."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += eachOf(v{turn.first}, (item) => item.name.length);")


class FnEachTouch(Passed):
    """The same, and the function writes to every item."""

    def write(self, turn: Turn, body: Body) -> None:
        used = f"v{turn.first}"
        body.statement(f"total += touchAll({used}, (item) => {{ item.visits += 1; }});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "t")
        position.mark_through(turn.first, "t")


class FnPush(Passed):
    """The function writes to the array."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += writes(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


class FnGive(Passed):
    """The function takes the array for its own."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += takes(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class FnResultGive(FnGive):
    """The function that takes the array is what another call gave back."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += taker()(v{turn.first});")


class FnTwice(Move):
    """One call of a function kept in a variable takes a value to write to it and a
    value to read, which may be the same value or a borrow of it."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [Turn(self.name, target, source) for target in alive for source in alive]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += pairs(v{turn.first}, v{turn.second});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


class OnRack(Move):
    """The array in the field of the rack is passed to a function kept in a variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)]

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class FnField(OnRack):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += reads(rack.items);")


class FnFieldPush(OnRack):
    """The function writes to the array in the field. A rack is new in every run and
    its array never gets shorter, so the walk notes nothing."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += writes(rack.items);")


class OnThis(Move):
    """A method passes the array in the field of its object to a function kept in a
    variable."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if "m" in position.shape else []

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class FnThis(OnThis):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += reads(this.items);")


class FnThisPush(OnThis):
    """The function writes to the array in the field of the object."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += writes(this.items);")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark_root(kThis, "w")
        position.grow([kThis])


class Fresh(Move):
    """A function is given to another one, which calls it with an array of its own. The
    statement names no variable of the program, so it is tried once, in the empty
    function; the example of the move is its whole text."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [] if position.turns else [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.example)

    def apply(self, turn: Turn, position: Position) -> None:
        pass


kCalls = Group(
    "calls",
    "a value is passed to a function that is itself a value",
    (
        FnNew("fn-new", "const v0 = makes();"),
        FnRef("fn-ref", "let v1 = lends(v0);"),
        FnRead("fn-read", "total += reads(v0);"),
        FnPlain("fn-plain", "total += looks(v0);"),
        FnModule("fn-module", "total += viewer(v0);"),
        FnNamed("fn-named", "total += relayed(v0, count);"),
        FnArrow("fn-arrow", "total += relayed(v0, (list) => count(list));"),
        FnTuple("fn-tuple", "total += jobs[0](v0);"),
        FnResult("fn-result", "total += reader()(v0);"),
        FnChoice("fn-choice", "total += (total >= 0 ? reads : viewer)(v0);"),
        FnMaybe("fn-maybe", "total += perhaps?.(v0) ?? 0;"),
        FnEach("fn-each", "total += eachOf(v0, (item) => item.name.length);"),
        FnEachTouch(
            "fn-each-touch",
            "total += touchAll(v0, (item) => { item.visits += 1; });",
            ("TZ4021",),
        ),
        FnResultGive("fn-result-give", "total += taker()(v0);", ("TZ4004",)),
        FnPush("fn-push", "total += writes(v0);", ("TZ4006", "TZ4021")),
        FnGive("fn-give", "total += takes(v0);", ("TZ4004", "TZ4009")),
        FnTwice("fn-twice", "total += pairs(v0, v1);", ("TZ4011",)),
        FnField("fn-field", "total += reads(rack.items);"),
        FnFieldPush("fn-field-push", "total += writes(rack.items);"),
        FnThis("fn-this", "total += reads(this.items);"),
        FnThisPush("fn-this-push", "total += writes(this.items);"),
        Fresh("fn-fresh", kFreshRead),
        Fresh("fn-fresh-push", kFreshPush),
        Fresh("fn-fresh-give", kFreshGive),
    ),
    kHead,
    "",
    kLocals,
)
