"""A position: a program and what is known after its last statement."""

from typing import NamedTuple, Self

from walk.state import State, kDead, root_of
from walk.turn import Turn

Context = tuple[tuple[str, int, str, str, str], ...]
SavedKey = tuple[str, tuple[str, ...], tuple[str, ...], tuple[str, ...]]
FrameKey = tuple[str, SavedKey | None, int, tuple[SavedKey, ...]]
Key = tuple[str, Context, tuple[FrameKey, ...], tuple[int, int, int], bool]

kLoopKinds = frozenset({"while", "do", "for", "each"})
kLabelKinds = frozenset({"label"})


class Saved(NamedTuple):
    """What was known at some earlier point: the state of the compiler and, of each
    variable, what the walk had noted (see Position)."""

    state: State
    dirty: tuple[frozenset[str], ...]
    held: tuple[frozenset[str], ...]
    now: tuple[str, ...]

    def key(self) -> SavedKey:
        shown: list[str] = []
        for name in sorted(self.state):
            flags, loans = self.state[name]
            held = "".join(">" + loan for loan in sorted(loans))
            shown.append(f"{name}:{flags}{held}")
        dirty = tuple("".join(sorted(tags)) for tags in self.dirty)
        forms = tuple("".join(sorted(tags)) for tags in self.held)
        return (" ".join(shown), dirty, forms, self.now)


class Frame(NamedTuple):
    """Something that is open in the program. A "block" keeps nothing. A "then" (the first
    branch of an `if`) keeps the point before the `if`: the other branch starts there, and
    without one that is the other way to the end. An "else" keeps the end of the first
    branch: it is the other way to the end.

    A loop ("while", "for", "each") keeps the point before it: the way on which its body
    does not run. A "do" keeps nothing: its body runs at least once. An "each" goes over
    the variable `over`, or over a value that has no variable (-1). A "label" is a block
    with a name. `jumped` are the points a jump leaves the frame from, or goes back to
    the head of the loop from: each of them is one more way to the end of the frame."""

    kind: str
    saved: Saved | None
    over: int = -1
    jumped: tuple[Saved, ...] = ()

    def key(self) -> FrameKey:
        saved = self.saved.key() if self.saved is not None else None
        return (self.kind, saved, self.over, tuple(way.key() for way in self.jumped))


