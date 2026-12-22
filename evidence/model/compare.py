"""Compares the compiler with the model on random programs.

python evidence/model/compare.py <tz.exe> [--count 2000] [--seed 1] [--answers 6] [--run] [--ways]

Every program is written twice: as a function of tz and as a line for the model. The model
says whether its check accepts the program and whether some run of it makes a memory error.

- a hole: the compiler accepts a program that the model can make fail;
- looser: the compiler accepts a program the check of the model refuses, but no run failed;
- stricter: the compiler refuses a program that the check of the model accepts.

With --run the accepted programs are built and run on the strict heap with every list of
answers, so the code is checked too, not only the refusals.

With --ways the calls are written in many ways: a function, a method, a call through `?.`, a
union, a type parameter (ways.py). The line for the model is the same, so the compiler has to
answer the same. A program that only the compiler refuses is then asked once more with plain
calls: when those are accepted, the refusal comes from the way of the call.
"""

import argparse
import collections
import os
import random
import re
import subprocess
import sys
from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path

kHere = Path(__file__).resolve().parent
sys.path.insert(0, str(kHere.parent))

from model.build import environment, kLean, kTools  # noqa: E402
from model.meter import Meter  # noqa: E402
from model.writer import Writer  # noqa: E402

kWork = kTools / "compare"
kInFile = 100
kForModel = 1000
kDeeper = 5  # so many more answers for a program that only the model refuses
kWorkers = 8
kTimeout = 120
kEarly = "TZ2823"  # a function runs before a constant it uses has a value
kMemoryWord = "memory model"
kRefused = "refused by the memory check"  # the ownership check accepts the program

class Maker:
    """Makes random programs. A statement is a tuple: the kind and its parts."""

    def __init__(self, seed: int) -> None:
        self.random = random.Random(seed)
        self.fresh = 0

    def program(self) -> tuple[int, int, list]:
        base = self.random.choice([1, 2, 2, 3])
        self.fresh = base
        self.room = self.random.randint(2, 8)
        visible = list(range(base))
        body = self.block(visible, 0, False)
        for name in visible:
            if self.random.random() < 0.6:
                body.append(("read", name))
        return base, max(self.fresh, 1), body

    def block(self, visible: list[int], depth: int, in_loop: bool) -> list:
        items = []
        for _ in range(self.random.randint(1, 4)):
            if self.room <= 0:
                break
            self.room -= 1
            items.append(self.statement(visible, depth, in_loop))
            if items[-1][0] in ("stop", "again"):
                break
        return items

    def simple(self, visible: list[int]) -> tuple:
        x = self.random.choice(visible)
        y = self.random.choice(visible)
        kinds = ["make", "look", "look", "read", "give", "assign"]
        kind = self.random.choice(kinds)
        if kind == "assign" and x == y:
            kind = "make"
        if kind in ("assign", "look"):
            return (kind, x, y)
        return (kind, x)

    def condition(self, visible: list[int]) -> tuple | None:
        if self.random.random() < 0.5:
            return None
        act = self.simple(visible)
        return None if act[0] == "assign" else act

    def named(self) -> int:
        self.fresh += 1
        return self.fresh - 1

    def statement(self, visible: list[int], depth: int, in_loop: bool) -> tuple:
        roll = self.random.random()
        if in_loop and roll < 0.12:
            return (self.random.choice(["stop", "again"]),)
        if depth >= 3 or roll < 0.55:
            return self.simple(visible)
        if roll < 0.68:
            return ("ite", self.condition(visible), self.block(visible, depth + 1, in_loop),
                    self.block(visible, depth + 1, in_loop) if self.random.random() < 0.5 else [])
        if roll < 0.78:
            name = self.named()
            return ("scope", name, self.start(visible), self.block(visible + [name], depth + 1, in_loop))
        kind = self.random.choice(["while", "do", "for"])
        cond = self.condition(visible)
        if kind == "for":
            name = self.named() if self.random.random() < 0.4 else None
            start = self.start(visible)
            inner = visible + [name] if name is not None else visible
            step = self.simple(inner) if self.random.random() < 0.6 else None
            return ("for", name, start, self.condition(inner), step, self.body(inner, depth))
        return (kind, cond, self.body(visible, depth))

    def body(self, visible: list[int], depth: int) -> list:
        if self.random.random() < 0.4:
            name = self.named()
            return [("scope", name, self.start(visible), self.block(visible + [name], depth + 1, True))]
        return self.block(visible, depth + 1, True)

    def start(self, visible: list[int]) -> int | None:
        """What a new variable gets: a new value, or a look at a visible one."""
        return self.random.choice(visible) if self.random.random() < 0.35 else None


