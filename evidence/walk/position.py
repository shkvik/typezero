"""A position: a program and what is known after its last statement."""

from collections.abc import Callable, Sequence
from typing import NamedTuple, Self

from walk.state import State, kDead, root_of
from walk.turn import Turn

Context = tuple[tuple[str, str, int, str, str, str], ...]
Sizes = tuple[tuple[str, tuple[int, ...]], ...]
SavedKey = tuple[str, tuple[str, ...], tuple[str, ...], tuple[str, ...], str, Sizes]
Holds = frozenset[str]
Uses = tuple[tuple[int, tuple[str, ...]], ...]
FrameKey = tuple[
    str, SavedKey | None, int, int, tuple[SavedKey, ...], Uses, tuple[int, ...]
]
Shape = tuple[str, bool]
Key = tuple[
    str,
    Context,
    tuple[FrameKey, ...],
    tuple[int, int, int],
    str,
    Shape,
    bool,
    Sizes,
]

kLoopKinds = frozenset({"while", "do", "for", "each"})
kLabelKinds = frozenset({"label"})
kBreakKinds = kLoopKinds | frozenset({"case", "default"})

kList = "list"
kDoc = "doc"
kHolder = "holder"
kFn = "fn"

kOwn = "o"
kGone = "g"
kNone = "n"
kPart = "p"
kTemp = "t"
kRead = "r"
kWrite = "w"
kItem = "i"
kField = "f"
kCaptured = "c"
kCapturedWrite = "d"
kCapturedGive = "e"
kCaptures = (kCaptured, kCapturedWrite, kCapturedGive)
kKeeper = "keeper"
kLentRead = "R"
kLentWrite = "M"
kLentNamed = "L"
kAbsent = "z"
kWays = (kRead, kWrite, kField, "l", "u", "a")
kFull = 3
kWhole = (kOwn, kGone, kNone, kPart, kLentRead, kLentWrite, kLentNamed)


def text_of(tags: Holds) -> str:
    return ",".join(sorted(tags))


def shown_sizes(sizes: dict[str, frozenset[int]], names: set[str] | None) -> Sizes:
    """The arrays that lost items, each with how many it may have now: all of them, or
    those with the names."""
    return tuple(
        (name, tuple(sorted(found)))
        for name, found in sorted(sizes.items())
        if names is None or name in names
    )


def forms_of(holds: Holds) -> set[str]:
    """The forms of what a variable holds: "o" a value of its own (also one that is given
    away by now, and one that holds nothing inside), "b" a borrow."""
    forms: set[str] = set()
    for held in holds:
        forms.add("o" if held in (kOwn, kGone, kNone, kPart) else "b")
    return forms


class Saved(NamedTuple):
    """What was known at some earlier point: the state of the compiler and, of each
    variable, what the walk had noted (see Position)."""

    state: State
    dirty: tuple[frozenset[str], ...]
    held: tuple[frozenset[str], ...]
    now: tuple[Holds, ...]
    kept: Holds
    sizes: Sizes

    def key(self) -> SavedKey:
        shown: list[str] = []
        for name in sorted(self.state):
            flags, loans = self.state[name]
            held = "".join(">" + loan for loan in sorted(loans))
            shown.append(f"{name}:{flags}{held}")
        dirty = tuple("".join(sorted(tags)) for tags in self.dirty)
        forms = tuple("".join(sorted(tags)) for tags in self.held)
        now = tuple(text_of(holds) for holds in self.now)
        kept = text_of(self.kept)
        return (" ".join(shown), dirty, forms, now, kept, self.sizes)


