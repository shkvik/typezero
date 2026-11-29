"""Runs the programs the compiler accepted and compares them with node.

The programs are built into one file with --check-counts (a double free is a panic). Each
one runs in a process of its own, with the report of leaks on. node runs the same text
(the syntax is shared, the types are stripped), so it is a judge that knows nothing about
the ownership check.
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
        expected, trouble = self.expected(count)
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
            f'  if (wanted == "p{index}") {{\n    console.log(p{index}());\n  }}\n'
            for index in range(len(positions))
        )
        every = "".join(
            f"console.log(p{index}());\n" for index in range(len(positions))
        )
        head = self.moves.head
        program = kImport + head + functions + kMain + picks + "}\n\nmain();\n"
        with open(self.path("run.tz"), "w", encoding="utf-8", newline="") as file:
            file.write(program)
        with open(self.path("run.ts"), "w", encoding="utf-8", newline="") as file:
            file.write(head + functions + every)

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

    def expected(self, count: int) -> tuple[list[str], str | None]:
        """What node prints for each program, and the trouble with node, if any."""
        wanted = subprocess.run(
            ["node", "run.ts"], cwd=self.folder, capture_output=True
        )
        expected = wanted.stdout.decode("utf8", "replace").split()
        if len(expected) == count:
            return expected, None
        note = wanted.stderr.decode("utf8", "replace").strip().splitlines()
        return expected, f"node: {note[-1][:160] if note else 'no output'}"

    def run(self, index: int, expected: str) -> str | None:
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
        out = one.stdout.decode("utf8", "replace").strip()
        err = one.stderr.decode("utf8", "replace").strip()
        if one.returncode != 0:
            first = err.splitlines()[0][:120] if err else ""
            return f"run: exit {one.returncode}: {first}"
        if "leaked" in err:
            return f"run: {err.splitlines()[-1][:120]}"
        if out != expected:
            return f"run: prints {out}, node prints {expected}"
        return None

    def path(self, name: str) -> str:
        return os.path.join(self.folder, name)
