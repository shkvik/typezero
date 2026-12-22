"""Compares the compiler with the model on programs with functions and constants of a module.

python evidence/model/shared.py <tz.exe> [--count 2000] [--seed 1] [--answers 3] [--run]

Each program is a piece of the top level of a module: one or two constants that own a box,
constants that look into them, a few functions without parameters that read, change and call
each other, and statements between the declarations. The groups are those of compare.py.

The top level of a module runs once, so every list of answers is a run of its own.
"""

import argparse
import os
import random
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

kHere = Path(__file__).resolve().parent
sys.path.insert(0, str(kHere.parent))

from model.compare import (  # noqa: E402
    Comparison, halves, Maker, not_built, played, sequence,
)
from model.writer import kHead, kPlain, Text, Writer, Written  # noqa: E402

kBoxes = """class Box {
  public docs: Doc[];

  public constructor(docs: Own<Doc[]>) {
    this.docs = docs;
  }
}

function renew(box: Box): void {
  box.docs = made("renewed");
}

function swallow(box: Own<Box>): int {
  return box.docs.length;
}

const which = process.argv[2] ?? "";

Ask.bits = process.argv.length - 4;
Ask.left = kAnswers;

"""


@dataclass(frozen=True)
class Parts:
    """A program: the constants have the first numbers. `starts` says what each one holds:
    nothing for an owner, or the constant it looks into and whether through a call."""

    owners: int
    starts: tuple[tuple[int, bool] | None, ...]
    functions: tuple[tuple[int, int, list], ...]
    before: list
    after: list

    def targets(self, name: int) -> list[int]:
        """The owners that a constant looks into."""
        start = self.starts[name]
        return [name] if start is None else self.targets(start[0])


class SharedMaker(Maker):
    def program(self) -> tuple[int, int, Parts]:
        owners = self.random.choice([1, 1, 2])
        lookers = self.random.choice([0, 1, 1, 2])
        self.owners = owners
        self.constants = owners + lookers
        self.fresh = self.constants
        self.count = self.random.choice([1, 2, 2, 3])
        starts = [None] * owners
        for name in range(owners):
            self.owner(name)
        for name in range(owners, self.constants):
            source = self.random.randrange(name)
            starts.append((source, self.random.random() < 0.5))
            self.looker(name, source)
        functions = []
        for number in range(self.count):
            self.number = number
            functions.append(self.function())
        self.number = self.count
        self.room = self.random.randint(0, 2)
        before = self.block(list(range(owners)), 1, False)
        self.room = self.random.randint(1, 6)
        after = self.block(list(range(self.constants)), 0, False)
        parts = Parts(owners, tuple(starts), tuple(functions), before, after)
        return 0, self.fresh, self.whole(parts)

    def owner(self, name: int) -> None:
        """A new constant that owns its value."""

    def looker(self, name: int, source: int) -> None:
        """A new constant that looks at another one."""

    def local(self, name: int) -> None:
        """A new variable."""

    def whole(self, parts: Parts) -> object:
        return parts

    def function(self) -> tuple[int, int, list]:
        first = self.fresh
        base = self.random.choice([0, 1, 1, 2])
        self.fresh += base
        for name in range(first, first + base):
            self.local(name)
        self.room = self.random.randint(1, 5)
        visible = list(range(self.constants)) + list(range(first, first + base))
        return first, base, self.block(visible, 1, False)

    def is_top(self) -> bool:
        return self.number == self.count

    def simple(self, visible: list[int]) -> tuple:
        x = self.random.choice(visible)
        y = self.random.choice(visible)
        kind = self.random.choice(["make", "look", "look", "read", "read", "give", "assign", "call"])
        if kind == "call":
            return ("call", self.random.randrange(self.number)) if self.number else ("read", x)
        if kind == "make" and x < self.constants:
            return ("renew", self.random.randrange(self.owners))
        if kind == "give" and x < self.constants and (x >= self.owners or not self.is_top()):
            kind = "read"
        if kind in ("assign", "look") and x < self.constants:
            return ("read", y)
        if kind == "assign" and (x == y or (self.is_top() and y < self.owners)):
            kind = "look" if x != y else "make"
        return (kind, x, y) if kind in ("assign", "look") else (kind, x)

    def condition(self, visible: list[int]) -> tuple | None:
        act = super().condition(visible)
        return None if act and act[0] in ("call", "renew") else act

    def statement(self, visible: list[int], depth: int, in_loop: bool) -> tuple:
        if self.random.random() < 0.06:
            number = self.random.randrange(self.count)
            return ("ite", None, [("call", number)], [])
        return super().statement(visible, depth, in_loop)


def line(base: int, count: int, parts: Parts) -> str:
    """The program for the model."""
    words = [str(count)]
    for name in range(count):
        if name >= len(parts.starts):
            words.append("-")
        elif parts.starts[name] is None:
            words.append("own")
        else:
            words.append("looks:" + ",".join(str(one) for one in parts.targets(name)))
    words.append(str(len(parts.functions)))
    for first, size, body in parts.functions:
        words += sequence([("make", first + at) for at in range(size)] + body)
    owners = [("make", name) for name in range(parts.owners)]
    lookers = [("look", name, parts.starts[name][0])
               for name in range(parts.owners, len(parts.starts))]
    return " ".join(words + sequence(owners + parts.before + lookers + parts.after))