class Frame(NamedTuple):
    """Something that is open in the program. A "block" keeps nothing. A "then" (the first
    branch of an `if`) keeps the point before the `if`: the other branch starts there, and
    without one that is the other way to the end. An "else" keeps the end of the first
    branch: it is the other way to the end.

    A loop ("while", "for", "each") keeps the point before it: the way on which its body
    does not run. A "do" keeps nothing: its body runs at least once. An "each" goes over
    the variable `over`, or over a value that has no variable (-1). A "label" is a block
    with a name. `jumped` are the points a jump leaves the frame from, or goes back to
    the head of the loop from: each of them is one more way to the end of the frame.

    A `switch` is one frame for all its cases, a "case" while more cases may follow and a
    "default" in the last one. A "case" keeps the point before the `switch`: every case
    starts there, and without a "default" that is one more way to the end. `cases` is
    how many cases the `switch` has so far.

    The body of a loop runs again from what its end leaves. So a loop keeps what its
    body has done so far to every variable that was there before it (`born` is how many
    there were), while the variable was still as the loop found it: `uses` are the
    moves, by variable (-1 for a move that names none), and `shut` are the variables the
    body has changed since. The second run meets these moves with another state, and
    two bodies that differ in them are two positions."""

    kind: str
    saved: Saved | None
    over: int = -1
    jumped: tuple[Saved, ...] = ()
    cases: int = 0
    born: int = 0
    uses: Uses = ()
    shut: frozenset[int] = frozenset()

    def key(self) -> FrameKey:
        saved = self.saved.key() if self.saved is not None else None
        jumped = tuple(sorted({way.key() for way in self.jumped}))
        shut = tuple(sorted(self.shut))
        return (self.kind, saved, self.over, self.cases, jumped, self.uses, shut)

    def used(self, names: list[int], move: str, changed: list[int]) -> "Frame":
        """The frame after a move in its body that names the variables and changes
        some variables."""
        uses = {index: set(moves) for index, moves in self.uses}
        for index in names:
            if index not in self.shut and index < self.born:
                uses.setdefault(index, set()).add(move)
        shown = tuple(
            sorted((index, tuple(sorted(moves))) for index, moves in uses.items())
        )
        shut = self.shut | {index for index in changed if index < self.born}
        return self._replace(uses=shown, shut=shut)


