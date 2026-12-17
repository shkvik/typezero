"""Writes the programs of compare.py as tz."""

import random
from dataclasses import dataclass

from model.ways import Way, declarations, kPlain, kWays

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



@dataclass(frozen=True)
class Written:
    lines: list[str]
    ways: tuple[Way, ...]

    def call(self, index: int) -> str:
        given = [one for way in self.ways for one in way.given]
        holder = f"new Inside{index}()." if parent_of(self.ways) else ""
        return f"{holder}run{index}({', '.join(given)});"

    def reason_not_to_run(self) -> str:
        return next((way.waits for way in self.ways if way.waits), "")


def parent_of(ways: tuple[Way, ...]) -> str:
    """The class whose method has to hold the program, if some way needs it."""
    return next((way.inside for way in ways if way.inside), "")


class Writer:
    """Writes one program. With ways it calls the functions in a few different ways: the
    choice depends only on the seed and on the number of the program."""

    def __init__(self, seed: int, has_ways: bool) -> None:
        self.seed = seed
        self.has_ways = has_ways
        self.ending = "-ways" if has_ways else ""

    def written(self, index: int, base: int, items: list) -> Written:
        chance = random.Random(f"{self.seed} {index}")
        ways = [kPlain]
        if self.has_ways:
            ways = chance.sample(kWays, chance.choice([1, 1, 2, 3]))
        text = Text(chance, ways)
        body = [f'  let v{name} = {text.call("made", text.title(f"v{name}"))};' for name in range(base)]
        body += text.lines_of(items, "  ")
        used = tuple(way for way in ways if way.name in text.used)
        types = [one for way in used for one in way.types]
        params = [one for way in used for one in way.params]
        start = [f"  {one}" for way in used for one in way.start]
        open_types = f"<{', '.join(types)}>" if types else ""
        head = f"run{index}{open_types}({', '.join(params)}): void {{"
        parent = parent_of(used)
        if not parent:
            return Written([f"function {head}", *start, *body, "}", ""], used)
        inner = [f"  {line}" for line in (f"public {head}", *start, *body, "}")]
        return Written([f"class Inside{index} extends {parent} {{", *inner, "}", ""], used)

    def head(self) -> str:
        """What stands before the programs of a file."""
        return kHead + (declarations() if self.has_ways else "")

    def file(self, programs: list, chosen: list[int], answers: int) -> tuple[str, dict[int, int]]:
        """One file with the chosen programs, and which program each line belongs to."""
        lines = self.head().split("\n")[:-1]
        owner = {}
        calls = {}
        for index in chosen:
            base, _, items = programs[index]
            written = self.written(index, base, items)
            calls[index] = written.call(index)
            for line in range(len(lines) + 1, len(lines) + len(written.lines) + 1):
                owner[line] = index
            lines += written.lines
        lines += ["const which = process.argv[2] ?? \"\";", ""]
        lines += [f"for (let bits = 0; bits < {2 ** answers}; bits += 1) {{"]
        for index in chosen:
            lines += [f'  if (which == "" || which == "{index}") {{', "    Ask.bits = bits;",
                      f"    Ask.left = {answers};", f"    {calls[index]}", "  }"]
        lines += ["}", "", 'console.log("done");', ""]
        return "\n".join(lines), owner


class Text:
    """The text of one program, and the ways it has used."""

    def __init__(self, chance: random.Random, ways: list[Way]) -> None:
        self.chance = chance
        self.ways = ways
        self.used: set[str] = set()

    def title(self, text: str) -> str:
        return f'"{text}"'

    def way(self, function: str) -> Way:
        found = [way for way in self.ways if function in way.calls]
        if not found:
            return kPlain
        chosen = self.chance.choice(found)
        self.used.add(chosen.name)
        return chosen

    def call(self, function: str, argument: str) -> str:
        return self.way(function).calls[function].format(argument)

    def number(self, function: str, argument: str) -> str:
        """A call whose number is needed, so a call that may be skipped gets one."""
        way = self.way(function)
        text = way.calls[function].format(argument)
        return f"{text} ?? 0" if way.is_optional else text

    def value(self, name: int) -> str:
        """The array that a variable holds or looks at."""
        return f"v{name}"

    def act_text(self, act: tuple) -> str:
        match act:
            case ("make", x):
                return f"v{x} = {self.call('made', self.title(f'new v{x}'))}"
            case ("assign", x, y):
                return f"v{x} = {self.value(y)}"
            case ("look", x, y):
                return f"v{x} = {self.call('same', self.value(y))}"
            case ("read", x):
                return self.call("count", self.value(x))
            case ("give", x):
                return self.call("consume", self.value(x))
        raise ValueError(act)

    def condition_text(self, act: tuple | None) -> str:
        if act is None:
            return "flag(0)"
        if act[0] in ("read", "give"):
            function = "count" if act[0] == "read" else "consume"
            return f"flag({self.number(function, self.value(act[1]))})"
        return f"flag(count(({self.act_text(act)})))"

    def begun_text(self, name: int, start: int | None) -> str:
        if start is None:
            return f"let v{name} = {self.call('made', self.title(f'v{name}'))}"
        return f"let v{name} = {self.call('same', self.value(start))}"

    def body_lines(self, items: list, indent: str) -> list[str]:
        """The body of a loop: a block that is all of it stays without braces of its own."""
        if len(items) == 1 and items[0][0] == "scope":
            _, name, start, inner = items[0]
            return [f"{indent}{self.begun_text(name, start)};", *self.lines_of(inner, indent)]
        return self.lines_of(items, indent)

    def lines_of(self, items: list, indent: str) -> list[str]:
        lines = []
        deeper = indent + "  "
        for item in items:
            match item:
                case ("stop",):
                    lines.append(f"{indent}break;")
                case ("again",):
                    lines.append(f"{indent}continue;")
                case ("ite", cond, then, other):
                    lines.append(f"{indent}if ({self.condition_text(cond)}) {{")
                    lines += self.lines_of(then, deeper)
                    if other:
                        lines.append(f"{indent}}} else {{")
                        lines += self.lines_of(other, deeper)
                    lines.append(f"{indent}}}")
                case ("scope", name, start, body):
                    lines.append(f"{indent}{{")
                    lines.append(f"{deeper}{self.begun_text(name, start)};")
                    lines += self.lines_of(body, deeper)
                    lines.append(f"{indent}}}")
                case ("while", cond, body):
                    lines.append(f"{indent}while ({self.condition_text(cond)}) {{")
                    lines += self.body_lines(body, deeper)
                    lines.append(f"{indent}}}")
                case ("do", cond, body):
                    lines.append(f"{indent}do {{")
                    lines += self.body_lines(body, deeper)
                    lines.append(f"{indent}}} while ({self.condition_text(cond)});")
                case ("for", name, start, cond, step, body):
                    head = self.begun_text(name, start) if name is not None else ""
                    tail = f" {self.act_text(step)}" if step else ""
                    lines.append(f"{indent}for ({head}; {self.condition_text(cond)};{tail}) {{")
                    lines += self.body_lines(body, deeper)
                    lines.append(f"{indent}}}")
                case _:
                    lines.append(f"{indent}{self.act_text(item)};")
        return lines
