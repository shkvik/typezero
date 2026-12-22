"""The moves of one walk: the groups it is told to walk with, taken together."""

import re
from collections.abc import Sequence

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.position import Position
from walk.program import function_of, home_of, kBase, kNoiseFunction
from walk.turn import Turn


kImportLine = re.compile(r'import \{ ([^}]+) \} from "([^"]+)";')


def joined_imports(groups: Sequence[Group]) -> str:
    """The imports of all the groups; what several of them take from one module stands in
    one import, since a name may be imported only once."""
    taken: dict[str, set[str]] = {}
    for group in groups:
        for names, module in kImportLine.findall(group.imports):
            taken.setdefault(module, set()).update(names.split(", "))
    return "".join(
        f'import {{ {", ".join(sorted(names))} }} from "{module}";\n\n'
        for module, names in taken.items()
    )


class Moves:
    def __init__(self, groups: Sequence[Group]) -> None:
        self.order = [move for group in groups for move in group.moves]
        self.named = {move.name: move for move in self.order}
        if len(self.named) != len(self.order):
            raise ValueError("two moves of one walk have one name")
        heads = "".join(group.head + group.native for group in groups)
        self.head = kBase + heads + kNoiseFunction
        plains = "".join(group.head + group.plain for group in groups)
        # the same declarations as node is given them
        self.plain = kBase + plains + kNoiseFunction
        self.imports = joined_imports(groups)
        self.locals = [row for group in groups for row in group.locals]
        self.before = [row for group in groups for row in group.before]

    def turns_from(self, position: Position, bounds: Bounds) -> list[Turn]:
        """Every turn that can be made from a position. After a `return` or a jump only
        what is open can be ended; a program has no more conditions and loops than the
        bounds allow."""
        found: list[Turn] = []
        dead = position.is_dead()
        for move in self.order:
            if dead and not move.ends:
                continue
            if position.spent + move.cost() > bounds.conditions:
                continue
            found.extend(move.turns(position, bounds))
        return found

    def after(self, position: Position, turn: Turn) -> Position:
        """The position after a turn, with the state of the position before it."""
        child = position.after(turn)
        move = self.named[turn.move]
        child.asked += move.asks
        child.rounds += move.rounds
        child.spent += move.cost()
        if not move.starts:
            child.begun = True
        move.apply(turn, child)
        child.note_use(turn, position, move.names)
        return child

    def is_checked(self, turn: Turn) -> bool:
        """Whether the compiler is asked after the turn."""
        return self.named[turn.move].checked

    def body(self, turns: Sequence[Turn]) -> Body:
        body = Body(self.locals)
        for turn in turns:
            self.named[turn.move].write(turn, body)
        body.end()
        return body

    def written(
        self, name: str, body: Body, plain: bool = False
    ) -> tuple[str, int, int]:
        """The text of the function with the body: as the compiler is given it, or, when
        `plain`, as node is. And how many lines of it stand before the body and after.
        """
        lines = body.for_node() if plain else body.lines
        params = ", ".join(text for _, text in body.params)
        kResults = {"int": "int", "own": "Doc[]", "lent": "Read<Doc[]>"}
        return function_of(name, lines, params, kResults[body.result], body.method)

    def function(self, name: str, turns: Sequence[Turn], plain: bool = False) -> str:
        """The text of the function the turns make, and of the function that calls it
        when it cannot be called with nothing."""
        body = self.body(turns)
        return self.written(name, body, plain)[0] + self.runner(name, body)

    def is_plain(self, body: Body) -> bool:
        """Whether the function takes nothing, belongs to no class and gives a number."""
        return not body.params and not body.method and body.result == "int"

    def runner(self, name: str, body: Body) -> str:
        """The function that calls the function of a program: it makes an array for every
        parameter and the object for a method, and turns the result into a number."""
        if self.is_plain(body):
            return ""
        rows: list[str] = []
        names: list[str] = []
        for number, _ in enumerate(body.params):
            names.append(f"given{number}")
            rows.append(f"  const given{number} = made();")
        called = f"{name}({', '.join(names)})"
        if body.method:
            rows.append(f"  const home = new {home_of(name)}();")
            called = "home." + called
        if body.result == "own":
            called = f"consume({called}) + Totals.last()"
        if body.result == "lent":
            called = f"count({called}) + Totals.last()"
        rows.append(f"  return {called};")
        return f"function run_{name}(): int {{\n" + "\n".join(rows) + "\n}\n\n"

    def call(self, name: str, turns: Sequence[Turn]) -> str:
        """The expression that runs the program and gives its number."""
        return f"{name}()" if self.is_plain(self.body(turns)) else f"run_{name}()"
