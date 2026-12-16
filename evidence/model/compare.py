"""Compares the compiler with the model on random programs.

python evidence/model/compare.py <tz.exe> [--count 2000] [--seed 1] [--answers 6] [--run]

Every program is written twice: as a function of tz and as a line for the model. The model
says whether its check accepts the program and whether some run of it makes a memory error.

- a hole: the compiler accepts a program that the model can make fail;
- looser: the compiler accepts a program the check of the model refuses, but no run failed;
- stricter: the compiler refuses a program that the check of the model accepts.

With --run the accepted programs are built and run on the strict heap with every list of
answers, so the code is checked too, not only the refusals.
"""

import argparse
import collections
import os
import random
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path

kHere = Path(__file__).resolve().parent
sys.path.insert(0, str(kHere.parent))

from model.build import environment, kLean, kTools  # noqa: E402

kWork = kTools / "compare"
kInFile = 100
kForModel = 1000
kWorkers = 8
kTimeout = 120

kHead = """class Doc {
  public title: string;

  public constructor(title: string) {
    this.title = title;
  }
}

class Ask {
  public static bits: int = 0;
  public static left: int = 0;
}

function made(title: string): Doc[] {
  return [new Doc(title)];
}

function same(items: Lent<Doc[]>): Read<Doc[]> {
  return items;
}

function count(items: Read<Doc[]>): int {
  let total = 0;

  for (const item of items) {
    total += item.title.length;
  }

  return total;
}

function consume(items: Own<Doc[]>): int {
  return items.length;
}

function flag(size: int): boolean {
  if (Ask.left == 0 || size < 0) {
    return false;
  }

  const answer = (Ask.bits & 1) == 1;

  Ask.bits = Ask.bits >> 1;
  Ask.left -= 1;

  return answer;
}

"""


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
    words = [str(count)]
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
        case _:
            return [str(part) for part in item]


def act_text(act: tuple) -> str:
    match act:
        case ("make", x):
            return f'v{x} = made("new v{x}")'
        case ("assign", x, y):
            return f"v{x} = v{y}"
        case ("look", x, y):
            return f"v{x} = same(v{y})"
        case ("read", x):
            return f"count(v{x})"
        case ("give", x):
            return f"consume(v{x})"
    raise ValueError(act)


def condition_text(act: tuple | None) -> str:
    if act is None:
        return "flag(0)"
    text = act_text(act)
    return f"flag({text})" if act[0] in ("read", "give") else f"flag(count(({text})))"


def begun_text(name: int, start: int | None) -> str:
    return f'let v{name} = ' + (f'made("v{name}")' if start is None else f"same(v{start})")


def body_lines(items: list, indent: str) -> list[str]:
    """The body of a loop: a block that is all of it stays without braces of its own."""
    if len(items) == 1 and items[0][0] == "scope":
        _, name, start, inner = items[0]
        return [f"{indent}{begun_text(name, start)};", *lines_of(inner, indent)]
    return lines_of(items, indent)


def lines_of(items: list, indent: str) -> list[str]:
    lines = []
    deeper = indent + "  "
    for item in items:
        match item:
            case ("stop",):
                lines.append(f"{indent}break;")
            case ("again",):
                lines.append(f"{indent}continue;")
            case ("ite", cond, then, other):
                lines.append(f"{indent}if ({condition_text(cond)}) {{")
                lines += lines_of(then, deeper)
                if other:
                    lines.append(f"{indent}}} else {{")
                    lines += lines_of(other, deeper)
                lines.append(f"{indent}}}")
            case ("scope", name, start, body):
                lines.append(f"{indent}{{")
                lines.append(f"{deeper}{begun_text(name, start)};")
                lines += lines_of(body, deeper)
                lines.append(f"{indent}}}")
            case ("while", cond, body):
                lines.append(f"{indent}while ({condition_text(cond)}) {{")
                lines += body_lines(body, deeper)
                lines.append(f"{indent}}}")
            case ("do", cond, body):
                lines.append(f"{indent}do {{")
                lines += body_lines(body, deeper)
                lines.append(f"{indent}}} while ({condition_text(cond)});")
            case ("for", name, start, cond, step, body):
                head = begun_text(name, start) if name is not None else ""
                tail = f" {act_text(step)}" if step else ""
                lines.append(f"{indent}for ({head}; {condition_text(cond)};{tail}) {{")
                lines += body_lines(body, deeper)
                lines.append(f"{indent}}}")
            case _:
                lines.append(f"{indent}{act_text(item)};")
    return lines


def function_text(index: int, base: int, items: list) -> list[str]:
    lines = [f"function run{index}(): void {{"]
    lines += [f'  let v{name} = made("v{name}");' for name in range(base)]
    lines += lines_of(items, "  ")
    return [*lines, "}", ""]