class Position:
    """The turns made so far, the state the compiler printed after them, and what the
    walk knows itself. Two programs with one key are one position."""

    def __init__(
        self,
        turns: list[Turn],
        kinds: list[str],
        sorts: list[str],
        scopes: list[int],
        frames: list[Frame],
        dirty: list[set[str]],
        held: list[set[str]],
        now: list[Holds],
        state: State,
        asked: int,
        rounds: int,
        spent: int,
        picks: int,
        kept: Holds,
        shape: str,
        begun: bool,
        sizes: dict[str, frozenset[int]],
    ) -> None:
        self.turns = turns
        # of each variable: how it is declared, "const", "let" or "param"
        self.kinds = kinds
        # of each variable: what it is, an array of documents (kList), one document
        # that may be absent (kDoc), an object that owns an array in a field (kHolder),
        # a function that uses variables of the program (kFn), or one of the kinds of
        # values the group `values` names
        self.sorts = sorts
        # of each variable: the depth of its block, or -1 when its block has ended
        self.scopes = scopes
        # what is open, from the outside in
        self.frames = frames
        # of each variable: what happened to the target of its borrow
        self.dirty = dirty
        # of each variable: every form of what it has held, "o" a value of its own, "b"
        # a borrow
        self.held = held
        # of each variable: what the walk itself thinks it holds now. One entry for each
        # thing it may hold, by the way the program came here: "o" a value of its own,
        # "g" nothing, its value is given away, "n" a value of its own that holds
        # nothing inside (`undefined`, an error), "p" a value whose field is given
        # away, "t" a borrow of a value that has no
        # variable, "r1" a borrow of the value of variable 1 for reading, "w1" the same
        # for writing, "i1" a borrow of an item of that value, "c1" a function that
        # reads variable 1 itself, whatever it holds. The compiler is not asked, so a compiler that prints a wrong state
        # cannot hide it
        self.now = now
        # as the compiler printed it
        self.state = state
        # how many conditions the program asks from outside
        self.asked = asked
        # how many loops of the program ask from outside how many times to run
        self.rounds = rounds
        # how much of the bound on conditions the program has taken
        self.spent = spent
        # how many cases the largest `switch` of the program has
        self.picks = picks
        # what the keeper of the program holds, by the walk's own account: the function
        # put there last, or one of several when the program came here by several ways
        self.kept = kept
        # what stands around the body: "m" the function is a method of a class, "o" it
        # gives back an array, "l" it gives back a borrow of a parameter
        self.shape = shape
        # whether the body has begun: after that the function cannot be shaped
        self.begun = begun
        # of each array that lost items: how many it may have now, 0, 1 or 2, or
        # kFull for a new array and for one that has more. An array that is not here
        # has kFull. The name is the variable that owns the array ("v0", also for the
        # array in the field of an object), or the name of a value that lives longer
        # than the program. What a move reads from an array depends on this, and the
        # compiler does not print it
        self.sizes = sizes

    @classmethod
    def start(cls) -> Self:
        """The empty function."""
        nothing: Holds = frozenset()
        return cls(
            [], [], [], [], [], [], [], [], {}, 0, 0, 0, 0, nothing, "", False, {}
        )

    def after(self, turn: Turn) -> Self:
        """A copy with one more turn. The move of the turn then applies itself to it, and
        the compiler gives it a new state."""
        return type(self)(
            self.turns + [turn],
            list(self.kinds),
            list(self.sorts),
            list(self.scopes),
            list(self.frames),
            [set(tags) for tags in self.dirty],
            [set(forms) for forms in self.held],
            list(self.now),
            dict(self.state),
            self.asked,
            self.rounds,
            self.spent,
            self.picks,
            self.kept,
            self.shape,
            self.begun,
            dict(self.sizes),
        )

    @property
    def depth(self) -> int:
        """How many blocks and branches are open."""
        return len(self.frames)

    def count(self) -> int:
        """How many variables the program has declared."""
        return len(self.kinds)

    def living(self) -> list[int]:
        """The variables whose block has not ended."""
        return [index for index, scope in enumerate(self.scopes) if scope >= 0]

    def alive(self, sort: str = kList) -> list[int]:
        """The variables of one sort whose block has not ended: the arrays, when no sort
        is named."""
        return [index for index in self.living() if self.sorts[index] == sort]

    def is_dead(self) -> bool:
        """Whether the compiler says that the program cannot come here: it has returned."""
        return kDead in self.state

    def top(self) -> str:
        """The kind of the innermost open frame, or "" when nothing is open."""
        return self.frames[-1].kind if self.frames else ""

    def loans(self, index: int) -> list[str]:
        """What a variable looks at, as the compiler printed it."""
        return self.state.get(f"v{index}", ("", []))[1]

    def holds(self, index: int) -> Holds:
        """What the variable holds now, as the walk itself has followed it."""
        return self.now[index]

    def looks(self, source: int, way: str) -> Holds:
        """What a borrow of a variable holds, for reading (kRead), for writing (kWrite)
        or of one of its items (kItem): a look at the value of the variable when it has
        one of its own, and at what the variable looks at when it borrows."""
        found: set[str] = set()
        for held in self.now[source]:
            if held in kWhole:
                found.add(f"{way}{source}")
            elif held == kTemp:
                found.add(kTemp)
            else:
                found.add(way + held[1:])
        return frozenset(found)

    def looks_on(self, index: int, way: str) -> Holds:
        """What a variable holds after it took a borrow of itself in place of what it
        held: it goes on looking at what it looked at. The compiler accepts that only
        for a variable that has no value of its own on any way."""
        own = f"{way}{index}"
        kept = frozenset(held for held in self.looks(index, way) if held != own)
        return kept or self.now[index]

    def declare(self, kind: str, holds: Holds, sort: str = kList) -> None:
        """A new variable in the current block, declared with "const" or "let", that
        begins with what is given. It is an array, when no sort is named."""
        self.kinds.append(kind)
        self.sorts.append(sort)
        self.scopes.append(self.depth)
        self.dirty.append(set())
        self.held.append(forms_of(holds))
        self.now.append(holds)

    def hold(self, index: int, holds: Holds) -> None:
        """The variable was given something in place of what it held."""
        self.held[index] |= forms_of(holds)
        self.now[index] = holds

    def give(self, index: int) -> None:
        """The value of the variable is given away: a variable that had one of its own
        has nothing. A borrow is copied, so it stays."""
        own = (kOwn, kNone)
        left = {kGone if held in own else held for held in self.now[index]}
        self.now[index] = frozenset(left)
        if not left & {kOwn, kNone, kPart, kLentRead, kLentWrite, kLentNamed}:
            self.sizes.pop(f"v{index}", None)

    def whole(self, index: int) -> list[str]:
        """The names of the arrays a variable may hold or look at as a whole: its own,
        the one of the variable it borrows from, or a value that lives longer than the
        program. A value without a variable has no name."""
        names: set[str] = set()
        for held in self.now[index]:
            if held in kWhole:
                names.add(f"v{index}")
            elif held[0] in kWays and held[1:2] == ":":
                names.add(held[2:])
            elif held[0] in kWays and held[1:].isdigit():
                names.add(f"v{held[1:]}")
        return sorted(names)

    def sizes_of(self, names: Sequence[str]) -> frozenset[int]:
        """How many items the arrays with the names may have."""
        found: set[int] = set()
        for name in names:
            found |= self.sizes.get(name, frozenset({kFull}))
        return frozenset(found) if found else frozenset({kFull})

    def size(self, name: str, sizes: frozenset[int]) -> None:
        """The array with the name has that many items from now on."""
        if sizes == frozenset({kFull}):
            self.sizes.pop(name, None)
        else:
            self.sizes[name] = sizes

    def resize(self, names: Sequence[str], step: Callable[[int], int]) -> None:
        """Every item count of the arrays changes by the step. When the move may have
        been made on one of several arrays, each of them may also be as it was."""
        for name in names:
            before = self.sizes_of([name])
            after = frozenset(step(size) for size in before)
            self.size(name, after if len(names) == 1 else before | after)

    def grow(self, names: Sequence[str]) -> None:
        """The arrays got one more item."""
        self.resize(names, lambda size: min(size + 1, kFull))

    def shrink(self, names: Sequence[str]) -> None:
        """The arrays lost their last item, if they had one."""
        self.resize(names, lambda size: max(size - 1, 0))

    def empty(self, names: Sequence[str]) -> None:
        """The arrays lost every item."""
        self.resize(names, lambda size: 0)

    def refill(self, names: Sequence[str]) -> None:
        """New arrays stand where the arrays were."""
        self.resize(names, lambda size: kFull)

    def carry(self, name: str, source: int) -> None:
        """The array with the name is from now on the one a variable holds."""
        self.size(name, self.sizes_of(self.whole(source)))

    def item_of(self, source: int, at: int = 0) -> Holds:
        """What a look at the item of a variable holds, the first one or the one at the
        place: a borrow of the item, or nothing when the array is that short."""
        sizes = self.sizes_of(self.whole(source))
        found: set[str] = set()
        if any(size > at for size in sizes):
            found |= self.looks(source, kItem)
        if any(size <= at for size in sizes):
            found.add(kAbsent)
        return frozenset(found)

    def pulled(self, source: int) -> Holds:
        """What the last item taken out of the array of a variable is: an item, or
        nothing when the array is empty."""
        sizes = self.sizes_of(self.whole(source))
        found: set[str] = set()
        if any(size > 0 for size in sizes):
            found.add(kOwn)
        if 0 in sizes:
            found.add(kNone)
        return frozenset(found)

    def part(self, index: int) -> None:
        """A field of the value of the variable is given away."""
        left = {kPart if held == kOwn else held for held in self.now[index]}
        self.now[index] = frozenset(left)

    def fill(self, index: int) -> None:
        """The field that was given away has a value again."""
        whole = {kOwn if held == kPart else held for held in self.now[index]}
        self.now[index] = frozenset(whole)

    def maybe_give(self, index: int) -> None:
        """The value of the variable is given away on one way and stays on another."""
        if kOwn in self.now[index]:
            self.now[index] |= {kGone}

    def forget(self, index: int) -> None:
        """The variable took a new borrow or a new value: what happened to the old
        one is gone."""
        self.dirty[index] = set()
        self.sizes.pop(f"v{index}", None)

    def mark(self, target: int, tag: str) -> None:
        """Something happened to a variable: every variable that looks at it notes it,
        and so does every function that uses it."""
        used = {way + str(target) for way in kCaptures}
        for index in range(len(self.kinds)):
            if any(root_of(loan) == f"v{target}" for loan in self.loans(index)):
                self.dirty[index].add(tag)
            elif used & self.now[index]:
                self.dirty[index].add(tag)

    def mark_root(self, root: str, tag: str) -> None:
        """Something happened to what has the name, which is not a variable of the walk
        (`this`): every variable that looks at it notes it."""
        for index in range(len(self.kinds)):
            if any(root_of(loan) == root for loan in self.loans(index)):
                self.dirty[index].add(tag)

    def mark_named(self, name: str, tag: str) -> None:
        """Something happened to a value that lives longer than the program and has the
        name: every variable that, by the walk's own account, looks at it notes it."""
        ending = ":" + name
        for index in range(len(self.kinds)):
            if any(held.endswith(ending) for held in self.now[index]):
                self.dirty[index].add(tag)

    def mark_through(self, target: int, tag: str) -> None:
        """Something happened to the value a variable looks at: every other variable that
        looks at the same value notes it."""
        roots = {root_of(loan) for loan in self.loans(target)}
        for index in range(len(self.kinds)):
            if index == target:
                continue
            if any(root_of(loan) in roots for loan in self.loans(index)):
                self.dirty[index].add(tag)

    def inherit(self, target: int, source: int) -> None:
        """A variable took what another one holds, and with it what is noted about it."""
        self.dirty[target] = set(self.dirty[source])
        self.size(f"v{target}", self.sizes_of([f"v{source}"]))

    def enter(self) -> None:
        """A block begins."""
        self.frames.append(Frame("block", None))

    def enter_then(self) -> None:
        """The first branch of an `if` begins."""
        self.frames.append(Frame("then", self.saved()))

    def turn_else(self) -> None:
        """The first branch of an `if` ends and the other one begins, from the point
        before the `if`."""
        self.end_scope()
        frame = self.frames.pop()
        ended = self.saved()
        if frame.saved is not None:
            self.restore(frame.saved)
        self.frames.append(Frame("else", ended))

    def enter_loop(self, kind: str, over: int = -1) -> None:
        """A loop begins: a "while", a "do", a "for", or an "each" that goes over a
        variable (`over`) or over a value that has no variable."""
        saved = None if kind == "do" else self.saved()
        self.frames.append(Frame(kind, saved, over, born=len(self.kinds)))

    def note_use(self, turn: Turn, before: Self, names: bool) -> None:
        """A move was made: every loop that was open before it notes it. `names` says
        whether the numbers of the turn are variables."""
        named = [index for index in (turn.first, turn.second) if index >= 0]
        if not names or not named:
            named = [-1]
        changed = [
            index
            for index in range(len(before.kinds))
            if self.now[index] != before.now[index]
            or self.dirty[index] != before.dirty[index]
            or self.sizes.get(f"v{index}") != before.sizes.get(f"v{index}")
        ]
        for depth in range(min(len(self.frames), len(before.frames))):
            frame = self.frames[depth]
            if frame.kind in kLoopKinds:
                self.frames[depth] = frame.used(named, turn.move, changed)

    def enter_label(self) -> None:
        """A block with a name begins."""
        self.frames.append(Frame("label", None))

    def enter_switch(self) -> None:
        """A `switch` begins, and its first case with it."""
        self.frames.append(Frame("case", self.saved(), cases=1))
        self.picks = max(self.picks, 1)

    def turn_case(self, kind: str) -> None:
        """The next case of a `switch` begins ("case"), or its last one ("default"). The
        variables of the case before are gone. The program comes here from the point
        before the `switch`, and also from the end of the case before, when that one
        does not end with a jump."""
        self.end_scope()
        frame = self.frames[-1]
        before = frame.saved
        if before is not None:
            if self.is_dead():
                self.restore(before)
            else:
                self.join(before)
        count = frame.cases + 1
        kept = before if kind == "case" else None
        self.frames[-1] = Frame(kind, kept, frame.over, frame.jumped, count)
        self.picks = max(self.picks, count)

    def within(self, kinds: frozenset[str]) -> list[int]:
        """The open frames of the kinds, from the outside in, each by its depth."""
        return [depth for depth, frame in enumerate(self.frames) if frame.kind in kinds]

    def jump(self, kinds: frozenset[str]) -> None:
        """A jump to the end of the innermost frame of one of the kinds, or back to its
        head: this point is one more way to the end of that frame."""
        depth = self.within(kinds)[-1]
        frame = self.frames[depth]
        self.frames[depth] = frame._replace(jumped=frame.jumped + (self.saved(),))

    def leave(self) -> None:
        """A block, an `if` or a loop ends: its variables are gone, and what was noted on
        the other ways to this point is noted here too."""
        self.end_scope()
        frame = self.frames.pop()
        if frame.saved is not None:
            self.join(frame.saved)
        for way in frame.jumped:
            self.join(way)

    def end_scope(self) -> None:
        """The variables of the innermost frame are gone."""
        depth = self.depth
        for index, scope in enumerate(self.scopes):
            if scope == depth:
                self.sizes.pop(f"v{index}", None)
        self.scopes = [-1 if scope == depth else scope for scope in self.scopes]

    def saved(self) -> Saved:
        return Saved(
            dict(self.state),
            tuple(frozenset(tags) for tags in self.dirty),
            tuple(frozenset(forms) for forms in self.held),
            tuple(self.now),
            self.kept,
            shown_sizes(self.sizes, None),
        )

    def restore(self, saved: Saved) -> None:
        """Goes back to an earlier point. The variables declared after it keep what is
        noted about them: their block has ended."""
        self.state = dict(saved.state)
        for index, tags in enumerate(saved.dirty):
            self.dirty[index] = set(tags)
        for index, forms in enumerate(saved.held):
            self.held[index] = set(forms)
        for index, holds in enumerate(saved.now):
            self.now[index] = holds
        self.kept = saved.kept
        self.sizes = {name: frozenset(found) for name, found in saved.sizes}

    def join(self, saved: Saved) -> None:
        """Two ways meet: what was noted on either of them holds from here on, and a
        variable holds what it held on one way or on the other. The state of the compiler
        after the meeting comes from the compiler."""
        for index, tags in enumerate(saved.dirty):
            self.dirty[index] |= tags
        for index, forms in enumerate(saved.held):
            self.held[index] |= forms
        for index, holds in enumerate(saved.now):
            self.now[index] |= holds
        self.kept |= saved.kept
        other = {name: frozenset(found) for name, found in saved.sizes}
        full = frozenset({kFull})
        for name in sorted(set(self.sizes) | set(other)):
            self.size(name, self.sizes.get(name, full) | other.get(name, full))

    def key(self) -> Key:
        alive = self.living()
        needed = set(f"v{index}" for index in alive)
        if kKeeper in self.state:
            needed.add(kKeeper)
        for index in alive:
            for loan in self.loans(index):
                needed.add(root_of(loan))
        shown: list[str] = []
        for name in sorted(needed):
            flags, loans = self.state.get(name, ("?", []))
            held = "".join(">" + loan for loan in sorted(loans))
            shown.append(f"{name}:{flags}{held}")
        context = tuple(
            (
                self.kinds[index],
                self.sorts[index],
                self.scopes[index],
                "".join(sorted(self.dirty[index])),
                "".join(sorted(self.held[index])),
                text_of(self.now[index]) if self.scopes[index] >= 0 else "",
            )
            for index in range(len(self.kinds))
        )
        frames = tuple(frame.key() for frame in self.frames)
        budget = (self.asked, self.rounds, self.spent)
        kept = text_of(self.kept)
        shape = (self.shape, self.begun)
        dead = self.is_dead()
        named = {name for name in self.sizes if not name[1:].isdigit()}
        sizes = shown_sizes(self.sizes, named | {f"v{index}" for index in alive})
        return (" ".join(shown), context, frames, budget, kept, shape, dead, sizes)
