"""A position: a program and what is known after its last statement."""

from typing import Self

from walk.state import State, root_of
from walk.turn import Turn

Key = tuple[str, tuple[tuple[str, int, str, str], ...], int]


class Position:
    """The turns made so far, the state the compiler printed after them, and what the
    walk knows itself. Two programs with one key are one position."""

    def __init__(
        self,
        turns: list[Turn],
        kinds: list[str],
        scopes: list[int],
        depth: int,
        dirty: list[set[str]],
        held: list[set[str]],
        state: State,
    ) -> None:
        self.turns = turns
        # of each variable: how it is declared, "const" or "let"
        self.kinds = kinds
        # of each variable: the depth of its block, or -1 when its block has ended
        self.scopes = scopes
        self.depth = depth
        # of each variable: what happened to the target of its borrow
        self.dirty = dirty
        # of each variable: everything it has held, "o" a value of its own, "b" a borrow
        self.held = held
        # as the compiler printed it
        self.state = state

    @classmethod
    def start(cls) -> Self:
        """The empty function."""
        return cls([], [], [], 0, [], [], {})

    def after(self, turn: Turn) -> Self:
        """A copy with one more turn. The move of the turn then applies itself to it, and
        the compiler gives it a new state."""
        return type(self)(
            self.turns + [turn],
            list(self.kinds),
            list(self.scopes),
            self.depth,
            [set(tags) for tags in self.dirty],
            [set(forms) for forms in self.held],
            dict(self.state),
        )

    def count(self) -> int:
        """How many variables the program has declared."""
        return len(self.kinds)

    def alive(self) -> list[int]:
        """The variables whose block has not ended."""
        return [index for index, scope in enumerate(self.scopes) if scope >= 0]

    def loans(self, index: int) -> list[str]:
        """What a variable looks at, as the compiler printed it."""
        return self.state.get(f"v{index}", ("", []))[1]

    def owns(self, index: int) -> bool:
        """Whether the compiler says that the variable holds a value of its own now."""
        return self.state.get(f"v{index}", ("", []))[0].startswith("1")

    def form(self, index: int) -> str:
        """What the variable holds now: "o" a value of its own, "b" a borrow."""
        return "o" if self.owns(index) else "b"

    def declare(self, kind: str, form: str) -> None:
        """A new variable in the current block, declared with "const" or "let", that
        begins with a value of its own ("o") or with a borrow ("b")."""
        self.kinds.append(kind)
        self.scopes.append(self.depth)
        self.dirty.append(set())
        self.held.append({form})

    def hold(self, index: int, form: str) -> None:
        """The variable was given a value of its own ("o") or a borrow ("b")."""
        self.held[index].add(form)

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
        self.depth += 1

    def leave(self) -> None:
        """A block ends: its variables are gone."""
        self.scopes = [-1 if scope == self.depth else scope for scope in self.scopes]
        self.depth -= 1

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
            )
            for index in range(len(self.kinds))
        )
        return (" ".join(shown), context, self.depth)
