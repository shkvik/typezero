"""Compares the compiler with the model on programs where freeing a value runs code.

python evidence/model/guarded.py <tz.exe> [--count 2000] [--seed 1] [--answers 3] [--run]

The programs are those of shared.py, and some values are guards: objects of a class whose
`[Symbol.dispose]` calls one of the functions of the program. Nobody writes that call: it runs
where the last owner of the guard lets it go, at the end of a block, at an assignment, or right
after the expression that made the guard. A variable or a constant is a guard of one function
as long as it lives. A function uses only guards of the functions before it, so freeing ends.
"""

import argparse
import random
import sys
from pathlib import Path

kHere = Path(__file__).resolve().parent
sys.path.insert(0, str(kHere.parent))

from model.compare import Maker, played, sequence  # noqa: E402
from model.shared import Parts, SharedComparison, SharedMaker, SharedText, SharedWriter  # noqa: E402
from model.writer import Writer, Written  # noqa: E402

# every one makes a guard that nobody keeps, so it is freed at once, and only once
kDropped = (
    "new {guard}({title})",
    "count{guard}(new {guard}({title}))",
    "consume{guard}(new {guard}({title}))",
    "[new {guard}({title})].pop()",
    "count{guard}(made{guard}({title}))",
    "made{guard}({title})",
    "flag(new {guard}({title}).title.length)",
    "[new {guard}({title})].forEach((one) => count{guard}(one))",
)


class GuardMaker(SharedMaker):
    def __init__(self, seed: int) -> None:
        super().__init__(seed)
        self.guards: dict[int, int] = {}
        self.number = 0
        self.last = 0

    def program(self) -> tuple[int, int, Parts]:
        self.guards = {}
        return super().program()

    def owner(self, name: int) -> None:
        """A constant that owns a guard of any function: how many there are is decided later."""
        if self.random.random() < 0.3:
            self.guards[name] = self.random.randrange(self.count)

    def looker(self, name: int, source: int) -> None:
        if source in self.guards:
            self.guards[name] = self.guards[source]

    def local(self, name: int) -> None:
        self.last = name
        if self.number > 0 and self.random.random() < 0.6:
            self.guards[name] = self.random.randrange(self.number)

    def whole(self, parts: Parts) -> tuple[Parts, dict[int, int]]:
        return parts, self.guards

    def alike(self, name: int, visible: list[int]) -> list[int]:
        """The variables that hold the same kind of value."""
        return [one for one in visible if self.guards.get(one) == self.guards.get(name)]

    def named(self) -> int:
        name = super().named()
        self.local(name)
        return name

    def start(self, visible: list[int]) -> int | None:
        found = self.alike(self.last, visible)
        return self.random.choice(found) if found and self.random.random() < 0.35 else None

    def renewed(self) -> list[int]:
        """The owners whose new value does not run the function that is written now."""
        return [one for one in range(self.owners) if self.guards.get(one, -1) < self.number]

    def simple(self, visible: list[int]) -> tuple:
        if self.number > 0 and self.random.random() < 0.12:
            return ("drop", self.random.randrange(self.number), self.random.randrange(len(kDropped)))
        act = super().simple(visible)
        if act[0] == "renew":
            owners = self.renewed()
            return ("renew", self.random.choice(owners)) if owners else ("read", visible[0])
        if act[0] in ("assign", "look") and self.guards.get(act[1]) != self.guards.get(act[2]):
            others = [one for one in self.alike(act[1], visible) if one != act[1]]
            return ("look", act[1], self.random.choice(others)) if others else ("make", act[1])
        return act

    def condition(self, visible: list[int]) -> tuple | None:
        act = super().condition(visible)
        return None if act and act[0] == "drop" else act


def plain(items: list) -> list:
    """The same statements for the model: a guard that nobody keeps is a call."""
    found = []
    for item in items:
        match item:
            case ("drop", number, _):
                found.append(("call", number))
            case ("ite", cond, then, other):
                found.append(("ite", cond, plain(then), plain(other)))
            case ("scope", name, start, body):
                found.append(("scope", name, start, plain(body)))
            case ("while" | "do", cond, body):
                found.append((item[0], cond, plain(body)))
            case ("for", name, start, cond, step, body):
                step = plain([step])[0] if step else None
                found.append(("for", name, start, cond, step, plain(body)))
            case _:
                found.append(item)
    return found


def line(count: int, parts: Parts, guards: dict[int, int]) -> str:
    """The program for the model."""
    words = [str(count)]
    for name in range(count):
        ending = f":{guards[name]}" if name in guards else ""
        if name >= len(parts.starts):
            words.append("-" + ending)
        elif parts.starts[name] is None:
            words.append("own" + ending)
        else:
            words.append("looks:" + ",".join(str(one) for one in parts.targets(name)))
    words.append(str(len(parts.functions)))
    for first, size, body in parts.functions:
        words += sequence([("make", first + at) for at in range(size)] + plain(body))
    owners = [("make", name) for name in range(parts.owners)]
    lookers = [("look", name, parts.starts[name][0])
               for name in range(parts.owners, len(parts.starts))]
    return " ".join(words + sequence(owners + plain(parts.before) + lookers + plain(parts.after)))


