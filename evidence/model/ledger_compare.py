"""Compares the memory ledger of the compiler with its model on random functions.

python evidence/model/ledger_compare.py <tz.exe> <blind tz.exe> [--count 400] [--seed 1]

<blind tz.exe> is the same compiler with the errors of the ownership check thrown away, so
the ledger is its only guard (tmp/design/ledger/blindoff).

Every function is written twice: as tz and as a line of acts for the model (Tz/Ledger).
Four things are asked of it:
- does the check of the model accept the line, and can the machine of the model break on it;
- does the ledger accept the function (the blind compiler builds it);
- does the function break when it runs on the strict heap;
- does the ownership check accept it (the usual compiler).

The rows of the report:
- model wrong: the model accepts a function that breaks when it runs. The model or the way
  a statement is written as acts is wrong: this must be zero;
- blind: the ledger accepts a function that breaks when it runs;
- unseen: the ledger accepts a function the model refuses, and the run did not break;
- false refusal: the ledger refuses a function the model accepts;
- agreed: both accept, or both refuse.

The code has branches (`if (flag())`) and loops (`while (turn())`); every function is run
with 64 lists of answers to `flag` and `turn`.

How a statement becomes acts (the part done by hand; `model wrong` and `unseen` tell when
it is not what the compiler does):
- a variable that gave its value away or was moved from holds nothing after that;
- a call that is lent a value may touch it: `same(x)` is a read and a copy of the address;
- `size(x)` tests for nothing first, so it is a read only when there is something;
  `if (x == undefined) { } else { x.name }` is the test for nothing of the model;
- `filter` makes a list of looks with one look at an item of the list;
- `list[0]` is a load of a cell that may hold nothing (the act `field`);
- a grid is a list of lists: `grid.push(list)` moves the list in, `grid[0]` is a look at a
  list inside that may be nothing, `grid.pop()` takes the last list out and frees it;
- at the end of a block the compiler frees what the variables of the block still hold,
  the last made first; an assignment frees what the variable still holds.
"""

import argparse
import collections
import os
import random
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path

kHere = Path(__file__).resolve().parent
sys.path.insert(0, str(kHere.parent))

from model.build import environment, kLean, kTools  # noqa: E402

kWork = kTools / "ledger-compare"
kInFile = 60
kWorkers = 4
kTimeout = 20
kSpare = 100  # the registers of values that have no variable
kError = re.compile(r"^(?:.*[\\/])?\w+\.tz:(\d+):\d+: error ?(TZ\d+)?:? ?(.*)$")

kHead = """import { readLine } from "tz:io";

class Doc {
  public readonly name: string;
  public visits: int;

  public constructor(name: string) {
    this.name = name;
    this.visits = 0;
  }
}

function made(): Doc[] {
  const items: Doc[] = [];

  items.push(new Doc("first"));
  items.push(new Doc("second one"));
  items.push(new Doc("3"));

  return items;
}

function same(items: Lent<Doc[]>): Read<Doc[]> {
  return items;
}

function count(items: Read<Doc[]>): int {
  let total = 0;

  for (const item of items) {
    total += item.name.length;
  }

  return total;
}

function consume(items: Own<Doc[]>): int {
  return items.length;
}

function size(item: Read<Doc> | undefined): int {
  if (item == undefined) {
    return 0;
  }

  return item.name.length;
}

function keep(item: Own<Doc>): int {
  return item.name.length;
}

function consumeGrid(items: Own<Doc[][]>): int {
  return items.length;
}

class Ask {
  private static bits: int = 0;

  public static start(bits: int): void {
    Ask.bits = bits;
  }

  public static next(): boolean {
    const isSet = Ask.bits % 2 == 1;

    Ask.bits = Ask.bits >> 1;

    return isSet;
  }
}

function flag(): boolean {
  return Ask.next();
}

function turn(): boolean {
  return Ask.next();
}

"""


kWays = 64


@dataclass
class Variable:
    kind: str  # list, doc, looks, grid (a list of lists), row (a look at a list in a grid)
    is_owner: bool  # declared as an owner: the compiler frees it at the end of its block
    is_plain: bool  # a doc made by `new Doc`: its type has no `undefined`


@dataclass
class Program:
    rows: list[str] = field(default_factory=list)
    acts: list[str] = field(default_factory=list)
    variables: list[Variable] = field(default_factory=list)

    def text(self, name: str) -> str:
        body = "".join(f"  {row}\n" for row in self.rows)
        return f"function {name}(): int {{\n  let total = 0;\n{body}  return total;\n}}\n\n"

    def line(self) -> str:
        return " ".join(self.acts)

    def short(self) -> str:
        return " | ".join(row.strip() for row in self.rows)


