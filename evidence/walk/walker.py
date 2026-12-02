"""The breadth-first walk over the states of the ownership check.

A position is what the compiler prints after the last statement of a small function, plus
what the walk itself knows. A turn is one move made from a position. Every new pair
(position, turn) is written as a function and checked by the compiler; when the compiler
accepts it, it is built, run and compared with node. A position that was seen is not
walked again: it is the same position reached another way.

A hole is a program the compiler accepts that crashes, panics, leaks or prints another
number than node.

The programs of a level are checked and run in parts, several parts at a time.
"""

import os
import time
from collections.abc import Callable, Sequence
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field

from walk.bounds import Bounds
from walk.checker import Checker
from walk.group import Group
from walk.judge import Judge
from walk.moves import Moves
from walk.position import Key, Position

kBatch = 300
kAtOnce = 16


@dataclass
class Result:
    """What a walk found. A row of `levels` is: the level, the positions walked from, the
    pairs, the accepted programs and the new positions."""

    bounds: Bounds
    levels: list[tuple[int, int, int, int, int]] = field(
        default_factory=list[tuple[int, int, int, int, int]]
    )
    positions: int = 0
    pairs: int = 0
    accepted: int = 0
    rejected: dict[str, int] = field(default_factory=dict[str, int])
    holes: list[tuple[Position, str]] = field(
        default_factory=list[tuple[Position, str]]
    )
    left: int = 0
    seconds: float = 0.0


def parted(positions: Sequence[Position], size: int) -> list[Sequence[Position]]:
    """The positions in parts of the size, the last one may be smaller."""
    return [positions[begin : begin + size] for begin in range(0, len(positions), size)]


class Walker:
    def __init__(
        self,
        groups: Sequence[Group],
        bounds: Bounds,
        compiler: str,
        folder: str,
        say: Callable[[str], None],
    ) -> None:
        os.makedirs(folder, exist_ok=True)
        self.folder = folder
        self.moves = Moves(groups)
        self.bounds = bounds
        slots = range(kAtOnce)
        self.checkers = [Checker(self.moves, compiler, folder, slot) for slot in slots]
        self.judges = [Judge(self.moves, compiler, folder, slot) for slot in slots]
        self.say = say
        self.seen: set[Key] = set()

    def walk(
        self,
        noted: Callable[[Result], object] | None = None,
        enough: Callable[[Result], bool] | None = None,
    ) -> Result:
        """Walks to the end, or as far as the bounds allow. `noted` is called after every
        level with what is found so far, so that a walk that is stopped leaves it. The
        walk also stops after a level when `enough` says so."""
        started = time.time()
        result = Result(self.bounds)
        root = Position.start()
        root.begun = not any(move.starts for move in self.moves.order)
        self.seen = {root.key()}
        frontier = [root]
        for level in range(1, self.bounds.levels + 1):
            checked, opened = self.children(frontier)
            pairs = len(checked) + len(opened)
            result.pairs += pairs
            following = self.new_among(opened)
            passed = self.accepted(checked, result)
            following += self.new_among(self.sound(passed, result))
            result.levels.append(
                (level, len(frontier), pairs, len(passed), len(following))
            )
            self.say(
                f"level {level}: from {len(frontier)} positions, {pairs} pairs, "
                f"{len(passed)} accepted, {len(following)} new positions, "
                f"holes {len(result.holes)}, {time.time() - started:.0f} s"
            )
            frontier = following
            result.positions = len(self.seen)
            result.left = len(frontier)
            result.seconds = time.time() - started
            if noted is not None:
                noted(result)
            if not frontier:
                break
            if enough is not None and enough(result):
                break
        return result

    def children(
        self, frontier: Sequence[Position]
    ) -> tuple[list[Position], list[Position]]:
        """Every turn from every position: the children the compiler is asked about, and
        the ones that only opened something."""
        checked: list[Position] = []
        opened: list[Position] = []
        for position in frontier:
            for turn in self.moves.turns_from(position, self.bounds):
                child = self.moves.after(position, turn)
                if self.moves.is_checked(turn):
                    checked.append(child)
                else:
                    opened.append(child)
        return checked, opened

    def accepted(self, children: Sequence[Position], result: Result) -> list[Position]:
        """The children the compiler accepts, each with its new state."""
        passed: list[Position] = []
        parts = parted(children, kBatch * 4)
        answers = self.spread(
            lambda slot, part: self.checkers[slot].verdicts(part), parts
        )
        for part, verdicts in zip(parts, answers):
            for child, verdict in zip(part, verdicts):
                if verdict.state is not None:
                    child.state = verdict.state
                    passed.append(child)
                else:
                    result.rejected[verdict.code] = (
                        result.rejected.get(verdict.code, 0) + 1
                    )
        result.accepted += len(passed)
        return passed

    def sound(self, passed: Sequence[Position], result: Result) -> list[Position]:
        """The accepted children that run as node says; the others are holes."""
        sound: list[Position] = []
        parts = parted(passed, kBatch)
        answers = self.spread(
            lambda slot, part: self.judges[slot].failures(part), parts
        )
        for part, failures in zip(parts, answers):
            for child, why in zip(part, failures):
                if why is None:
                    sound.append(child)
                else:
                    result.holes.append((child, why))
        return sound

    def spread[Answer](
        self,
        work: Callable[[int, Sequence[Position]], Answer],
        parts: Sequence[Sequence[Position]],
    ) -> list[Answer]:
        """Does the work on every part, a few parts at a time, each in a slot of its
        own. The answers come in the order of the parts."""
        answers: list[Answer] = []
        with ThreadPoolExecutor(kAtOnce) as pool:
            for begin in range(0, len(parts), kAtOnce):
                group = parts[begin : begin + kAtOnce]
                answers.extend(pool.map(work, range(len(group)), group))
        return answers

    def new_among(self, positions: Sequence[Position]) -> list[Position]:
        """The positions that were not seen before; they are seen from now on."""
        fresh: list[Position] = []
        for position in positions:
            key = position.key()
            if key not in self.seen:
                self.seen.add(key)
                fresh.append(position)
        return fresh