class SharedText(Text):
    def __init__(self, index: int, parts: Parts) -> None:
        super().__init__(random.Random(index), [kPlain])
        self.index = index
        self.parts = parts

    def constant(self, name: int) -> str:
        return f"g{self.index}_{name}"

    def value(self, name: int) -> str:
        if name < self.parts.owners:
            return f"{self.constant(name)}.docs"
        if name < len(self.parts.starts):
            return self.constant(name)
        return super().value(name)

    def act_text(self, act: tuple) -> str:
        match act:
            case ("call", number):
                return f"f{self.index}_{number}()"
            case ("renew", x):
                return f"renew({self.constant(x)})"
            case ("give", x) if x < self.parts.owners:
                return f"swallow({self.constant(x)})"
        return super().act_text(act)

    def condition_text(self, act: tuple | None) -> str:
        if act and act[0] == "give" and act[1] < self.parts.owners:
            return f"flag({self.act_text(act)})"
        return super().condition_text(act)

    def function_lines(self, number: int) -> list[str]:
        first, size, body = self.parts.functions[number]
        starts = [f'  let v{first + at} = made("v{first + at}");' for at in range(size)]
        return [f"function f{self.index}_{number}(): void {{", *starts,
                *self.lines_of(body, "  "), "}", ""]

    def declared(self, name: int) -> str:
        start = self.parts.starts[name]
        if start is None:
            return f'const {self.constant(name)} = new Box(made("g{name}"));'
        source, is_call = start
        value = self.value(source)
        return f"const {self.constant(name)} = {f'same({value})' if is_call else value};"

    def guarded(self, items: list) -> list[str]:
        if not items:
            return []
        return [f'if (which == "{self.index}") {{', *self.lines_of(items, "  "), "}"]

    def lines(self) -> list[str]:
        found = []
        for number in range(len(self.parts.functions)):
            found += self.function_lines(number)
        found += [self.declared(name) for name in range(self.parts.owners)]
        found += self.guarded(self.parts.before)
        found += [self.declared(name)
                  for name in range(self.parts.owners, len(self.parts.starts))]
        return [*found, *self.guarded(self.parts.after), ""]


class SharedWriter(Writer):
    def __init__(self, seed: int) -> None:
        super().__init__(seed, False)
        self.ending = "-shared"

    def written(self, index: int, base: int, items: Parts) -> Written:
        return Written(SharedText(index, items).lines(), ())

    def file(self, programs: list, chosen: list[int], answers: int) -> tuple[str, dict[int, int]]:
        lines = (kHead + kBoxes.replace("kAnswers", str(answers))).split("\n")[:-1]
        owner = {}
        for index in chosen:
            written = self.written(index, *programs[index][::2])
            for at in range(len(lines) + 1, len(lines) + len(written.lines) + 1):
                owner[at] = index
            lines += written.lines
        return "\n".join([*lines, 'console.log("done");', ""]), owner


class SharedComparison(Comparison):
    def new_writer(self, seed: int, has_ways: bool) -> Writer:
        return SharedWriter(seed)

    def new_maker(self, seed: int) -> Maker:
        return SharedMaker(seed)

    def line(self, program: tuple) -> str:
        return line(*program)

    def built(self, folder: Path, part: list[int]) -> Path | str:
        """The program of one file, or what the compiler said instead."""
        folder.mkdir(parents=True, exist_ok=True)
        text, _ = self.writer.file(self.programs, part, self.answers)
        (folder / "main.tz").write_text(text, encoding="utf-8", newline="\n")
        exe = folder / "main.exe"
        exe.unlink(missing_ok=True)
        result = subprocess.run([str(self.tz), "build", "main.tz", "-o", "main.exe"], cwd=folder,
                                capture_output=True, text=True, encoding="utf-8",
                                stdin=subprocess.DEVNULL)
        return exe if exe.exists() else (result.stdout + result.stderr)[:300]

    def run_part(self, folder: Path, part: list[int]) -> list[str]:
        if not part:
            return []
        exe = self.built(folder, part)
        if isinstance(exe, str):
            if len(part) > 1:
                return [said for name, half in halves(part)
                        for said in self.run_part(folder / name, half)]
            return [not_built(folder, exe)]
        failed = [one for one in part if self.failure(exe, one)]
        return [found for one in failed if (found := self.alone(folder, one))]

    def alone(self, folder: Path, index: int) -> str:
        """The same program in a file of its own: it must not answer for its neighbours."""
        exe = self.built(folder / str(index), [index])
        if isinstance(exe, str):
            return f"not built alone: {folder / str(index)}: {exe}"
        said = self.failure(exe, index)
        if not said:
            return ""
        text = "\n".join(self.writer.written(index, *self.programs[index][::2]).lines)
        return f"fails when it runs, {said}:\n// program {index}\n{text}"

    def modes(self, index: int) -> tuple[str, ...]:
        return ("TZ_CHECK_FREED", "TZ_CHECK_LEAKS")

    def failure(self, exe: Path, index: int) -> str:
        for bits in range(2 ** self.answers):
            arguments = [str(exe), str(index), *["x"] * (bits + 1)]
            for variable in self.modes(index):
                result = subprocess.run(arguments, capture_output=True, text=True, timeout=60,
                                        stdin=subprocess.DEVNULL,
                                        env={**os.environ, variable: "1"})
                text = result.stdout + result.stderr
                if result.returncode != 0 or result.stdout.strip() != "done" or "leak" in text.lower():
                    return f"answers {bits}, {variable}: {text.strip()[:120]}"
        return ""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("tz", type=Path)
    parser.add_argument("--count", type=int, default=2000)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--answers", type=int, default=3)
    parser.add_argument("--run", action="store_true")
    parser.add_argument("--show", type=int, default=3)
    options = parser.parse_args()

    comparison = SharedComparison(options.tz.resolve(), options.seed, options.count,
                                  options.answers)
    report = played(comparison, options.run)
    print("\n".join(report.summary(options.show)))
    return 0 if report.is_fine() else 1


if __name__ == "__main__":
    sys.exit(main())
