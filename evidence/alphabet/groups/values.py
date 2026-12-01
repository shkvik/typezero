"""The value is not an array of documents.

Eleven kinds of values: one document, a text, a dictionary, a set, a pair, a record, an
array that may be absent, a result, a value read from JSON, a function that owns what it
uses, and a value that is copied. Each kind is made, read, given away, lent and replaced the way an
array is in the first two groups, and has a few moves of its own. A text and a copied
value are never given away: a copy is.

A program has values of one kind only, next to its arrays: kinds have nothing to do with
one another, and a walk over every pair of them would only be longer.

node has no `Result` and gives what `JSON.parse` reads as it is, so it is given
declarations of its own for these two.
"""

from dataclasses import dataclass

from alphabet.groups.values_text import kHead, kNative, kPlain
from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import (
    Holds,
    Position,
    kDoc,
    kField,
    kFull,
    kItem,
    kList,
    kNone,
    kOwn,
    kRead,
    kTemp,
)
from walk.refused import Refused
from walk.turn import Turn

kOne = "one"
kText = "text"
kDict = "dict"
kSet = "names"
kPair = "pair"
kRecord = "record"
kMaybe = "maybe"
kResult = "result"
kJson = "json"
kKey = "key"
kCounter = "counter"
kPoint = "point"

kLost = "a"
kFound = "b"

kOwned: Holds = frozenset({kOwn})
kEmpty: Holds = frozenset({kNone})


@dataclass(frozen=True)
class Kind:
    """One kind of value. `sort` is what the walk calls a variable that holds it, `make`
    is an expression that makes a new one, `read` is the text that reads the value named
    in its `{}` and gives a number. `near` are the sorts a program may have next to it,
    besides arrays. A value that is `copied` is never given away. A variable of a kind
    that is `checked` has to be read where it is declared: the compiler refuses a
    `Result` that nothing looks into."""

    sort: str
    make: str
    read: str
    near: frozenset[str] = frozenset()
    copied: bool = False
    checked: bool = False

    def fits(self, position: Position, bounds: Bounds) -> bool:
        """Whether a program may get one more variable of the kind."""
        if position.count() >= bounds.variables:
            return False
        allowed = self.near | {self.sort, kList}
        return all(sort in allowed for sort in position.sorts)

    def declared(self, name: str, value: str, type: str = "") -> str:
        """The statement that declares a variable of the kind with the value."""
        typed = f": {type}" if type else ""
        text = f"let {name}{typed} = {value};"
        if self.checked:
            text += " total += " + self.read.format(name) + ";"
        return text


kOnes = Kind(kOne, 'new Doc("one")', "seen({})")
kTexts = Kind(kText, "`a text that is long ${total}`", "{}.length", copied=True)
kDicts = Kind(kDict, "stocked()", "sized({})", frozenset({kDoc}))
kSets = Kind(kSet, "named()", "wide({})")
kPairs = Kind(kPair, "paired()", "paid({})", frozenset({kOne}))
kRecords = Kind(kRecord, '{ name: "one", items: made() }', "told({})")
kMaybes = Kind(kMaybe, "some()", "tally({})")
kResults = Kind(kResult, "tried(true)", "passed({})", checked=True)
kJsons = Kind(kJson, "parsed()", "depth({})", frozenset({kKey}))
kCounters = Kind(kCounter, "counter()", "{}()")
kPoints = Kind(kPoint, "new Point(1, 2)", "spot({})", copied=True)


class Valued(Move):
    """A move on a value of one kind."""

    ready = True
    kind = kOnes


class Made(Valued):
    """A new variable with a new value. `value` is the expression that makes it, the one
    of the kind when it is empty, `holds` is what the variable holds then, and `type` is
    the type the variable is declared with, when the value does not say it."""

    value = ""
    holds = kOwned
    type = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if self.kind.fits(position, bounds) else []

    def write(self, turn: Turn, body: Body) -> None:
        value = self.value or self.kind.make
        body.statement(self.kind.declared(body.variable(), value, self.type))

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", self.holds, self.kind.sort)


class Fresh(Valued):
    """A borrow of a value that has no variable. `same` is the function that lends."""

    same = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if self.kind.fits(position, bounds) else []

    def write(self, turn: Turn, body: Body) -> None:
        value = f"{self.same}({self.kind.make})"
        body.statement(self.kind.declared(body.variable(), value))

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", frozenset({kTemp}), self.kind.sort)


