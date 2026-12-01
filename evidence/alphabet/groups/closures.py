"""A function keeps a look at a variable of another function.

A variable here may be a function made inside the program: it uses a variable of the
program and can be called later. Such a function lives only while the program runs, so it
uses the variable where it stands. A function that is given away to be kept takes the
value for its own instead.

Every program of the group has a keeper: an object that takes a function and can call it
later, after the variables the function was made around are gone.

The rule about `this` in a kept function needs a method of a class: the group `edges`
has the move for it.
"""

from walk.body import Body
from walk.bounds import Bounds
from walk.group import Group
from walk.move import Move
from walk.position import (
    Holds,
    Position,
    kCaptured,
    kCapturedGive,
    kCapturedWrite,
    kFn,
    kOwn,
    text_of,
)
from walk.refused import Refused
from walk.turn import Turn

kHead = """class Slot {
  public job: (() => int) | undefined;

  public constructor() {
    this.job = undefined;
  }

  public put(job: Own<() => int>): int {
    this.job = job;

    return 1;
  }

  public run(): int {
    const job = this.job;
    if (job == undefined) {
      return 0;
    }

    return job();
  }
}

function later(job: Own<() => int>): int {
  return job();
}

function now(job: Read<() => int>): int {
  return job();
}

function both(target: Doc[], job: Read<() => int>): int {
  target.push(new Doc("b"));

  return job();
}

"""

kLocals = ("const keeper = new Slot();",)

kKeptBorrow = (
    "{ const kept = made(); const seen = same(kept); "
    "total += later(() => count(seen)); }"
)


def written(position: Position, holds: Holds) -> None:
    """A function is called: when it is one that writes to the array of a variable,
    the array gets one more item."""
    for held in sorted(holds):
        if held[0] == kCapturedWrite and held[1:].isdigit():
            position.grow(position.whole(int(held[1:])))


class Made(Move):
    """A new function that uses a variable of the program. The moves of this kind differ
    in what the function does with the variable: `way` is noted in what the new variable
    holds."""

    ready = True
    way = kCaptured

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        if position.count() >= bounds.variables:
            return []
        return [Turn(self.name, source) for source in position.alive()]

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("const", frozenset({f"{self.way}{turn.first}"}), kFn)


class Capture(Made):
    """The function reads the variable."""

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const {body.variable()} = (): int => count(v{turn.first});")


class CaptureWrite(Made):
    """The function writes to the array of the variable."""

    way = kCapturedWrite

    def write(self, turn: Turn, body: Body) -> None:
        used = f"v{turn.first}"
        body.statement(
            f"const {body.variable()} = (): int => "
            f'{{ {used}.push(new Doc("p")); return {used}.length; }};'
        )


class CaptureGive(Made):
    """The function gives the array of the variable away: a second call would give away
    what is gone."""

    way = kCapturedGive

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const {body.variable()} = (): int => consume(v{turn.first});")


class Plain(Move):
    """A new function that uses no variable of the program: it can be given away."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)] if position.count() < bounds.variables else []

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"const {body.variable()} = (): int => made().length;")

    def apply(self, turn: Turn, position: Position) -> None:
        position.declare("const", frozenset({kOwn}), kFn)


class Call(Move):
    """The function of the program is called."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kFn)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += v{turn.first}();")

    def apply(self, turn: Turn, position: Position) -> None:
        written(position, position.holds(turn.first))


class Now(Move):
    """A function that reads a variable is given to be called at once and not kept."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += now(() => count(v{turn.first}));")

    def apply(self, turn: Turn, position: Position) -> None:
        pass


class Both(Move):
    """One call takes an array to write to it and a function that reads an array, which
    may be the same one."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        alive = position.alive()
        return [Turn(self.name, target, source) for target in alive for source in alive]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += both(v{turn.first}, () => count(v{turn.second}));")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "w")
        position.mark_through(turn.first, "w")
        position.grow(position.whole(turn.first))


class Later(Move):
    """A function that reads a variable is given away to be kept: it takes the array of
    the variable for its own."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += later(() => count(v{turn.first}));")

    def apply(self, turn: Turn, position: Position) -> None:
        position.mark(turn.first, "m")
        position.give(turn.first)


class LaterFn(Move):
    """The function of the program is given away to be kept."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kFn)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += later(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        written(position, position.holds(turn.first))
        position.mark(turn.first, "m")
        position.give(turn.first)


class Put(Move):
    """The keeper takes a function that reads a variable: the function takes the array
    of the variable for its own."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive()]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += keeper.put(() => count(v{turn.first}));")

    def apply(self, turn: Turn, position: Position) -> None:
        position.kept = frozenset({"took " + text_of(position.holds(turn.first))})
        position.mark(turn.first, "m")
        position.give(turn.first)


class PutFn(Move):
    """The keeper takes the function of the program."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name, index) for index in position.alive(kFn)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement(f"total += keeper.put(v{turn.first});")

    def apply(self, turn: Turn, position: Position) -> None:
        position.kept = position.holds(turn.first)
        position.mark(turn.first, "m")
        position.give(turn.first)


class Run(Move):
    """The keeper calls the function it holds, if it holds one."""

    ready = True

    def turns(self, position: Position, bounds: Bounds) -> list[Turn]:
        return [Turn(self.name)]

    def write(self, turn: Turn, body: Body) -> None:
        body.statement("total += keeper.run();")

    def apply(self, turn: Turn, position: Position) -> None:
        written(position, position.kept)


kClosures = Group(
    "closures",
    "a function keeps a look at a variable of another function",
    (
        Capture("capture", "const v1 = (): int => count(v0);"),
        CaptureWrite(
            "capture-write",
            'const v1 = (): int => { v0.push(new Doc("p")); return v0.length; };',
        ),
        CaptureGive("capture-give", "const v1 = (): int => consume(v0);"),
        Plain("plain", "const v0 = (): int => made().length;"),
        Call("call", "total += v1();"),
        Now("now", "total += now(() => count(v0));"),
        Both("both", "total += both(v0, () => count(v1));"),
        Later("later", "total += later(() => count(v0));", ("TZ4016",)),
        LaterFn("later-fn", "total += later(v1);"),
        Put("put-away", "total += keeper.put(() => count(v0));"),
        PutFn("put-away-fn", "total += keeper.put(v1);"),
        Run("run", "total += keeper.run();"),
        Refused("kept-borrow", kKeptBorrow, ("TZ4018",)),
    ),
    kHead,
    "",
    kLocals,
)