class GuardText(SharedText):
    def __init__(self, index: int, parts: Parts, guards: dict[int, int]) -> None:
        super().__init__(index, parts)
        self.guards = guards

    def guard(self, number: int) -> str:
        return f"G{self.index}_{number}"

    def call_for(self, function: str, name: int, argument: str) -> str:
        """A call of the function that takes the kind of value that the variable holds."""
        if name not in self.guards:
            return self.call(function, argument)
        guard = self.guard(self.guards[name])
        return f"new {guard}({argument})" if function == "made" else f"{function}{guard}({argument})"

    def value(self, name: int) -> str:
        if name < self.parts.owners and name in self.guards:
            return f"{self.constant(name)}.guard"
        return super().value(name)

    def act_text(self, act: tuple) -> str:
        match act:
            case ("drop", number, form):
                return kDropped[form].format(guard=self.guard(number), title='"dropped"')
            case ("renew", x) if x in self.guards:
                return f"renew{self.guard(self.guards[x])}({self.constant(x)})"
            case ("give", x) if x < self.parts.owners and x in self.guards:
                return f"swallow{self.guard(self.guards[x])}({self.constant(x)})"
            case ("make", x) if x in self.guards:
                return f"v{x} = {self.call_for('made', x, self.title(f'new v{x}'))}"
            case ("look", x, y) if x in self.guards:
                return f"v{x} = {self.call_for('same', x, self.value(y))}"
            case ("read", x) if x in self.guards:
                return self.call_for("count", x, self.value(x))
            case ("give", x) if x in self.guards:
                return self.call_for("consume", x, self.value(x))
        return super().act_text(act)

    def condition_text(self, act: tuple | None) -> str:
        if act is None or act[1] not in self.guards:
            return super().condition_text(act)
        if act[0] in ("read", "give"):
            return f"flag({self.act_text(act)})"
        return f"flag({self.call_for('count', act[1], f'({self.act_text(act)})')})"

    def begun_text(self, name: int, start: int | None) -> str:
        if start is None:
            return f"let v{name} = {self.call_for('made', name, self.title(f'v{name}'))}"
        return f"let v{name} = {self.call_for('same', name, self.value(start))}"

    def class_lines(self, number: int) -> list[str]:
        """A guard of one function, and what the other programs have for arrays."""
        guard = self.guard(number)
        return [
            f"class {guard} {{",
            "  public title: string;",
            "",
            "  public constructor(title: string) {",
            "    this.title = title;",
            "  }",
            "",
            "  public [Symbol.dispose](): void {",
            f"    f{self.index}_{number}();",
            "  }",
            "}",
            "",
            f"class Box{guard} {{",
            f"  public guard: {guard};",
            "",
            f"  public constructor(guard: Own<{guard}>) {{",
            "    this.guard = guard;",
            "  }",
            "}",
            "",
            f"function made{guard}(title: string): {guard} {{",
            f"  return new {guard}(title);",
            "}",
            "",
            f"function same{guard}(guard: Lent<{guard}>): Read<{guard}> {{",
            "  return guard;",
            "}",
            "",
            f"function count{guard}(guard: Read<{guard}>): int {{",
            "  return guard.title.length;",
            "}",
            "",
            f"function consume{guard}(guard: Own<{guard}>): int {{",
            "  return guard.title.length;",
            "}",
            "",
            f"function renew{guard}(box: Box{guard}): void {{",
            f'  box.guard = new {guard}("renewed");',
            "}",
            "",
            f"function swallow{guard}(box: Own<Box{guard}>): int {{",
            "  return box.guard.title.length;",
            "}",
            "",
        ]

    def function_lines(self, number: int) -> list[str]:
        first, size, body = self.parts.functions[number]
        starts = [f"  {self.begun_text(first + at, None)};" for at in range(size)]
        return [*self.class_lines(number), f"function f{self.index}_{number}(): void {{", *starts,
                *self.lines_of(body, "  "), "}", ""]

    def declared(self, name: int) -> str:
        if name not in self.guards:
            return super().declared(name)
        guard = self.guard(self.guards[name])
        start = self.parts.starts[name]
        if start is None:
            return f'const {self.constant(name)} = new Box{guard}(new {guard}("g{name}"));'
        source, is_call = start
        value = self.value(source)
        return f"const {self.constant(name)} = {f'same{guard}({value})' if is_call else value};"


class GuardWriter(SharedWriter):
    def __init__(self, seed: int) -> None:
        super().__init__(seed)
        self.ending = "-guarded"

    def written(self, index: int, base: int, items: tuple[Parts, dict[int, int]]) -> Written:
        return Written(GuardText(index, *items).lines(), ())


class GuardComparison(SharedComparison):
    def new_writer(self, seed: int, has_ways: bool) -> Writer:
        return GuardWriter(seed)

    def new_maker(self, seed: int) -> Maker:
        return GuardMaker(seed)

    def line(self, program: tuple) -> str:
        _, count, (parts, guards) = program
        return line(count, parts, guards)

    def modes(self, index: int) -> tuple[str, ...]:
        """With the search for leaks the program also frees its constants at the end, which it
        never does otherwise, so their guards would run after the others are gone."""
        _, _, (parts, guards) = self.programs[index]
        has_guards = any(name < parts.owners for name in guards)
        return ("TZ_CHECK_FREED",) if has_guards else super().modes(index)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("tz", type=Path)
    parser.add_argument("--count", type=int, default=2000)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--answers", type=int, default=3)
    parser.add_argument("--run", action="store_true")
    parser.add_argument("--show", type=int, default=3)
    options = parser.parse_args()

    comparison = GuardComparison(options.tz.resolve(), options.seed, options.count,
                                 options.answers)
    report = played(comparison, options.run)
    print("\n".join(report.summary(options.show)))
    return 0 if report.is_fine() else 1


if __name__ == "__main__":
    sys.exit(main())