def for_model(base: int, count: int, items: list) -> str:
    """A program without functions: no variable of it is a constant of the module."""
    words = [str(count), *["-"] * count, "0"]
    start = [("make", name) for name in range(base)]
    words += sequence(start + items)
    return " ".join(words)


def sequence(items: list) -> list[str]:
    if not items:
        return ["skip"]
    words = []
    for item in items[:-1]:
        words += ["seq", *one(item)]
    return words + one(items[-1])


def looked(act: tuple | None) -> list:
    """A condition also reads what it assigned."""
    if act is None:
        return []
    return [act, ("read", act[1])] if act[0] in ("make", "look") else [act]


def begun(name: int, start: int | None) -> tuple:
    return ("make", name) if start is None else ("look", name, start)


def one(item: tuple) -> list[str]:
    match item:
        case ("ite", cond, then, other):
            return ["seq", *sequence(looked(cond)), "ite", *sequence(then), *sequence(other)]
        case ("scope", name, start, body):
            return ["scope", str(name), *sequence([begun(name, start), *body])]
        case ("while", cond, body):
            return ["loop", "seq", *sequence(looked(cond)), "ite", *sequence(body), "stop", "skip"]
        case ("do", cond, body):
            return ["loop", *sequence(body), "seq", *sequence(looked(cond)), "ite", "skip", "stop"]
        case ("for", name, start, cond, step, body):
            loop = ["loop", "seq", *sequence(looked(cond)), "ite", *sequence(body), "stop",
                    *(one(step) if step else ["skip"])]
            if name is None:
                return loop
            return ["scope", str(name), "seq", *one(begun(name, start)), *loop]
        case ("renew", x):
            return sequence([("read", x), ("make", x)])
        case _:
            return [str(part) for part in item]


def model_answers(lines: list[str], answers: int) -> list[str]:
    result = subprocess.run(
        [str(kLean), "--run", str(kHere / "Tz" / "Answers.lean"), str(answers)],
        input="\n".join(lines) + "\n", capture_output=True, text=True, env=environment(),
    )
    found = result.stdout.split("\n")[:-1]
    if len(found) != len(lines) or any(one == "unread" for one in found):
        print(result.stderr[:2000])
        raise SystemExit(f"the model answered {len(found)} of {len(lines)}")
    return found


def compiler_codes(tz: Path, folder: Path, owner: dict[int, int]) -> dict[int, list[str]]:
    result = subprocess.run(
        [str(tz), "types", str(folder / "main.tz"), "--ownership", "--quiet"],
        capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL,
        timeout=kTimeout,
    )
    codes = collections.defaultdict(list)
    for found in re.finditer(r"main\.tz:(\d+):\d+: error (TZ\d+)", result.stdout + result.stderr):
        line = int(found.group(1))
        if line not in owner:
            raise SystemExit(f"an error outside the programs: {found.group(0)}")
        codes[owner[line]].append(found.group(2))
    return codes


def run_accepted(tz: Path, folder: Path, writer: Writer, programs: list, chosen: list[int],
                 answers: int) -> list[str]:
    """Builds the accepted programs of one file and runs them on the strict heap."""
    if not chosen:
        return []
    folder.mkdir(parents=True, exist_ok=True)
    text, _ = writer.file(programs, chosen, answers)
    (folder / "main.tz").write_text(text, encoding="utf-8", newline="\n")
    exe = folder / "main.exe"
    exe.unlink(missing_ok=True)
    built = subprocess.run([str(tz), "build", "main.tz", "-o", "main.exe"], cwd=folder,
                           capture_output=True, text=True, encoding="utf-8",
                           stdin=subprocess.DEVNULL)
    if not exe.exists():
        if len(chosen) > 1:
            return [said for name, part in halves(chosen)
                    for said in run_accepted(tz, folder / name, writer, programs, part, answers)]
        return [not_built(folder, built.stdout + built.stderr)]
    if is_clean(exe, ""):
        return []
    failed = [one for one in chosen if not is_clean(exe, str(one))]
    return [f"fails when it runs:\n{shown_program(writer, programs, one)}" for one in failed]


def halves(chosen: list[int]) -> list[tuple[str, list[int]]]:
    """The programs of a file that is not built, for two files: a program must not answer
    for its neighbours."""
    middle = len(chosen) // 2
    return [("a", chosen[:middle]), ("b", chosen[middle:])]


def not_built(folder: Path, said: str) -> str:
    """What is said about a program that is not built in a file of its own."""
    return f"{kRefused if kMemoryWord in said else 'not built'}: {folder}: {said[:300]}"


