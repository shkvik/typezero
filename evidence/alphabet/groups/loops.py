"""A statement runs no times, once or more; a jump leaves the loop early.

How many times a loop runs comes from outside (`turn()`), so the compiler cannot know it,
and every program is run for no times, once, twice and three times. A `do` runs once
more than that. A `for...of` goes over the three items of an array.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import Position, kBreakKinds, kLabelKinds, kLoopKinds
from walk.turn import Turn

kEach = frozenset({"each"})

kHead = """class Turns {
  private static left: int = 0;
  private static rest: int = 0;

  public static start(rounds: int): void {
    Turns.left = rounds % 4;
    Turns.rest = rounds >> 2;
  }

  public static next(): boolean {
    if (Turns.left > 0) {
      Turns.left -= 1;

      return true;
    }

    Turns.left = Turns.rest % 4;
    Turns.rest = Turns.rest >> 2;

    return false;
  }
}

function turn(): boolean {
  return Turns.next();
}

"""


class While(Move):
    """A loop that may run no times begins."""

    ready = True
    checked = False
    rounds = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open("while (turn()) {")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_loop("while")


class Do(Move):
    """A loop that runs at least once begins."""

    ready = True
    checked = False
    rounds = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open("do {", "} while (turn());")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_loop("do")


class For(Move):
    """A loop with a counter begins: a `continue` in it goes to the step, not to the
    condition."""

    ready = True
    checked = False
    rounds = 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open(
            f"for (let round{body.depth()} = 0; turn(); round{body.depth()} += 1) {{"
        )

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_loop("for")


class Each(Move):
    """A loop over the items of a variable begins: the loop looks at the array until it
    ends."""

    ready = True
    checked = False

    def cost(self) -> int:
        return 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.depth >= bounds.depth:
            return []
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.open(f"for (const item{body.depth()} of v{turn.first}) {{")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_loop("each", turn.first)


class EachTemp(Move):
    """A loop over the items of an array that has no variable begins: the array lives
    until the loop ends."""

    ready = True
    checked = False

    def cost(self) -> int:
        return 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.depth < bounds.depth else []

    def write(self, turn: Turn, body: Body) -> None:
        body.open(f"for (const item{body.depth()} of made()) {{")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_loop("each")


class Item(Move):
    """The item of a `for...of` is read. The turn names the loop by its depth."""

    ready = True
    names = False

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, depth) for depth in position.within(kEach)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += item{turn.first}.name.length;")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Break(Move):
    """The innermost loop or `switch` ends early."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.within(kBreakKinds) else []

    def write(self, turn: Turn, body: Body) -> None:
        body.last("break;")

    def apply(self, turn: Turn, position: Position) -> None:
        position.jump(kBreakKinds)


class Continue(Move):
    """The rest of the body of the innermost loop is skipped."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.within(kLoopKinds) else []

    def write(self, turn: Turn, body: Body) -> None:
        body.last("continue;")

    def apply(self, turn: Turn, position: Position) -> None:
        position.jump(kLoopKinds)


class Label(Move):
    """A block with a name begins: a jump can leave it. One program has one name, so only
    one such block is open at a time."""

    ready = True
    checked = False

    def cost(self) -> int:
        return 1

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.depth >= bounds.depth or position.within(kLabelKinds):
            return []
        return [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.open("outer: {")

    def apply(self, turn: Turn, position: Position) -> None:
        position.enter_label()


class Labeled(Move):
    """The block with the name ends early, with everything that is open inside it."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.within(kLabelKinds) else []

    def write(self, turn: Turn, body: Body) -> None:
        body.last("break outer;")

    def apply(self, turn: Turn, position: Position) -> None:
        position.jump(kLabelKinds)


kLoops = Group(
    "loops",
    "a statement runs no times, once or more; a jump leaves the loop early",
    (
        While("while", "while (turn()) {", ("TZ4005",)),
        Do("do", "do { ... } while (turn());"),
        For("for", "for (let round0 = 0; turn(); round0 += 1) {"),
        Each("each", "for (const item0 of v0) {", ("TZ4022",)),
        EachTemp("each-temp", "for (const item0 of made()) {"),
        Item("item", "total += item0.name.length;"),
        Break("break", "break;"),
        Continue("continue", "continue;"),
        Label("label", "outer: {"),
        Labeled("labeled", "break outer;"),
    ),
    kHead,
)
