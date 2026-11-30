"""Asks the compiler about many programs at once.

Several checkers work in one folder at a time: each has a slot, and its file is named
after it.
"""

import os
import re
import subprocess
from collections.abc import Sequence
from typing import NamedTuple

from walk.moves import Moves
from walk.position import Position
from walk.state import State, parsed_state

kState = re.compile("^.*?:([0-9]+):([0-9]+): hint state ?(.*)$")
kError = re.compile("^.*?:([0-9]+):[0-9]+: error ?(TZ[0-9]+)?:? ?(.*)$")
kFlags = ["--ownership", "--quiet", "--states"]


class Verdict(NamedTuple):
    """What the compiler said about a program: the state after its last statement, or,
    when it refused the program, no state and the first error."""

    state: State | None
    code: str = ""
    text: str = ""


class Checker:
    def __init__(self, moves: Moves, compiler: str, folder: str, slot: int) -> None:
        self.moves = moves
        self.compiler = compiler
        self.folder = folder
        self.file = f"check{slot}.tz"

    def verdicts(self, positions: Sequence[Position]) -> list[Verdict]:
        """Writes every program as a function of one file and checks the file."""
        head = self.moves.imports + self.moves.head
        text = [head]
        spans: list[tuple[int, int, int]] = []
        line = head.count("\n")
        for index, position in enumerate(positions):
            body = self.moves.body(position.turns)
            written, before, after = self.moves.written(f"p{index}", body)
            start = line + before
            text.append(written)
            spans.append((start, start + len(body.lines), start + 1 + body.at[-1]))
            line += before + len(body.lines) + after
        text.append("console.log(0);\n")
        path = os.path.join(self.folder, self.file)
        with open(path, "w", encoding="utf-8", newline="") as file:
            file.write("".join(text))
        states, errors = self.answers()
        verdicts: list[Verdict] = []
        for start, end, last in spans:
            found = [
                errors[number] for number in range(start, end + 1) if number in errors
            ]
            if found:
                verdicts.append(Verdict(None, found[0][0], found[0][1]))
            elif last not in states:
                verdicts.append(Verdict(None, "no-state"))
            else:
                verdicts.append(Verdict(parsed_state(states[last])))
        return verdicts

    def answers(self) -> tuple[dict[int, str], dict[int, tuple[str, str]]]:
        """Runs the compiler on the file. Returns the states and the first errors, each by
        the number of its line. When several statements begin on one line (an `if` and
        its first branch), the state of the one that begins first is taken: the outer
        one."""
        command = [self.compiler, "types", self.file, *kFlags]
        done = subprocess.run(command, cwd=self.folder, capture_output=True)
        output = (done.stdout + done.stderr).decode("utf8", "replace")
        states: dict[int, str] = {}
        columns: dict[int, int] = {}
        errors: dict[int, tuple[str, str]] = {}
        for row in output.replace("\r\n", "\n").split("\n"):
            match = kState.match(row)
            if match:
                line = int(match.group(1))
                column = int(match.group(2))
                if line not in columns or column <= columns[line]:
                    columns[line] = column
                    states[line] = match.group(3)
                continue
            match = kError.match(row)
            if match:
                error = (match.group(2) or "error", match.group(3))
                errors.setdefault(int(match.group(1)), error)
        return states, errors