def shown_program(writer: Writer, programs: list, index: int) -> str:
    base, _, items = programs[index]
    written = writer.written(index, base, items)
    names = ", ".join(way.name for way in written.ways)
    return "\n".join([f"// program {index}, calls: {names or 'plain'}", *written.lines[:-1]])


def is_clean(exe: Path, which: str) -> bool:
    arguments = [str(exe)] + ([which] if which else [])
    for variable in ("TZ_CHECK_FREED", "TZ_CHECK_LEAKS"):
        result = subprocess.run(arguments, capture_output=True, text=True, timeout=600,
                                stdin=subprocess.DEVNULL, env={**os.environ, variable: "1"})
        text = result.stdout + result.stderr
        if result.returncode != 0 or result.stdout.strip() != "done" or "leak" in text.lower():
            return False
    return True


@dataclass
class Report:
    writer: Writer
    programs: list
    groups: dict[str, list[int]]
    strict_codes: collections.Counter
    troubles: list[str]
    not_run: collections.Counter

    def count(self, name: str) -> int:
        return len(self.groups.get(name, []))

    def shown(self, name: str, most: int) -> list[str]:
        """The shortest programs of a group, as tz."""
        chosen = sorted(self.groups.get(name, []), key=lambda one: len(str(self.programs[one])))
        return [shown_program(self.writer, self.programs, one) for one in chosen[:most]]

    def ways(self, name: str) -> collections.Counter:
        """Which way the programs of a group have in common: only those with one way count."""
        found = collections.Counter()
        for index in self.groups.get(name, []):
            base, _, items = self.programs[index]
            ways = self.writer.written(index, base, items).ways
            if len(ways) == 1:
                found[ways[0].name] += 1
        return found

    def is_fine(self) -> bool:
        return not (self.count("HOLE") or self.troubles or self.others())

    def summary(self, most: int) -> list[str]:
        """The numbers, then the shortest programs of the groups worth a look."""
        lines = [f"{name}: {self.count(name)}" for name in sorted(self.groups)]
        lines.append(f"stricter by code: {dict(self.strict_codes.most_common(8))}")
        lines.append(f"trouble when run: {len(self.troubles)}")
        lines += [f"not run, {reason}: {count}" for reason, count in self.not_run.most_common()]
        if self.writer.has_ways:
            for name in ("HOLE", "looser", "stricter because of the way"):
                lines.append(f"{name}, only this way: {dict(self.ways(name).most_common())}")
        lines += [f"\n--- trouble when run\n{one}" for one in self.troubles[:10]]
        for name in ("HOLE", "looser", "stricter because of the way", "stricter",
                     "both refuse, no run fails"):
            lines += [f"\n--- {name}\n{text}" for text in self.shown(name, most)]
        return lines

    def others(self) -> int:
        """Programs with an error that is not about ownership: none should have one."""
        return sum(len(found) for name, found in self.groups.items() if name.startswith("other"))


class Comparison:
    """The stages of one comparison, in the order of their names here."""

    def __init__(self, tz: Path, seed: int, count: int, answers: int, has_ways: bool = False,
                 meter: Meter | None = None) -> None:
        self.tz = tz
        self.count = count
        self.answers = answers
        self.meter = meter or Meter()
        self.writer = self.new_writer(seed, has_ways)
        maker = self.new_maker(seed)
        self.programs = [maker.program() for _ in range(count)]
        self.told: list[str] = []
        self.accepted: list[int] = []
        self.report = Report(self.writer, self.programs, collections.defaultdict(list),
                             collections.Counter(), [], collections.Counter())

    def new_writer(self, seed: int, has_ways: bool) -> Writer:
        return Writer(seed, has_ways)

    def new_maker(self, seed: int) -> Maker:
        return Maker(seed)

    def line(self, program: tuple) -> str:
        return for_model(*program)

    def ask_model(self) -> None:
        lines = [self.line(one) for one in self.programs]
        parts = [lines[at:at + kForModel] for at in range(0, self.count, kForModel)]
        for found in self.each(lambda part: model_answers(part, self.answers), parts, self.count):
            self.told += found

    def ask_compiler(self) -> None:
        chosen = cut(list(range(self.count)))
        files = self.each(lambda part: self.codes(self.writer, "part", part), chosen, self.count)
        for part, codes in zip(chosen, files):
            self.accepted += [one for one in part
                              if sorted_out(self.report, one, codes[one], self.told[one])]

    def ask_deeper(self) -> None:
        """The check of the model refuses some programs that the compiler accepts, and no run
        failed. With longer lists of answers the bad ones among them fail."""
        found = self.report.groups.pop("looser", [])
        if not found:
            return
        lines = [self.line(self.programs[index]) for index in found]
        for index, told in zip(found, model_answers(lines, self.answers + kDeeper)):
            group = "HOLE" if told.endswith("fails") else "looser"
            self.report.groups[group].append(index)

    def ask_plainly(self) -> None:
        """Takes out of the stricter programs those that are accepted when the calls are plain."""
        plain = Writer(self.writer.seed, False)
        found = self.report.groups.pop("stricter", [])
        parts = cut(found)
        files = self.each(lambda part: self.codes(plain, "plain", part), parts, len(found))
        for part, codes in zip(parts, files):
            for index in part:
                group = "stricter" if codes[index] else "stricter because of the way"
                self.report.groups[group].append(index)

    def run_accepted(self) -> None:
        """Builds and runs the accepted programs on the strict heap."""
        parts = cut([one for one in self.accepted if can_run(self.report, one)])
        for found in self.each(
            lambda part: self.run_part(folder_of(self.writer, "run", part), part), parts,
            sum(len(part) for part in parts)):
            self.report.troubles += found

    def run_part(self, folder: Path, part: list[int]) -> list[str]:
        return run_accepted(self.tz, folder, self.writer, self.programs, part, self.answers)

    def codes(self, writer: Writer, kind: str, part: list[int]) -> dict[int, list[str]]:
        folder = folder_of(self.writer, kind, part)
        return file_codes(self.tz, folder, writer, self.programs, part, self.answers)

    def each(self, work: Callable, parts: list[list], total: int) -> list:
        """The work on every part, several at once; the answers keep the order of the parts."""
        self.meter.begin(total)

        def done(part: list):
            found = work(part)
            self.meter.add(len(part))
            return found

        with ThreadPoolExecutor(max_workers=kWorkers) as workers:
            return list(workers.map(done, parts))


