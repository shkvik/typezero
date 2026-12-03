"""Builds programs of strings and compares what they print with node.

The programs go in one file: the built file runs the function named on its input, node
runs them all. A program is run on the strict heap with the check of leaks, so a read of
freed memory, a second free and a lost string each stop it or show at its end. A hole is
a program that prints another number than node, stops, or loses memory.
"""

import os
import subprocess
from collections.abc import Sequence
from concurrent.futures import ThreadPoolExecutor

from texts.moves import function, kHead

kTimeout = 60
kNodeTimeout = 120
kNode = ["node", "--max-old-space-size=256"]
kAtOnce = 4
kImport = 'import { readLine } from "tz:io";\n\n'
kMain = 'function main(): void {\n  const wanted = readLine() ?? "";\n\n'

Program = tuple[int, ...]


class Judge:
    def __init__(self, compiler: str, folder: str, slot: int) -> None:
        self.compiler = compiler
        self.folder = folder
        self.source = f"run{slot}.tz"
        self.stripped = f"run{slot}.ts"
        self.target = os.path.join(folder, f"run{slot}.exe")

    def failures(self, programs: Sequence[Program]) -> list[str | None]:
        """For each program: why it is a hole, or None when it is not."""
        count = len(programs)
        self.write(programs)
        expected, trouble = self.expected(count)
        if trouble is None:
            trouble = self.build()
        if trouble is not None and count > 1:
            half = count // 2
            return self.failures(programs[:half]) + self.failures(programs[half:])
        if trouble is not None:
            return [trouble]
        with ThreadPoolExecutor(kAtOnce) as pool:
            return list(pool.map(self.run, range(count), expected))

    def write(self, programs: Sequence[Program]) -> None:
        functions = "".join(
            function(f"p{index}", moves) for index, moves in enumerate(programs)
        )
        picks = "".join(
            f'  if (wanted == "p{index}") {{\n    console.log(p{index}());\n  }}\n'
            for index in range(len(programs))
        )
        every = "".join(f"console.log(p{index}());\n" for index in range(len(programs)))
        program = kImport + kHead + functions + kMain + picks + "}\n\nmain();\n"
        with open(self.path(self.source), "w", encoding="utf-8", newline="") as file:
            file.write(program)
        with open(self.path(self.stripped), "w", encoding="utf-8", newline="") as file:
            file.write(kHead + functions + every)

    def build(self) -> str | None:
        """Builds the programs. Returns the trouble, or None."""
        if os.path.exists(self.target):
            os.remove(self.target)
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

    def expected(self, count: int) -> tuple[list[str], str | None]:
        """What node prints for each program, and the trouble with node, if any."""
        command = [*kNode, self.stripped]
        try:
            wanted = subprocess.run(
                command, cwd=self.folder, capture_output=True, timeout=kNodeTimeout
            )
        except subprocess.TimeoutExpired:
            return [], "node: does not end"
        printed = wanted.stdout.decode("utf8", "replace").split()
        if len(printed) != count:
            note = wanted.stderr.decode("utf8", "replace").strip().splitlines()
            return [], f"node: {note[-1][:160] if note else 'no output'}"
        return printed, None

    def run(self, index: int, expected: str) -> str | None:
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
