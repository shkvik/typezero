"""Runs the programs the compiler accepted and compares them with node.

The programs are built into one file with --check-counts (a double free is a panic). Each
one runs in a process of its own, with the report of leaks on. node runs the same text
(the syntax is shared, the types are stripped), so it is a judge that knows nothing about
the ownership check.

A program that asks conditions from outside is run for every set of answers, in one
process: the answers are the bits of a number that the program is given before each run.
"""

import os
import subprocess
from collections.abc import Sequence

from walk.moves import Moves
from walk.position import Position

kTimeout = 20
kImport = 'import { readLine } from "tz:io";\n\n'
kMain = 'function main(): void {\n  const wanted = readLine() ?? "";\n\n'


class Judge:
    def __init__(self, moves: Moves, compiler: str, folder: str) -> None:
        self.moves = moves
        self.compiler = compiler
        self.folder = folder
        self.target = os.path.join(folder, "run.exe")

    def failures(self, positions: Sequence[Position]) -> Sequence[str | None]:
        """For each program: why it is a hole, or None when it is not."""
        count = len(positions)
        self.write(positions)
        broken = self.build()
        if broken is not None:
            return [broken] * count
        ways = [2**position.asked for position in positions]
        expected, trouble = self.expected(ways)
        if trouble is not None:
            return [trouble] * count
        return [self.run(index, expected[index]) for index in range(count)]

    def write(self, positions: Sequence[Position]) -> None:
        """Writes run.tz, which runs the function named on its input, and run.ts for node,
        which runs them all."""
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
        program = kImport + head + functions + kMain + picks + "}\n\nmain();\n"
        with open(self.path("run.tz"), "w", encoding="utf-8", newline="") as file:
            file.write(program)
        with open(self.path("run.ts"), "w", encoding="utf-8", newline="") as file:
            file.write(head + functions + every)

    def calls(self, index: int, position: Position, indent: str) -> str:
        """The text that runs one program and prints its result, once for every set of
        answers to the conditions it asks."""
        call = f"{indent}console.log(p{index}());\n"
        if position.asked == 0:
            return call
        ways = 2**position.asked
        return (
            f"{indent}for (let ways = 0; ways < {ways}; ways += 1) {{\n"
            f"{indent}  Flags.start(ways);\n"
            f"  {call}"
            f"{indent}}}\n"
        )

    def build(self) -> str | None:
        """Builds run.tz. Returns the trouble, or None."""
        if os.path.exists(self.target):
            os.remove(self.target)
        command = [
            self.compiler,
            "build",
            "--check-counts",
            "-o",
            self.target,
            "run.tz",
        ]
        built = subprocess.run(command, cwd=self.folder, capture_output=True)
        if os.path.exists(self.target):
            return None
        text = (built.stdout + built.stderr).decode("utf8", "replace").strip()
        rows = text.splitlines()
        first = next((row for row in rows if "error" in row), rows[0] if rows else "")
        return f"build: {first[:160]}"

    def expected(self, ways: list[int]) -> tuple[list[list[str]], str | None]:
        """What node prints for each program (a line for each of its ways), and the
        trouble with node, if any."""
        wanted = subprocess.run(
            ["node", "run.ts"], cwd=self.folder, capture_output=True
        )
        printed = wanted.stdout.decode("utf8", "replace").split()
        if len(printed) != sum(ways):
            note = wanted.stderr.decode("utf8", "replace").strip().splitlines()
            return [], f"node: {note[-1][:160] if note else 'no output'}"
        expected: list[list[str]] = []
        begin = 0
        for count in ways:
            expected.append(printed[begin : begin + count])
            begin += count
        return expected, None

    def run(self, index: int, expected: list[str]) -> str | None:
        """Runs one program. Returns why it is a hole, or None."""
        env = dict(os.environ)
        env["TZ_CHECK_LEAKS"] = "1"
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