class Lent(Valued):
    """A new variable borrows the value of another one."""

    same = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if not self.kind.fits(position, bounds):
            return []
        return [Turn(self.name, source) for source in position.alive(self.kind.sort)]

    def write(self, turn: Turn, body: Body) -> None:
        value = f"{self.same}(v{turn.first})"
        body.statement(self.kind.declared(body.variable(), value))

    def apply(self, turn: Turn, position: Position) -> None:
        holds = position.looks(turn.first, kRead)
        position.declare("let", holds, self.kind.sort)


class Reset(Valued):
    """A variable takes a borrow of a variable in place of what it held. The variable
    may be the same one: then it must not have a value of its own."""

    same = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive(self.kind.sort)
        return [Turn(self.name, target, source) for target in alive for source in alive]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = {self.same}(v{turn.second});")

    def apply(self, turn: Turn, position: Position) -> None:
        if turn.first == turn.second:
            position.hold(turn.first, position.looks_on(turn.first, kRead))
            return
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, position.looks(turn.second, kRead))


class Renewed(Valued):
    """A variable takes a new value; what it held is freed or no longer looked at."""

    value = ""
    holds = kOwned

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(self.kind.sort)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = {self.value or self.kind.make};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.forget(turn.first)
        position.hold(turn.first, self.holds)