class Position:
    """The turns made so far, the state the compiler printed after them, and what the
    walk knows itself. Two programs with one key are one position."""

    def __init__(
        self,
        turns: list[Turn],
        kinds: list[str],
        scopes: list[int],
        frames: list[Frame],
        dirty: list[set[str]],
        held: list[set[str]],
        now: list[str],
        state: State,
        asked: int,
        rounds: int,
        spent: int,
    ) -> None:
        self.turns = turns
        # of each variable: how it is declared, "const" or "let"
        self.kinds = kinds
        # of each variable: the depth of its block, or -1 when its block has ended
        self.scopes = scopes
        # what is open, from the outside in
        self.frames = frames
        # of each variable: what happened to the target of its borrow
        self.dirty = dirty
        # of each variable: everything it has held, "o" a value of its own, "b" a borrow
        self.held = held
        # of each variable: what the walk itself thinks it holds now, "o" a value of its
        # own, "b" a borrow, "x" one or the other by the way the program came here; the
        # compiler is not asked, so a compiler that prints a wrong state cannot hide it
        self.now = now
        # as the compiler printed it
        self.state = state
        # how many conditions the program asks from outside
        self.asked = asked
        # how many loops of the program ask from outside how many times to run
        self.rounds = rounds
        # how much of the bound on conditions the program has taken
        self.spent = spent

    @classmethod
    def start(cls) -> Self:
        """The empty function."""
        return cls([], [], [], [], [], [], [], {}, 0, 0, 0)

    def after(self, turn: Turn) -> Self:
        """A copy with one more turn. The move of the turn then applies itself to it, and
        the compiler gives it a new state."""
        return type(self)(
            self.turns + [turn],
            list(self.kinds),
            list(self.scopes),
            list(self.frames),
            [set(tags) for tags in self.dirty],
            [set(forms) for forms in self.held],
            list(self.now),
            dict(self.state),
            self.asked,
            self.rounds,
            self.spent,
        )

    @property
    def depth(self) -> int:
        """How many blocks and branches are open."""
        return len(self.frames)

    def count(self) -> int:
        """How many variables the program has declared."""
        return len(self.kinds)

    def alive(self) -> list[int]:
        """The variables whose block has not ended."""
        return [index for index, scope in enumerate(self.scopes) if scope >= 0]

    def is_dead(self) -> bool:
        """Whether the compiler says that the program cannot come here: it has returned."""
        return kDead in self.state

    def top(self) -> str:
        """The kind of the innermost open frame, or "" when nothing is open."""
        return self.frames[-1].kind if self.frames else ""

    def loans(self, index: int) -> list[str]:
        """What a variable looks at, as the compiler printed it."""
        return self.state.get(f"v{index}", ("", []))[1]

    def form(self, index: int) -> str:
        """What the variable holds now, as the walk itself has followed it: "o" a value
        of its own, "b" a borrow, "x" one or the other."""
        return self.now[index]

    def declare(self, kind: str, form: str) -> None:
        """A new variable in the current block, declared with "const" or "let", that
        begins with a value of its own ("o") or with a borrow ("b")."""
        self.kinds.append(kind)
        self.scopes.append(self.depth)
        self.dirty.append(set())
        self.held.append({form})
        self.now.append(form)

    def hold(self, index: int, form: str) -> None:
        """The variable was given a value of its own ("o"), a borrow ("b"), or what a
        variable that holds one or the other holds ("x")."""
        self.held[index].add(form)
        self.now[index] = form

    def forget(self, index: int) -> None:
        """The variable took a new borrow: what happened to the old target is gone."""
        self.dirty[index] = set()

    def mark(self, target: int, tag: str) -> None:
        """Something happened to a variable: every variable that looks at it notes it."""
        for index in range(len(self.kinds)):
            if any(root_of(loan) == f"v{target}" for loan in self.loans(index)):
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
        self.frames.append(Frame(kind, saved, over))

    def enter_label(self) -> None:
        """A block with a name begins."""
        self.frames.append(Frame("label", None))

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
        self.scopes = [-1 if scope == depth else scope for scope in self.scopes]

    def saved(self) -> Saved:
        return Saved(
            dict(self.state),
            tuple(frozenset(tags) for tags in self.dirty),
            tuple(frozenset(forms) for forms in self.held),
            tuple(self.now),
        )

    def restore(self, saved: Saved) -> None:
        """Goes back to an earlier point. The variables declared after it keep what is
        noted about them: their block has ended."""
        self.state = dict(saved.state)
        for index, tags in enumerate(saved.dirty):
            self.dirty[index] = set(tags)
        for index, forms in enumerate(saved.held):
            self.held[index] = set(forms)
        for index, form in enumerate(saved.now):
            self.now[index] = form

    def join(self, saved: Saved) -> None:
        """Two ways meet: what was noted on either of them holds from here on. The state
        of the compiler after the meeting comes from the compiler."""
        for index, tags in enumerate(saved.dirty):
            self.dirty[index] |= tags
        for index, forms in enumerate(saved.held):
            self.held[index] |= forms
        for index, form in enumerate(saved.now):
            if self.now[index] != form:
                self.now[index] = "x"

    def key(self) -> Key:
        alive = self.alive()
        needed = set(f"v{index}" for index in alive)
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
                self.scopes[index],
                "".join(sorted(self.dirty[index])),
                "".join(sorted(self.held[index])),
                self.now[index] if self.scopes[index] >= 0 else "",
            )
            for index in range(len(self.kinds))
        )
        frames = tuple(frame.key() for frame in self.frames)
        budget = (self.asked, self.rounds, self.spent)
        return (" ".join(shown), context, frames, budget, self.is_dead())