class Maker:
    """Makes random functions. Each statement is written as tz and as acts."""

    def __init__(self, seed: int) -> None:
        self.random = random.Random(seed)
        self.indent = ""
        self.visible: list[int] = []

    def program(self) -> Program:
        program = Program()
        self.indent = ""
        self.visible = []
        self.block(program, 0, True)
        return program

    def block(self, program: Program, depth: int, is_first: bool) -> None:
        outer = list(self.visible)
        if is_first:
            self.fresh(program)
        for _ in range(self.random.randint(1, 4 if depth == 0 else 2)):
            self.statement(program, depth)
        for name in reversed(self.visible[len(outer):]):
            one = program.variables[name]
            if one.is_owner:
                word = {"list": "di", "looks": "si", "grid": "gi"}.get(one.kind, "fi")
                program.acts.append(f"{word} {name}")
        self.visible = outer

    def row(self, program: Program, text: str) -> None:
        program.rows.append(self.indent + text)

    def some(self, program: Program, kinds: tuple[str, ...]) -> int | None:
        found = [index for index in self.visible if program.variables[index].kind in kinds]
        return self.random.choice(found) if found else None

    def declare(self, program: Program, kind: str, is_owner: bool, is_plain: bool = False) -> int:
        program.variables.append(Variable(kind, is_owner, is_plain))
        self.visible.append(len(program.variables) - 1)
        return len(program.variables) - 1

    def fresh(self, program: Program) -> None:
        way = self.random.choice(["made", "made", "made", "empty", "doc"])
        if way == "made":
            name = self.declare(program, "list", True)
            self.row(program, f"let v{name} = made();")
            program.acts.append(f"md {name}")
        elif way == "empty":
            name = self.declare(program, "list", True)
            self.row(program, f"let v{name}: Doc[] = [];")
            program.acts.append(f"mk {name} 1")
        else:
            name = self.declare(program, "doc", True, True)
            self.row(program, f'let v{name} = new Doc("d");')
            program.acts.append(f"mk {name} 0")

    def statement(self, program: Program, depth: int) -> None:
        ways = [self.fresh, self.looked, self.moved, self.read, self.given, self.item,
                self.pushed, self.changed, self.filtered, self.remade, self.tested,
                self.grid, self.grid_pushed, self.row_looked, self.row_tested,
                self.grid_given, self.grid_popped]
        weights = [2, 2, 2, 4, 3, 2, 2, 2, 2, 1, 2, 2, 3, 3, 3, 2, 2]
        if depth < 2 and self.random.random() < 0.3:
            if self.random.random() < 0.6:
                self.branch(program, depth)
            else:
                self.loop(program, depth)
            return
        for _ in range(20):
            before = len(program.rows)
            self.random.choices(ways, weights)[0](program)
            if len(program.rows) != before:
                return

    def inner(self, program: Program, depth: int) -> None:
        self.indent += "  "
        self.block(program, depth + 1, False)
        self.indent = self.indent[:-2]

    def branch(self, program: Program, depth: int) -> None:
        self.row(program, "if (flag()) {")
        program.acts.append("if{")
        self.inner(program, depth)
        self.row(program, "} else {")
        program.acts.append("}{")
        self.inner(program, depth)
        self.row(program, "}")
        program.acts.append("}")

    def loop(self, program: Program, depth: int) -> None:
        self.row(program, "while (turn()) {")
        program.acts.append("loop{")
        self.inner(program, depth)
        self.row(program, "}")
        program.acts.append("}")

    def tested(self, program: Program) -> None:
        """A look at an item is tested for nothing, and read where it is something."""
        found = [index for index in self.visible
                 if program.variables[index].kind == "doc" and not program.variables[index].is_plain]
        if not found:
            return
        source = self.random.choice(found)
        self.row(program, f"if (v{source} == undefined) {{")
        self.row(program, "  total += 1;")
        self.row(program, "} else {")
        self.row(program, f"  total += v{source}.name.length;")
        self.row(program, "}")
        program.acts += [f"null{{ {source}", "}{", f"rd {source}", "}"]

    def grid(self, program: Program) -> None:
        name = self.declare(program, "grid", True)
        self.row(program, f"let v{name}: Doc[][] = [];")
        program.acts.append(f"mg {name}")

    def grid_pushed(self, program: Program) -> None:
        target = self.some(program, ("grid",))
        if target is None:
            return
        owned = [index for index in self.visible
                 if program.variables[index].kind == "list" and program.variables[index].is_owner]
        if owned and self.random.random() < 0.5:
            source = self.random.choice(owned)
            self.row(program, f"v{target}.push(v{source});")
            program.acts += [f"pu {target} {source}", f"cl {source}"]
            return
        self.row(program, f"v{target}.push(made());")
        program.acts += [f"md {kSpare}", f"pu {target} {kSpare}"]

    def row_looked(self, program: Program) -> None:
        source = self.some(program, ("grid",))
        if source is None:
            return
        name = self.declare(program, "row", False)
        self.row(program, f"let v{name} = v{source}[0];")
        program.acts.append(f"fd {name} {source}")

    def row_tested(self, program: Program) -> None:
        """A look at a list inside a grid is tested for nothing; where it is something the
        list is read, and so is its first item."""
        source = self.some(program, ("row",))
        if source is None:
            return
        self.row(program, f"if (v{source} == undefined) {{")
        self.row(program, "  total += 1;")
        self.row(program, "} else {")
        self.row(program, f"  total += count(v{source});")
        self.row(program, f"  total += size(v{source}[0]);")
        self.row(program, "}")
        program.acts += [f"null{{ {source}", "}{", f"ra {source}", f"fd {kSpare + 1} {source}",
                         f"pk {kSpare + 1}", "}"]

    def grid_given(self, program: Program) -> None:
        source = self.some(program, ("grid",))
        if source is None or not program.variables[source].is_owner:
            return
        self.row(program, f"total += consumeGrid(v{source});")
        program.acts += [f"dg {source}", f"cl {source}"]

    def grid_popped(self, program: Program) -> None:
        target = self.some(program, ("grid",))
        if target is None:
            return
        self.row(program, f"v{target}.pop();")
        program.acts += [f"fd {kSpare + 2} {target}", f"null{{ {kSpare + 2}", "}{",
                         f"tk {kSpare + 3} {target}", f"dr {kSpare + 3}", "}"]

    def looked(self, program: Program) -> None:
        source = self.some(program, ("list",))
        if source is None:
            return
        name = self.declare(program, "list", False)
        self.row(program, f"let v{name} = same(v{source});")
        program.acts += [f"rd {source}", f"cp {name} {source}"]

    def moved(self, program: Program) -> None:
        source = self.some(program, ("list", "doc", "looks", "grid", "row"))
        if source is None:
            return
        old = program.variables[source]
        name = self.declare(program, old.kind, old.is_owner, old.is_plain)
        self.row(program, f"let v{name} = v{source};")
        program.acts.append(f"cp {name} {source}")
        if old.is_owner:
            program.acts.append(f"cl {source}")

    def read(self, program: Program) -> None:
        source = self.some(program, ("list", "doc", "looks"))
        if source is None:
            return
        if program.variables[source].kind == "doc":
            self.row(program, f"total += size(v{source});")
            program.acts.append(f"pk {source}")
        else:
            self.row(program, f"total += count(v{source});")
            program.acts.append(f"ra {source}")

    def given(self, program: Program) -> None:
        source = self.some(program, ("list", "doc"))
        if source is None:
            return
        old = program.variables[source]
        if old.kind == "doc" and not old.is_plain:
            return
        if old.kind == "doc":
            self.row(program, f"total += keep(v{source});")
            program.acts += [f"fr {source}", f"cl {source}"]
        else:
            self.row(program, f"total += consume(v{source});")
            program.acts += [f"dr {source}", f"cl {source}"]

    def item(self, program: Program) -> None:
        source = self.some(program, ("list",))
        if source is None:
            return
        name = self.declare(program, "doc", False)
        self.row(program, f"let v{name} = v{source}[0];")
        program.acts.append(f"fd {name} {source}")

    def pushed(self, program: Program) -> None:
        target = self.some(program, ("list",))
        if target is None:
            return
        plain = [index for index in self.visible if program.variables[index].is_plain]
        if plain and self.random.random() < 0.5:
            source = self.random.choice(plain)
            self.row(program, f"v{target}.push(v{source});")
            program.acts += [f"pu {target} {source}", f"cl {source}"]
            return
        self.row(program, f'v{target}.push(new Doc("p"));')
        program.acts += [f"mk {kSpare} 0", f"pu {target} {kSpare}"]

    def changed(self, program: Program) -> None:
        target = self.some(program, ("list",))
        if target is None:
            return
        self.row(program, f"v{target}.{self.random.choice(['pop()', 'splice(0)'])};")
        program.acts.append(f"ch {target}")

    def filtered(self, program: Program) -> None:
        source = self.some(program, ("list",))
        if source is None:
            return
        name = self.declare(program, "looks", True)
        self.row(program, f"let v{name} = v{source}.filter((item) => item.name.length > 0);")
        program.acts += [f"lk {name}", f"it {kSpare} {source}", f"pu {name} {kSpare}"]

    def remade(self, program: Program) -> None:
        found = [index for index in self.visible
                 if program.variables[index].kind == "list" and program.variables[index].is_owner]
        if not found:
            return
        target = self.random.choice(found)
        self.row(program, f"v{target} = made();")
        program.acts += [f"di {target}", f"md {target}"]


