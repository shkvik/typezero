"""Compares the compiler with the model on programs with arrays of looks.

python evidence/model/lists.py <tz.exe> [--count 2000] [--seed 1] [--answers 6] [--run]

A variable of these programs is an owner of a Doc, an array of looks, or a look:

  let d0 = made("d0");
  let l1: (Read<Doc> | undefined)[] = [];
  let r2: Read<Doc> | undefined = undefined;

The arrays get looks (`push`, a literal, `...`, `slice`, a function that gives an array), move
to another name, are given away and shown; looks are taken out of them. The groups are those of
compare.py.
"""

import argparse
import random
import sys
from pathlib import Path

kHere = Path(__file__).resolve().parent
sys.path.insert(0, str(kHere.parent))

from model.compare import Comparison, Maker, played  # noqa: E402
from model.writer import Writer, Written  # noqa: E402

kHead = """class Doc {
  public title: string;

  public constructor(title: string) {
    this.title = `${title}${title}`;
  }
}

class Ask {
  public static bits: int = 0;
  public static left: int = 0;
}

function made(title: string): Doc {
  return new Doc(title);
}

function same(one: Lent<Doc>): Read<Doc> {
  return one;
}

function count(one: Read<Doc> | undefined): int {
  return one?.title.length ?? 1;
}

function consume(one: Own<Doc>): int {
  return one.title.length;
}

function pair(one: Lent<Doc>, two: Lent<Doc>): (Read<Doc> | undefined)[] {
  return [one, two];
}

function show(views: Read<(Read<Doc> | undefined)[]>): int {
  let total = 1;

  for (const one of views) {
    total += one?.title.length ?? 1;
  }

  return total;
}

function eat(views: Own<(Read<Doc> | undefined)[]>): int {
  return views.length + 1;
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

kTypes = {"d": "Doc", "l": "(Read<Doc> | undefined)[]", "r": "Read<Doc> | undefined"}


class ListMaker(Maker):
    """A name is the kind of the variable and its number. A statement is a tuple that starts
    with its kind; a new variable gets its first value from such a statement."""

    def program(self) -> tuple[list, int, list]:
        self.fresh = 0
        self.room = self.random.randint(3, 10)
        visible = [self.name_of("d"), self.name_of("l")]
        starts = [("make", visible[0]), ("empty", visible[1])]
        for _ in range(self.random.randint(0, 2)):
            name = self.name_of(self.random.choice("dlr"))
            starts.append(self.first(name, visible))
            visible.append(name)
        body = self.block(visible, 0, False)
        for name in visible:
            if self.random.random() < 0.6:
                body.append(("read", name))
        return starts, self.fresh, body

    def name_of(self, kind: str) -> str:
        self.fresh += 1
        return f"{kind}{self.fresh - 1}"

    def named(self) -> str:
        return self.name_of(self.random.choice("ddlrr"))

    def one_of(self, visible: list[str], kinds: str) -> str | None:
        found = [name for name in visible if name[0] in kinds]
        return self.random.choice(found) if found else None

    def first(self, name: str, visible: list[str]) -> tuple:
        """What a new variable gets."""
        if name[0] == "d":
            return ("make", name)
        return self.value(name, visible)

    def value(self, x: str, visible: list[str]) -> tuple:
        """A new value for the variable `x`."""
        if x[0] == "d":
            y = self.one_of(visible, "d")
            return self.random.choice([("make", x), ("make", x), ("move", x, y) if y and y != x else ("make", x)])
        one, two = self.one_of(visible, "d"), self.one_of(visible, "d")
        other, look = self.one_of(visible, "l"), self.one_of(visible, "r")
        if x[0] == "l":
            ways = [("empty", x)]
            ways += [("literal", x, one, self.one_of(visible, "dr") or two), ("pair", x, one, two)] if one else []
            ways += [("move", x, other), ("slice", x, other), ("copied", x, other)] if other and other != x else []
            return self.random.choice(ways)
        ways = [("clear", x)]
        ways += [("look", x, one)] if one else []
        ways += [("pick", x, other, self.random.randint(0, 1))] * 3 if other else []
        ways += [("again", x, look)] if look and look != x else []
        return self.random.choice(ways)

    def start(self, visible: list[str]) -> None:
        return None

    def simple(self, visible: list[str]) -> tuple:
        roll = self.random.random()
        x = self.random.choice(visible)
        views = self.one_of(visible, "l")
        if roll < 0.3 and views:
            other = self.one_of(visible, "l")
            if self.random.random() < 0.25 and other != views:
                return ("spread", views, other)
            return ("gather", views, self.one_of(visible, "ddr"))
        if roll < 0.5:
            return ("read", x)
        if roll < 0.62 and x[0] in "dl":
            return ("give", x)
        return self.value(x, visible)

    def condition(self, visible: list[str]) -> tuple | None:
        if self.random.random() < 0.6:
            return None
        return ("read", self.random.choice(visible))

    def statement(self, visible: list[str], depth: int, in_loop: bool) -> tuple:
        made = super().statement(visible, depth, in_loop)
        return self.begun(made, visible)

    def body(self, visible: list[str], depth: int) -> list:
        return [self.begun(one, visible) for one in super().body(visible, depth)]

    def begun(self, item: tuple, visible: list[str]) -> tuple:
        """The new variable of a block or of a `for` gets its first value."""
        if item[0] == "scope" and item[2] is None:
            return ("scope", item[1], self.first(item[1], visible), item[3])
        if item[0] == "for" and item[1] is not None and item[2] is None:
            return ("for", item[1], self.first(item[1], visible), *item[3:])
        return item


def for_model(starts: list, count: int, items: list) -> str:
    words = [str(count), *["-"] * count, "0"]
    return " ".join(words + sequence([*starts, *items]))


def sequence(items: list) -> list[str]:
    if not items:
        return ["skip"]
    words = []
    for item in items[:-1]:
        words += ["seq", *one(item)]
    return words + one(items[-1])


def number(name: str) -> str:
    return name[1:]


def looked(act: tuple | None) -> list:
    return [act] if act else []


def one(item: tuple) -> list[str]:
    match item:
        case ("ite", cond, then, other):
            return ["seq", *sequence(looked(cond)), "ite", *sequence(then), *sequence(other)]
        case ("scope", name, start, body):
            return ["scope", number(name), *sequence([start, *body])]
        case ("while", cond, body):
            return ["loop", "seq", *sequence(looked(cond)), "ite", *sequence(body), "stop", "skip"]
        case ("do", cond, body):
            return ["loop", *sequence(body), "seq", *sequence(looked(cond)), "ite", "skip", "stop"]
        case ("for", name, start, cond, step, body):
            loop = ["loop", "seq", *sequence(looked(cond)), "ite", *sequence(body), "stop",
                    *(one(step) if step else ["skip"])]
            if name is None:
                return loop
            return ["scope", number(name), "seq", *one(start), *loop]
        case ("stop",) | ("again",):
            return [item[0]]
        case ("empty", x):
            return ["make", number(x)]
        case ("move", x, y):
            return ["assign", number(x), number(y)]
        case ("again", x, y):
            return ["look", number(x), number(y)]
        case ("literal" | "pair", x, y, z):
            return sequence([("empty", x), ("gather", x, y), ("gather", x, z)])
        case ("slice" | "copied", x, y):
            return sequence([("empty", x), ("spread", x, y)])
        case ("pick", x, y, place):
            return ["pick", number(x), number(y), str(place)]
        case _:
            return [item[0], *[number(name) for name in item[1:]]]


def value_text(act: tuple) -> str:
    """What stands right of `=`."""
    match act:
        case ("make", x):
            return f'made("{x}")'
        case ("empty", _):
            return "[]"
        case ("clear", _):
            return "undefined"
        case ("literal", _, y, z):
            return f"[{y}, {z}]"
        case ("pair", _, y, z):
            return f"pair({y}, {z})"
        case ("slice", _, y):
            return f"{y}.slice()"
        case ("copied", _, y):
            return f"[...{y}]"
        case ("look", _, y):
            return f"same({y})"
        case ("pick", _, y, place):
            return f"{y}[{place}]"
        case ("move" | "again", _, y):
            return y
    raise ValueError(act)


def act_text(act: tuple) -> str:
    match act:
        case ("read", x):
            return f"show({x})" if x[0] == "l" else f"count({x})"
        case ("give", x):
            return f"eat({x})" if x[0] == "l" else f"consume({x})"
        case ("gather", x, y):
            return f"{x}.push({y})"
        case ("spread", x, y):
            return f"{x}.push(...{y})"
    return f"{act[1]} = {value_text(act)}"


def declared(act: tuple) -> str:
    return f"let {act[1]}: {kTypes[act[1][0]]} = {value_text(act)}"


def condition_text(act: tuple | None) -> str:
    return f"flag({act_text(act)})" if act else "flag(0)"


def body_lines(items: list, indent: str) -> list[str]:
    """The body of a loop: a block that is all of it stays without braces of its own."""
    if len(items) == 1 and items[0][0] == "scope":
        _, _, start, inner = items[0]
        return [f"{indent}{declared(start)};", *lines_of(inner, indent)]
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
                lines += [f"{indent}if ({condition_text(cond)}) {{", *lines_of(then, deeper)]
                if other:
                    lines += [f"{indent}}} else {{", *lines_of(other, deeper)]
                lines.append(f"{indent}}}")
            case ("scope", _, start, body):
                lines += [f"{indent}{{", f"{deeper}{declared(start)};",
                          *lines_of(body, deeper), f"{indent}}}"]
            case ("while", cond, body):
                lines += [f"{indent}while ({condition_text(cond)}) {{",
                          *body_lines(body, deeper), f"{indent}}}"]
            case ("do", cond, body):
                lines += [f"{indent}do {{", *body_lines(body, deeper),
                          f"{indent}}} while ({condition_text(cond)});"]
            case ("for", name, start, cond, step, body):
                head = declared(start) if name is not None else ""
                tail = f" {act_text(step)}" if step else ""
                lines += [f"{indent}for ({head}; {condition_text(cond)};{tail}) {{",
                          *body_lines(body, deeper), f"{indent}}}"]
            case _:
                lines.append(f"{indent}{act_text(item)};")
    return lines


class ListWriter(Writer):
    def __init__(self, seed: int) -> None:
        super().__init__(seed, False)
        self.ending = "-lists"

    def head(self) -> str:
        return kHead

    def written(self, index: int, base: list, items: list) -> Written:
        body = [f"  {declared(start)};" for start in base] + lines_of(items, "  ")
        return Written([f"function run{index}(): void {{", *body, "}", ""], ())


class ListComparison(Comparison):
    def new_writer(self, seed: int, has_ways: bool) -> Writer:
        return ListWriter(seed)

    def new_maker(self, seed: int) -> Maker:
        return ListMaker(seed)

    def line(self, program: tuple) -> str:
        return for_model(*program)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("tz", type=Path)
    parser.add_argument("--count", type=int, default=2000)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--answers", type=int, default=6)
    parser.add_argument("--run", action="store_true")
    parser.add_argument("--show", type=int, default=3)
    options = parser.parse_args()

    comparison = ListComparison(options.tz.resolve(), options.seed, options.count, options.answers)
    report = played(comparison, options.run)
    print("\n".join(report.summary(options.show)))
    return 0 if report.is_fine() else 1


if __name__ == "__main__":
    sys.exit(main())