def file_text(programs: list, chosen: list[int], answers: int) -> tuple[str, dict[int, int]]:
    lines = kHead.split("\n")[:-1]
    owner = {}
    for index in chosen:
        base, _, items = programs[index]
        text = function_text(index, base, items)
        for line in range(len(lines) + 1, len(lines) + len(text) + 1):
            owner[line] = index
        lines += text
    lines += ["const which = process.argv[2] ?? \"\";", ""]
    lines += [f"for (let bits = 0; bits < {2 ** answers}; bits += 1) {{"]
    for index in chosen:
        lines += [f'  if (which == "" || which == "{index}") {{', "    Ask.bits = bits;",
                  f"    Ask.left = {answers};", f"    run{index}();", "  }"]
    lines += ["}", "", 'console.log("done");', ""]
    return "\n".join(lines), owner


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


def run_accepted(tz: Path, folder: Path, programs: list, chosen: list[int], answers: int) -> list[str]:
    """Builds the accepted programs of one file and runs them on the strict heap."""
    if not chosen:
        return []
    folder.mkdir(parents=True, exist_ok=True)
    text, _ = file_text(programs, chosen, answers)
    (folder / "main.tz").write_text(text, encoding="utf-8", newline="\n")
    exe = folder / "main.exe"
    exe.unlink(missing_ok=True)
    built = subprocess.run([str(tz), "build", "main.tz", "-o", "main.exe"], cwd=folder,
                           capture_output=True, text=True, stdin=subprocess.DEVNULL)
    if not exe.exists():
        return [f"not built: {folder}: {(built.stdout + built.stderr)[:300]}"]
    if is_clean(exe, ""):
        return []
    return [f"program {one} fails when it runs" for one in chosen if not is_clean(exe, str(one))]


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
    programs: list
    groups: dict[str, list[int]]
    strict_codes: collections.Counter
    troubles: list[str]

    def count(self, name: str) -> int:
        return len(self.groups.get(name, []))

    def shown(self, name: str, most: int) -> list[str]:
        """The shortest programs of a group, as tz."""
        chosen = sorted(self.groups.get(name, []), key=lambda one: len(str(self.programs[one])))
        texts = []
        for index in chosen[:most]:
            base, _, items = self.programs[index]
            texts.append("\n".join(function_text(index, base, items)[:-1]))
        return texts


def compared(tz: Path, seed: int, count: int, answers: int, is_run: bool) -> Report:
    maker = Maker(seed)
    programs = [maker.program() for _ in range(count)]
    lines = [for_model(*one) for one in programs]
    parts = [lines[at:at + kForModel] for at in range(0, count, kForModel)]
    with ThreadPoolExecutor(max_workers=kWorkers) as workers:
        told = [one for part in workers.map(lambda part: model_answers(part, answers), parts)
                for one in part]
        report = Report(programs, collections.defaultdict(list), collections.Counter(), [])
        starts = range(0, count, kInFile)
        files = workers.map(lambda at: file_codes(tz, seed, programs, at, answers), starts)
        accepted = []
        for at, codes in zip(starts, files):
            chosen = range(at, min(at + kInFile, count))
            accepted.append([one for one in chosen if sorted_out(report, one, codes[one], told[one])])
        if is_run:
            ran = workers.map(
                lambda pair: run_accepted(tz, folder_of(seed, pair[0]) / "run", programs, pair[1], answers),
                zip(starts, accepted))
            for found in ran:
                report.troubles += found
    return report


def folder_of(seed: int, at: int) -> Path:
    return kWork / f"seed{seed}" / f"part{at // kInFile}"


def file_codes(tz: Path, seed: int, programs: list, at: int, answers: int) -> dict[int, list[str]]:
    """What the compiler says about one file of programs."""
    folder = folder_of(seed, at)
    folder.mkdir(parents=True, exist_ok=True)
    chosen = list(range(at, min(at + kInFile, len(programs))))
    text, owner = file_text(programs, chosen, answers)
    (folder / "main.tz").write_text(text, encoding="utf-8", newline="\n")
    return compiler_codes(tz, folder, owner)


def sorted_out(report: Report, index: int, codes: list[str], told: str) -> bool:
    """Puts a program into its group. Returns whether the compiler accepts it."""
    verdict, fate = told.split()
    strange = sorted({code for code in codes if not code.startswith("TZ40")})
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
    parser.add_argument("--show", type=int, default=3)
    options = parser.parse_args()

    report = compared(options.tz.resolve(), options.seed, options.count, options.answers, options.run)
    for name in sorted(report.groups):
        print(f"{name}: {report.count(name)}")
    print("stricter by code:", dict(report.strict_codes.most_common(8)))
    if options.run:
        print(f"trouble when run: {len(report.troubles)}")
        print("\n".join(report.troubles[:10]))
    for name in ("HOLE", "looser", "stricter", "both refuse, no run fails"):
        for text in report.shown(name, options.show):
            print(f"\n--- {name}\n{text}")
    return 1 if report.count("HOLE") or report.troubles else 0


if __name__ == "__main__":
    sys.exit(main())