def model_answers(lines: list[str]) -> list[tuple[bool, bool]]:
    result = subprocess.run(
        [str(kLean), "--run", str(kHere / "Tz" / "Ledger" / "Answers.lean")],
        input="\n".join(lines) + "\n", capture_output=True, text=True, env=environment(),
    )
    found = result.stdout.split("\n")[:-1]
    if len(found) != len(lines) or any(one == "unread" for one in found):
        print(result.stderr[:2000])
        raise SystemExit(f"the model answered {len(found)} of {len(lines)}")
    return [(one.startswith("accepted"), one.endswith("breaks")) for one in found]


class Batch:
    """Some functions in one file, with a main that runs the one whose name it reads."""

    def __init__(self, folder: Path, programs: list[Program], chosen: list[int]) -> None:
        self.folder = folder
        self.programs = programs
        self.chosen = chosen
        self.spans: list[tuple[int, int, int]] = []
        folder.mkdir(parents=True, exist_ok=True)

    def write(self, chosen: list[int]) -> Path:
        text = kHead
        self.spans = []
        for index in chosen:
            part = self.programs[index].text(f"p{index}")
            first = text.count("\n") + 1
            text += part
            self.spans.append((first, text.count("\n"), index))
        text += 'function main(): void {\n  const wanted = readLine() ?? "";\n\n'
        for index in chosen:
            first = text.count("\n") + 1
            text += (f'  if (wanted == "p{index}") {{\n'
                     f"    for (let ways = 0; ways < {kWays}; ways += 1) {{\n"
                     f"      Ask.start(ways);\n      console.log(p{index}());\n    }}\n  }}\n")
            self.spans.append((first, text.count("\n"), index))
        text += "}\n\nmain();\n"
        source = self.folder / "main.tz"
        source.write_text(text, encoding="utf-8", newline="")
        return source

    def blamed(self, said: str) -> dict[int, tuple[str, str]]:
        """The functions the errors point at, each with the code and text of its first one."""
        found: dict[int, tuple[str, str]] = {}
        for row in said.replace("\r\n", "\n").split("\n"):
            error = kError.match(row)
            if error is None:
                continue
            line = int(error.group(1))
            index = next((who for first, last, who in self.spans if first <= line <= last), -1)
            if index >= 0 and index not in found:
                found[index] = (error.group(2) or "", error.group(3))
        return found

    def built(self, compiler: Path, chosen: list[int]) -> tuple[Path, str]:
        source = self.write(chosen)
        target = self.folder / "main.exe"
        if target.exists():
            target.unlink()
        done = subprocess.run([str(compiler), "build", "--check-counts", "-o", str(target),
                               str(source)], cwd=self.folder, capture_output=True)
        return target, (done.stdout + done.stderr).decode("utf8", "replace")

    def ownership(self, compiler: Path) -> dict[int, str]:
        """The code the usual compiler refuses each function with; none when it accepts."""
        _, said = self.built(compiler, self.chosen)
        return {index: code for index, (code, _) in self.blamed(said).items()}

    def ledger(self, blind: Path) -> tuple[dict[int, str], dict[int, str]]:
        """What the ledger refused (with its words), and what broke when run (with how).
        A function that does not build for another reason is in both, marked `notbuilt`."""
        refused: dict[int, str] = {}
        left = list(self.chosen)
        while left:
            target, said = self.built(blind, left)
            if target.exists():
                break
            found = self.blamed(said)
            if not found:
                for index in left:
                    refused[index] = "notbuilt " + said.strip()[:120]
                return refused, {}
            for index, (code, text) in found.items():
                if "memory ledger" in text:
                    refused[index] = text.replace("memory ledger: ", "")[:110]
                else:
                    refused[index] = f"notbuilt {code} {text}"[:110]
            left = [index for index in left if index not in found]
        broken: dict[int, str] = {}
        if left:
            with ThreadPoolExecutor(kWorkers) as pool:
                for index, why in zip(left, pool.map(lambda one: self.ran(target, one), left)):
                    if why is not None:
                        broken[index] = why
        return refused, broken

    def ran(self, target: Path, index: int) -> str | None:
        env = {**os.environ, "TZ_CHECK_LEAKS": "1", "TZ_CHECK_FREED": "1"}
        try:
            one = subprocess.run([str(target)], cwd=self.folder, input=f"p{index}\n".encode(),
                                 capture_output=True, timeout=kTimeout, env=env)
        except subprocess.TimeoutExpired:
            return "timeout"
        err = one.stderr.decode("utf8", "replace").strip()
        if one.returncode != 0:
            first = err.splitlines()[0] if err else ""
            return re.sub(r"\d+", "N", f"exit {one.returncode}: {first}")[:90]
        if "leaked" in err:
            return "leak"
        return None


