"""A case ends with a jump or falls into the next one.

Which case runs comes from outside (`pick()`), so the compiler cannot know it, and every
program is run for every case and once more for a number that no case has. A case has no
block of its own: what it declares lives until the `switch` ends, but only that case uses
it.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position
from walk.turn import Turn

kHead = """class Picks {
  private static picked: int = 0;

  public static start(picked: int): void {
    Picks.picked = picked;
  }

  public static now(): int {
    return Picks.picked;
  }
}

function pick(): int {
  return Picks.now();
}

"""


class Switch(Move):
    """A `switch` begins, and its first case with it."""

    ready = True
    checked = False

    def cost(self) -> int:
        return 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open("switch (pick()) {")
        body.line("case 0:")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_switch()


class Case(Move):
    """The next case begins. When the case before does not end with a jump, it falls into
    this one. The turn names the case by its number, and the case adds the number to the
    total: the state at its start is asked after that."""

    ready = True
    ends = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.top() != "case":
            return []
        count = position.frames[-1].cases
        return [Turn(self.name, count)] if count < bounds.cases else []

    def write(self, turn: Turn, body: Body) -> None:
        body.line(f"case {turn.first}:")
        body.statement(f"total += {turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.turn_case("case")


class Default(Move):
    """The last case begins: the one for every number no other case has."""

    ready = True
    ends = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.top() != "case":
            return []
        count = position.frames[-1].cases
        return [Turn(self.name, count)] if count < bounds.cases else []

    def write(self, turn: Turn, body: Body) -> None:
        body.line("default:")
        body.statement(f"total += {turn.first};")

    def apply(self, turn: Turn, position: Position) -> None:
        position.turn_case("default")


kSwitch = Group(
    "switch",
    "a case ends with a jump or falls into the next one",
    (
        Switch("switch", "switch (pick()) { case 0:"),
        Case("case", "case 1: total += 1;"),
        Default("otherwise", "default: total += 1;"),
    ),
    kHead,
)
