"""The target of a borrow lives longer than any function.

Three such values: a constant of the module, a static field of a class, and an array in a
field of an object that a static field holds. None of them can be given away, and a
constant and a static field cannot be replaced. But what they hold can be changed: items
can be freed, and the array in the field of the object can be replaced. That may happen
inside a function the program calls, where the program does not see it.

The compiler prints one root for all of them, so the walk notes itself which one a
variable looks at.

node runs all the programs in one go, so these values are put back before every run.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kDoc
from walk.refused import Refused
from walk.turn import Turn

kConstant = "constant"
kStatic = "static"
kShelf = "shelf"

kHead = """function weigh(item: Read<Doc> | undefined): int {
  if (item == undefined) {
    return 0;
  }

  return item.name.length;
}

const kDocs: Doc[] = made();

class Shelf {
  public items: Doc[];

  public constructor() {
    this.items = made();
  }
}

class Store {
  public static docs: Doc[] = made();
  public static shelf: Shelf = new Shelf();

  public static refill(): void {
    Store.docs.push(new Doc("refilled"));
  }

  public static clear(): void {
    Store.docs.splice(0);
  }

  public static renew(): void {
    Store.shelf.items = made();
  }

  public static reset(): void {
    Store.docs.splice(0);
    Store.docs.push(new Doc("first"));
    Store.docs.push(new Doc("second one"));
    Store.docs.push(new Doc("3"));
    Store.shelf.items = made();
    kDocs.splice(0);
    kDocs.push(new Doc("first"));
    kDocs.push(new Doc("second one"));
    kDocs.push(new Doc("3"));
  }
}

function wipe(): void {
  kDocs.splice(0);
}

"""

kBefore = ("Store.reset();",)

kLentConstant = (
    "{ function lent(): Read<Doc[]> { return same(kDocs); } total += count(lent()); }"
)
kLentStatic = (
    "{ function lent(): Read<Doc[]> { return same(Store.docs); } "
    "total += count(lent()); }"
)


class Global(Move):
    """A move on a value that lives longer than the program. `place` is its text in the
    program, `named` is how the walk calls it."""

    ready = True
    place = "kDocs"
    named = kConstant

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)]

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Borrowed(Global):
    """A new variable borrows the whole array."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = same({self.place});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({"r:" + self.named}))


class Item(Global):
    """A new variable borrows an item of the array."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"let {body.variable()} = {self.place}[0];")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({"i:" + self.named}), kDoc)


class Read(Global):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += count({self.place});")


class Changed(Global):
    """A move that changes what the value holds: every variable that looks at it notes
    it, with the `tag` of the change. Changes that free something and changes that do
    not have different tags: what follows them is not the same."""

    tag = "w"

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark_named(self.named, self.tag)


class Push(Changed):
    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f'{self.place}.push(new Doc("p"));')


class Clear(Changed):
    """Every item of the array is freed."""

    tag = "x"

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"{self.place}.splice(0);")


class Called(Changed):
    """A function changes the value where the program does not see it. The example of
    the move is the call."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.example)


class Put(Changed):
    """The field of the object takes a new array: the array that was there is freed."""

    tag = "p"

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"{self.place} = made();")


class Kept(Changed):
    """The field of the object takes the array of a variable."""

    tag = "p"

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"{self.place} = v{turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        super().apply(turn, position)
        position.mark(turn.first, "m")
        position.give(turn.first)


class Weigh(Move):
    """The item a variable looks at is read."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kDoc)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += weigh(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


def on(move: Global, place: str, named: str) -> Global:
    """The move, made on another value."""
    move.place = place
    move.named = named
    return move


def tagged(move: Changed, tag: str) -> Changed:
    """The move, with another tag of what it changes."""
    move.tag = tag
    return move


kStore = "Store.docs"
kItems = "Store.shelf.items"

kGlobals = Group(
    "globals",
    "the target of a borrow lives longer than any function",
    (
        Borrowed("constant", "let v0 = same(kDocs);"),
        Item("constant-item", "let v0 = kDocs[0];"),
        Read("constant-read", "total += count(kDocs);"),
        Push("constant-push", 'kDocs.push(new Doc("p"));'),
        Clear("constant-clear", "kDocs.splice(0);"),
        tagged(Called("constant-call", "wipe();", ("TZ4054",)), "y"),
        on(Borrowed("static", "let v0 = same(Store.docs);"), kStore, kStatic),
        on(Item("static-item", "let v0 = Store.docs[0];"), kStore, kStatic),
        on(Read("static-read", "total += count(Store.docs);"), kStore, kStatic),
        on(Push("static-push", 'Store.docs.push(new Doc("p"));'), kStore, kStatic),
        on(Clear("static-clear", "Store.docs.splice(0);"), kStore, kStatic),
        on(tagged(Called("static-call", "Store.refill();"), "c"), kStore, kStatic),
        on(tagged(Called("static-call-clear", "Store.clear();"), "y"), kStore, kStatic),
        on(Borrowed("shelf", "let v0 = same(Store.shelf.items);"), kItems, kShelf),
        on(Read("shelf-read", "total += count(Store.shelf.items);"), kItems, kShelf),
        on(Put("shelf-put", "Store.shelf.items = made();"), kItems, kShelf),
        on(Kept("shelf-keep", "Store.shelf.items = v0;"), kItems, kShelf),
        on(tagged(Called("shelf-call", "Store.renew();"), "z"), kItems, kShelf),
        Weigh("weigh", "total += weigh(v0);"),
        Refused("give-constant", "total += consume(kDocs);", ("TZ4024",)),
        Refused("static-give", "total += consume(Store.docs);", ("TZ4050",)),
        Refused("static-put", "Store.docs = made();", ("TZ4049",)),
        Refused("lent-constant", kLentConstant, ("TZ4055",)),
        Refused("static-lent", kLentStatic, ("TZ4051",)),
    ),
    kHead,
    "",
    (),
    kBefore,
)