def judged(program_count: int, model, ownership, refused, broken) -> list[str]:
    rows = []
    for index in range(program_count):
        accepts, breaks = model[index]
        if accepts and breaks:
            raise SystemExit(f"the model accepts a line its own machine breaks on: {index}")
        if index in refused and refused[index].startswith("notbuilt"):
            rows.append("notbuilt")
        elif index in broken:
            rows.append("model wrong" if accepts else "blind")
        elif index in refused:
            if not accepts:
                rows.append("agreed: refused")
            elif index in ownership:
                rows.append("false refusal, ownership refuses too")
            else:
                rows.append("false refusal")
        elif accepts:
            rows.append("agreed: accepted")
        else:
            rows.append("unseen, the model can break it" if breaks else "unseen")
    return rows


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("compiler")
    parser.add_argument("blind")
    parser.add_argument("--count", type=int, default=400)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--shown", type=int, default=6)
    options = parser.parse_args()
    compiler = Path(options.compiler).resolve()
    blind = Path(options.blind).resolve()
    maker = Maker(options.seed)
    programs = [maker.program() for _ in range(options.count)]
    model = model_answers([program.line() for program in programs])
    print(f"the model answered {len(model)} functions", flush=True)
    ownership: dict[int, str] = {}
    refused: dict[int, str] = {}
    broken: dict[int, str] = {}
    parts = [list(range(begin, min(begin + kInFile, options.count)))
             for begin in range(0, options.count, kInFile)]
    for number, part in enumerate(parts):
        batch = Batch(kWork / f"seed{options.seed}" / f"part{number}", programs, part)
        ownership.update(batch.ownership(compiler))
        now_refused, now_broken = batch.ledger(blind)
        refused.update(now_refused)
        broken.update(now_broken)
        print(f"part {number + 1} of {len(parts)}: the ledger refused {len(now_refused)}, "
              f"broke {len(now_broken)}", flush=True)
    rows = judged(options.count, model, ownership, refused, broken)
    counts = collections.Counter(rows)
    print()
    for name, count in counts.most_common():
        print(f"{count:6} {name}")
    report = [f"{count} {name}" for name, count in counts.most_common()]
    for name in sorted(counts):
        if name.startswith("agreed"):
            continue
        report += ["", f"== {name}"]
        groups: dict[str, list[int]] = collections.defaultdict(list)
        for index, row in enumerate(rows):
            if row == name:
                why = broken.get(index) or refused.get(index) or ""
                groups[re.sub(r"'[^']*'", "X", why)].append(index)
        for why, found in sorted(groups.items(), key=lambda pair: -len(pair[1])):
            report.append(f"  {len(found)} {why}")
            for index in sorted(found, key=lambda one: len(programs[one].rows))[:options.shown]:
                code = ownership.get(index, "accepts")
                report.append(f"      p{index} [ownership {code}] {programs[index].short()}")
                report.append(f"          acts: {programs[index].line()}")
    target = kWork / f"seed{options.seed}" / "report.txt"
    target.write_text("\n".join(report) + "\n", encoding="utf-8")
    print(f"\nreport: {target}")
    return 0 if counts["model wrong"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
