"""Runs the programs the compiler accepted and compares them with node.

The programs are built into one file with --check-counts (a double free is a panic). Each
one runs in a process of its own, with the report of leaks on and on the strict heap
(TZ_CHECK_FREED: a read of freed memory stops the program). node runs the same text
(the syntax is shared, the types are stripped), so it is a judge that knows nothing about
the ownership check. Where a statement uses what only the compiler has (`take`,
`replace`), node is given plain statements that do the same.

A program that asks conditions from outside is run for every set of answers, in one
process: the answers are the bits of a number that the program is given before each run.
A loop that asks how many times to run takes two bits of another such number. A
`switch` is given the number of each of its cases, and one number more.

Several judges work in one folder at a time: each has a slot, and its files are named
after it.

One program can spoil a whole file: node may never end on it (a loop over an array that
grows), or the compiler may not build it yet. Then the file is cut in two and each half
is judged again, down to the one program that is the trouble. node is given little
memory and little time, so that such a program fails fast.
"""

import os
import subprocess
import time
from collections.abc import Sequence
from concurrent.futures import ThreadPoolExecutor

from walk.moves import Moves
from walk.position import Position

kTimeout = 60
kNodeTimeout = 120
kNode = ["node", "--max-old-space-size=256"]
kAtOnce = 4
kRemovals = 30
kImport = 'import { readLine } from "tz:io";\n\n'
kMain = 'function main(): void {\n  const wanted = readLine() ?? "";\n\n'


def runs_of(position: Position) -> int:
    """How many times a program is run: once for every set of answers it can get."""
    return 2**position.asked * 4**position.rounds * (position.picks + 1)