class MovedOver(Valued):
    """A new variable takes what another one holds: an owner gives its value away, a
    borrow is copied, and so is a value that is copied."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if not self.kind.fits(position, bounds):
            return []
        return [Turn(self.name, source) for source in position.alive(self.kind.sort)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.kind.declared(body.variable(), f"v{turn.first}"))

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.holds(turn.first), self.kind.sort)
        if self.kind.copied:
            return
        position.inherit(position.count() - 1, turn.first)
        position.mark(turn.first, "m")
        position.give(turn.first)


class Returned(Valued):
    """A variable that exists takes what another one holds, in place of what it held."""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive(self.kind.sort)
        return [
            Turn(self.name, target, source)
            for target in alive
            for source in alive
            if source != target
        ]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"v{turn.first} = v{turn.second};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "r")
        position.inherit(turn.first, turn.second)
        position.hold(turn.first, position.holds(turn.second))
        if self.kind.copied:
            return
        position.mark(turn.second, "m")
        position.give(turn.second)


class Seen(Move):
    """A variable of the `sort` is read. `text` is the statement, with `{}` for the name
    of the variable."""

    ready = True
    sort = kList
    text = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(self.sort)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.text.format(f"v{turn.first}"))

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Given(Seen):
    """The value of a variable is given away."""

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class Changed(Seen):
    """The value of a variable is changed in place. Every variable that looks at it
    notes the `tag` of the change: changes that free something and changes that do not
    have different tags. A value that is `copied` has nothing that looks at it.

    A change may take away the part other moves look at (`part` is kLost), or put it
    back (kFound): the variable notes that about itself, so that a value with the part
    and a value without it are two positions."""

    tag = "w"
    copied = False
    part = ""
    grows = False
    refills = False

    def apply(self, turn: Turn, position: Position) -> None:
        if self.copied:
            return
        position.mark(turn.first, self.tag)
        position.mark_through(turn.first, self.tag)
        if self.grows:
            position.grow(position.whole(turn.first))
        if self.refills:
            position.refill(position.whole(turn.first))
        if self.part == kLost:
            position.dirty[turn.first].add(kLost)
        if self.part == kFound:
            position.dirty[turn.first].discard(kLost)


class Part(Move):
    """A new variable of the sort `made` borrows a part of a variable of the sort `sort`.
    `text` is the statement, with `{}` for the new name and for the name of the source;
    `way` is how the variable looks at the value."""

    ready = True
    sort = kList
    made = kList
    way = kItem
    text = ""

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive(self.sort)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(self.text.format(body.variable(), f"v{turn.first}"))

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.looks(turn.first, self.way), self.made)


class Converted(Part):
    """A new variable of the sort `made` takes what a variable of the sort `sort`
    holds: an owner gives its value away, a borrow is copied."""

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("let", position.holds(turn.first), self.made)
        position.inherit(position.count() - 1, turn.first)
        position.mark(turn.first, "m")
        position.give(turn.first)


class Unwrapped(Part):
    """A new array is what a variable holds inside, or a new one when it holds nothing.
    The variable gives away what it had; when it only looks at a value, so does the new
    variable."""

    def apply(self, turn: Turn, position: Position) -> None:
        own = (kOwn, kNone)
        held = position.holds(turn.first)
        looks = {one for one in held if one not in own}
        sizes = position.sizes_of(position.whole(turn.first))
        if held != frozenset({kOwn}):
            sizes |= {kFull}
        position.declare("let", frozenset(looks | {kOwn}), self.made)
        position.inherit(position.count() - 1, turn.first)
        position.size(f"v{position.count() - 1}", sizes)
        position.mark(turn.first, "m")
        position.give(turn.first)


def on[Some: Valued](move: Some, kind: Kind) -> Some:
    """The move, made on values of the kind."""
    move.kind = kind
    return move


def lending[Some: Fresh | Lent | Reset](move: Some, kind: Kind, same: str) -> Some:
    """The move, made on values of the kind with the function that lends them."""
    move.same = same
    return on(move, kind)


def holding[Some: Made | Renewed](
    move: Some, kind: Kind, value: str, holds: Holds = kEmpty
) -> Some:
    """The move with a value of its own, and with what a variable holds after it."""
    move.value = value
    move.holds = holds
    return on(move, kind)


def absent(move: Made) -> Made:
    """The move that declares an array that may be absent, and is."""
    move.type = kMaybeType
    return holding(move, kMaybes, "undefined")


def seen(name: str, sort: str, text: str) -> Seen:
    move = Seen(name, text.format("v0"))
    move.sort = sort
    move.text = text
    return move


def given(name: str, sort: str, text: str) -> Given:
    move = Given(name, text.format("v0"), ("TZ4004",))
    move.sort = sort
    move.text = text
    return move


def changed(name: str, sort: str, text: str, tag: str = "w", part: str = "") -> Changed:
    move = Changed(name, text.format("v0"))
    move.sort = sort
    move.text = text
    move.tag = tag
    move.part = part
    return move


def growing(move: Changed) -> Changed:
    """The move, which also adds an item to the array."""
    move.grows = True
    return move


def refilling(move: Changed) -> Changed:
    """The move, which also puts a new array where the array was."""
    move.refills = True
    return move


def parted[Some: Part](
    move: Some, sort: str, made: str, text: str, way: str = kItem
) -> Some:
    """The move from a variable of one sort to a new variable of another."""
    move.sort = sort
    move.made = made
    move.text = text
    move.way = way
    return move


def common(kind: Kind) -> tuple[Move, ...]:
    """The moves every kind of value has: a new one, another one in its place, from
    variable to variable, and a read."""
    sort = kind.sort
    return (
        on(Made(sort, f"let v0 = {kind.make};"), kind),
        on(Renewed(f"{sort}-renew", f"v0 = {kind.make};"), kind),
        on(MovedOver(f"{sort}-move", "let v1 = v0;"), kind),
        on(Returned(f"{sort}-back", "v0 = v1;"), kind),
        seen(f"{sort}-read", sort, "total += " + kind.read + ";"),
    )


def owning(kind: Kind, give: str, same: str) -> tuple[Move, ...]:
    """The moves of a kind that has one owner: it is given away with the function
    `give` and lent with the function `same`."""
    sort = kind.sort
    return common(kind) + (
        given(f"{sort}-give", sort, "total += " + give + "({});"),
        lending(Fresh(f"{sort}-temp", f"let v0 = {same}({kind.make});"), kind, same),
        lending(Lent(f"{sort}-ref", f"let v1 = {same}(v0);"), kind, same),
        lending(Reset(f"{sort}-set", f"v1 = {same}(v0);"), kind, same),
    )


def copying(name: str, sort: str, text: str) -> Changed:
    move = changed(name, sort, text)
    move.copied = True
    return move


kMaybeType = "Doc[] | undefined"
kIfSome = "if ({0} != undefined) "
kMutCopy = (
    "{ function moved(point: Mut<Point>): int { return point.x; } "
    "total += moved(new Point(1, 2)); }"
)
kMutWider = "{ const circles: Circle[] = [new Circle()]; total += widened(circles); }"
kClone = (
    "{ const handle = new Handle(); const copy = structuredClone(handle); "
    "total += copy.job(); }"
)
kCopyShared = (
    "{ const part: { module: int; item: int } = { module: 1, item: 2 }; "
    "total += drawn(part); }"
)
kCopyWidened = "{ const circles: Circle[] = [new Circle()]; total += owned(circles); }"

kValues = Group(
    "values",
    "the value is not an array of documents",
    owning(kOnes, "kept", "sameOne")
    + (changed("one-write", kOne, "{}.visits += 1;"),)
    + common(kTexts)
    + (copying("text-write", kText, '{} += " and more";'),)
    + owning(kDicts, "emptied", "sameDict")
    + (
        changed("dict-add", kDict, '{}.set("more", new Doc("p"));'),
        changed("dict-put", kDict, '{}.set("first", new Doc("p"));', "p", kFound),
        changed("dict-drop", kDict, '{}.delete("first");', "f", kLost),
        changed("dict-clear", kDict, "{}.clear();", "x", kLost),
        parted(
            Part("dict-item", 'let v1 = v0.get("first");'),
            kDict,
            kDoc,
            'let {} = {}.get("first");',
        ),
        seen("dict-weigh", kDoc, "total += light({});"),
    )
    + owning(kSets, "used", "sameSet")
    + (
        changed("names-add", kSet, '{}.add("first");', "w", kFound),
        changed("names-drop", kSet, '{}.delete("first");', "f", kLost),
        changed("names-clear", kSet, "{}.clear();", "x", kLost),
        seen("names-has", kSet, 'if ({0}.has("first")) {{ total += 1; }}'),
    )
    + owning(kPairs, "split", "samePair")
    + (
        changed("pair-write", kPair, "{}[0].visits += 1;"),
        parted(Part("pair-first", "let v1 = v0[0];"), kPair, kOne, "let {} = {}[0];"),
    )
    + owning(kRecords, "closed", "sameRecord")
    + (
        refilling(changed("record-put", kRecord, "{}.items = made();", "p")),
        parted(
            Part("record-look", "let v1 = same(v0.items);"),
            kRecord,
            kList,
            "let {} = same({}.items);",
            kField,
        ),
    )
    + owning(kMaybes, "drained", "sameMaybe")
    + (
        absent(Made("maybe-none", f"let v0: {kMaybeType} = undefined;")),
        holding(Renewed("maybe-clear", "v0 = undefined;"), kMaybes, "undefined"),
        seen("maybe-if", kMaybe, kIfSome + "{{ total += count({0}); }}"),
        growing(
            changed("maybe-push", kMaybe, kIfSome + '{{ {0}.push(new Doc("p")); }}')
        ),
        parted(
            Converted("maybe-wrap", f"let v1: {kMaybeType} = v0;"),
            kList,
            kMaybe,
            "let {}: " + kMaybeType + " = {};",
        ),
        parted(
            Unwrapped("maybe-or", "let v1 = v0 ?? made();"),
            kMaybe,
            kList,
            "let {} = {} ?? made();",
        ),
    )
    + owning(kResults, "opened", "sameResult")
    + (
        holding(Made("result-bad", "let v0 = tried(false);"), kResults, "tried(false)"),
        parted(
            Unwrapped("result-value", "let v1 = v0.unwrapOr(made());"),
            kResult,
            kList,
            "let {} = {}.unwrapOr(made());",
        ),
    )
    + owning(kJsons, "spent", "sameJson")
    + (
        parted(Part("json-key", "let v1 = v0.name;"), kJson, kKey, "let {} = {}.name;"),
        seen("key-read", kKey, kIfSome + "{{ total += depth({0}); }}"),
    )
    + common(kCounters)
    + (given("counter-give", kCounter, "total += spun({});"),)
    + common(kPoints)
    + (
        given("sequence", kList, "total += (count({0}), consume({0}));"),
        seen(
            "template", kList, "total += `${{{0}.length}} of ${{count({0})}}`.length;"
        ),
        parted(
            Converted("typed", "let v1: Read<Doc[]> = v0;"),
            kList,
            kList,
            "let {}: Read<Doc[]> = {};",
        ),
        Refused("mut-copy", kMutCopy, ("TZ4037",)),
        Refused("mut-wider", kMutWider, ("TZ4038",)),
        Refused("clone", kClone, ("TZ4044",)),
        Refused("copy-shared", kCopyShared, ("TZ4047",)),
        Refused("copy-widened", kCopyWidened, ("TZ4048",)),
    ),
    kHead,
    "",
    (),
    (),
    kNative,
    kPlain,
)