def compared(tz: Path, seed: int, count: int, answers: int, is_run: bool, has_ways: bool = False,
             meter: Meter | None = None) -> Report:
    return played(Comparison(tz, seed, count, answers, has_ways, meter), is_run)


def played(comparison: Comparison, is_run: bool) -> Report:
    """All the stages of a comparison, one after another."""
    comparison.ask_model()
    comparison.ask_compiler()
    comparison.ask_deeper()
    if comparison.writer.has_ways:
        comparison.ask_plainly()
    if is_run:
        comparison.run_accepted()
    return comparison.report


def cut(chosen: list[int]) -> list[list[int]]:
    """The programs of each file."""
    return [chosen[at:at + kInFile] for at in range(0, len(chosen), kInFile)]


def can_run(report: Report, index: int) -> bool:
    """Some ways are only checked; the report says why."""
    base, _, items = report.programs[index]
    reason = report.writer.written(index, base, items).reason_not_to_run()
    if reason:
        report.not_run[reason] += 1
    return not reason


def folder_of(writer: Writer, kind: str, part: list[int]) -> Path:
    name = f"seed{writer.seed}{writer.ending}"
    return kWork / name / f"{kind}{part[0] if part else 0}"


def file_codes(tz: Path, folder: Path, writer: Writer, programs: list, chosen: list[int],
               answers: int) -> dict[int, list[str]]:
    """What the compiler says about one file of programs."""
    folder.mkdir(parents=True, exist_ok=True)
    text, owner = writer.file(programs, chosen, answers)
    (folder / "main.tz").write_text(text, encoding="utf-8", newline="\n")
    return compiler_codes(tz, folder, owner)


def sorted_out(report: Report, index: int, codes: list[str], told: str) -> bool:
    """Puts a program into its group. Returns whether the compiler accepts it."""
    verdict, fate = told.split()
    strange = sorted({code for code in codes if not code.startswith("TZ40") and code != kEarly})
    if strange:
        report.groups["other errors " + " ".join(strange)].append(index)
        return False
    if codes:
        if verdict == "accepted":
            report.groups["stricter"].append(index)
            report.strict_codes[" ".join(sorted(set(codes)))] += 1
        else:
            group = "both refuse" if fate == "fails" else "both refuse, no run fails"
            report.groups[group].append(index)
        return False
    if fate == "fails":
        report.groups["HOLE"].append(index)
    elif verdict == "refused":
        report.groups["looser"].append(index)
    else:
        report.groups["both accept"].append(index)
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("tz", type=Path)
    parser.add_argument("--count", type=int, default=2000)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--answers", type=int, default=6)
    parser.add_argument("--run", action="store_true")
    parser.add_argument("--ways", action="store_true")
    parser.add_argument("--show", type=int, default=3)
    options = parser.parse_args()

    report = compared(options.tz.resolve(), options.seed, options.count, options.answers,
                      options.run, options.ways)
    print("\n".join(report.summary(options.show)))
    return 0 if report.is_fine() else 1


if __name__ == "__main__":
    sys.exit(main())