class Judge:
    def __init__(self, moves: Moves, compiler: str, folder: str, slot: int) -> None:
        self.moves = moves
        self.compiler = compiler
        self.folder = folder
        self.source = f"run{slot}.tz"
        self.stripped = f"run{slot}.ts"
        self.target = os.path.join(folder, f"run{slot}.exe")

    def failures(self, positions: Sequence[Position]) -> Sequence[str | None]:
        """For each program: why it is a hole, or None when it is not."""
        count = len(positions)
        self.write(positions)
        runs = [runs_of(position) for position in positions]
        expected, trouble = self.expected(runs)
        if trouble is None:
            trouble = self.build()
        if trouble is not None and count > 1:
            half = count // 2
            first = list(self.failures(positions[:half]))
            return first + list(self.failures(positions[half:]))
        if trouble is not None:
            return [trouble]
        with ThreadPoolExecutor(kAtOnce) as pool:
            return list(pool.map(self.run, range(count), expected))

    def write(self, positions: Sequence[Position]) -> None:
        """Writes the file to build, which runs the function named on its input, and the
        file for node, which runs them all."""
        functions = "".join(
            self.moves.function(f"p{index}", position.turns)
            for index, position in enumerate(positions)
        )
        picks = "".join(
            f'  if (wanted == "p{index}") {{\n{self.calls(index, position, "    ")}  }}\n'
            for index, position in enumerate(positions)
        )
        every = "".join(
            self.calls(index, position, "") for index, position in enumerate(positions)
        )
        head = self.moves.head
        imports = kImport + self.moves.imports
        program = imports + head + functions + kMain + picks + "}\n\nmain();\n"
        with open(self.path(self.source), "w", encoding="utf-8", newline="") as file:
            file.write(program)
        plain = "".join(
            self.moves.function(f"p{index}", position.turns, True)
            for index, position in enumerate(positions)
        )
        with open(self.path(self.stripped), "w", encoding="utf-8", newline="") as file:
            file.write(self.moves.plain + plain + every)

    def calls(self, index: int, position: Position, indent: str) -> str:
        """The text that runs one program and prints its result, once for every set of
        answers to the conditions it asks and to how many times its loops run."""
        opened: list[str] = []
        given: list[str] = list(self.moves.before)
        if position.asked != 0:
            ways = 2**position.asked
            opened.append(f"for (let ways = 0; ways < {ways}; ways += 1) {{")
            given.append("Flags.start(ways);")
        if position.rounds != 0:
            rounds = 4**position.rounds
            opened.append(f"for (let rounds = 0; rounds < {rounds}; rounds += 1) {{")
            given.append("Turns.start(rounds);")
        if position.picks != 0:
            picks = position.picks + 1
            opened.append(f"for (let picked = 0; picked < {picks}; picked += 1) {{")
            given.append("Picks.start(picked);")
        rows: list[str] = []
        for depth, row in enumerate(opened):
            rows.append("  " * depth + row)
        inner = "  " * len(opened)
        rows.extend(inner + row for row in given)
        call = self.moves.call(f"p{index}", position.turns)
        rows.append(f"{inner}console.log({call});")
        for depth in range(len(opened) - 1, -1, -1):
            rows.append("  " * depth + "}")
        return "".join(f"{indent}{row}\n" for row in rows)

    def build(self) -> str | None:
        """Builds the programs. Returns the trouble, or None."""
        if not self.cleared():
            raise RuntimeError(f"{self.target} is held by a program that still runs")
        command = [
            self.compiler,
            "build",
            "--check-counts",
            "-o",
            self.target,
            self.source,
        ]
        built = subprocess.run(command, cwd=self.folder, capture_output=True)
        if os.path.exists(self.target):
            return None
        text = (built.stdout + built.stderr).decode("utf8", "replace").strip()
        rows = text.splitlines()
        first = next((row for row in rows if "error" in row), rows[0] if rows else "")
        return f"build: {first[:160]}"

    def cleared(self) -> bool:
        """Removes the program built before. A program that was stopped for running
        too long may hold its file a little longer, so the removal is tried again."""
        for _ in range(kRemovals):
            try:
                if os.path.exists(self.target):
                    os.remove(self.target)
                return True
            except PermissionError:
                time.sleep(1)
        return False

    def expected(self, runs: list[int]) -> tuple[list[list[str]], str | None]:
        """What node prints for each program (a line for each of its runs), and the
        trouble with node, if any."""
        command = [*kNode, self.stripped]
        try:
            wanted = subprocess.run(
                command, cwd=self.folder, capture_output=True, timeout=kNodeTimeout
            )
        except subprocess.TimeoutExpired:
            return [], "node: does not end"
        printed = wanted.stdout.decode("utf8", "replace").split()
        if len(printed) != sum(runs):
            note = wanted.stderr.decode("utf8", "replace").strip().splitlines()
            return [], f"node: {note[-1][:160] if note else 'no output'}"
        expected: list[list[str]] = []
        begin = 0
        for count in runs:
            expected.append(printed[begin : begin + count])
            begin += count
        return expected, None

    def run(self, index: int, expected: list[str]) -> str | None:
        """Runs one program. Returns why it is a hole, or None."""
        env = dict(os.environ)
        env["TZ_CHECK_LEAKS"] = "1"
        env["TZ_CHECK_FREED"] = "1"
        try:
            one = subprocess.run(
                [self.target],
                cwd=self.folder,
                input=f"p{index}\n".encode(),
                capture_output=True,
                timeout=kTimeout,
                env=env,
            )
        except subprocess.TimeoutExpired:
            return "run: timeout"
        out = one.stdout.decode("utf8", "replace").split()
        err = one.stderr.decode("utf8", "replace").strip()
        if one.returncode != 0:
            first = err.splitlines()[0][:120] if err else ""
            return f"run: exit {one.returncode}: {first}"
        if "leaked" in err:
            return f"run: {err.splitlines()[-1][:120]}"
        if out != expected:
            return f"run: prints {' '.join(out)}, node prints {' '.join(expected)}"
        return None

    def path(self, name: str) -> str:
        return os.path.join(self.folder, name)
