"""The ways to write one act of the model as tz.

For the model `give x` is one act. In tz it can be `consume(x)`, `desk.consume(x)`,
`maybe?.consume(x)`, a call through a union, through a type parameter, and so on. The marks
are the same in all of them, so the compiler has to answer the same.

A way gives the text of a call for each of the four functions: `made`, `same`, `count` and
`consume`. A function it does not name is called the plain way.
"""

from dataclasses import dataclass

kNames = ("made", "same", "count", "consume")

kMethods = """{0}made(title: string): Doc[] {{
    return [new Doc(title)];
  }}

  {0}same(items: Lent<Doc[]>): Read<Doc[]> {{
    return items;
  }}

  {0}count(items: Read<Doc[]>): int {{
    return count(items);
  }}

  {0}consume(items: Own<Doc[]>): int {{
    return items.length;
  }}"""

kDeclared = """interface Does {{
  made(title: string): Doc[];
  same(items: Lent<Doc[]>): Read<Doc[]>;
  count(items: Read<Doc[]>): int;
  consume(items: Own<Doc[]>): int;
}}

type Tool = {{
  readonly made: (title: string) => Doc[];
  readonly same: (items: Lent<Doc[]>) => Read<Doc[]>;
  readonly count: (items: Read<Doc[]>) => int;
  readonly consume: (items: Own<Doc[]>) => int;
}};

class Desk implements Does {{
  {methods}

  {statics}
}}

class Child extends Desk {{}}

class Quiet {{
  {quiet}
}}

abstract class Base {{
  public abstract made(title: string): Doc[];
  public abstract same(items: Lent<Doc[]>): Read<Doc[]>;
  public abstract count(items: Read<Doc[]>): int;
  public abstract consume(items: Own<Doc[]>): int;
}}

class Room extends Base {{
  {methods}
}}

class Hall {{
  public desk: Desk;

  public constructor() {{
    this.desk = new Desk();
  }}
}}

class Shelf<T extends Desk> {{
  public desk: T;

  public constructor(desk: Own<T>) {{
    this.desk = desk;
  }}
}}

const madeArrow = (title: string): Doc[] => [new Doc(title)];
const sameArrow = (items: Lent<Doc[]>): Read<Doc[]> => items;
const countArrow = (items: Read<Doc[]>): int => count(items);
const consumeArrow = (items: Own<Doc[]>): int => items.length;

function sameAny<T>(items: Lent<T[]>): Read<T[]> {{
  return items;
}}

function countAny<T>(items: Read<T[]>): int {{
  return items.length;
}}

function consumeAny<T>(items: Own<T[]>): int {{
  return items.length;
}}

function sameAfter(index: int, items: Lent<Doc[]>): Read<Doc[]> {{
  return items;
}}

function countAfter(index: int, items: Read<Doc[]>): int {{
  return items.length + index;
}}

function consumeAfter(index: int, items: Own<Doc[]>): int {{
  return items.length + index;
}}

function sameBeside(items: Lent<Doc[]>, other: Read<Doc[]>): Read<Doc[]> {{
  return items;
}}

function countBeside(items: Read<Doc[]>, other: Read<Doc[]>): int {{
  return items.length + other.length;
}}

function consumeBeside(items: Own<Doc[]>, other: Read<Doc[]>): int {{
  return items.length + other.length;
}}

class Eater {{
  public size: int;

  public constructor(items: Own<Doc[]>) {{
    this.size = items.length;
  }}
}}

class Seer {{
  public size: int;

  public constructor(items: Read<Doc[]>) {{
    this.size = items.length;
  }}
}}

class NearEater extends Eater {{}}

class NearSeer extends Seer {{}}

function sizeIn(result: Own<Result<Doc[], Doc[]>>): int {{
  if (result.isOk()) {{
    return result.value.length;
  }}

  return result.error.length;
}}

function newDesk(): Desk {{
  return new Desk();
}}

"""


def declarations() -> str:
    """What the ways call, as tz."""
    return kDeclared.format(
        methods=kMethods.format("public "),
        statics=kMethods.format("public static "),
        quiet=kMethods.format("public readonly "),
    )


def on(receiver: str, names: tuple[str, ...] = kNames) -> dict[str, str]:
    """The calls of the methods of one object."""
    return {name: f"{receiver}.{name}({{}})" for name in names}


def named(ending: str, before: str = "", after: str = "",
          names: tuple[str, ...] = kNames[1:]) -> dict[str, str]:
    return {name: f"{name}{ending}({before}{{}}{after})" for name in names}


def values(prefix: str) -> dict[str, str]:
    """The calls of the parameters that hold functions."""
    return {name: f"{prefix}{name.capitalize()}({{}})" for name in kNames}


kShapes = {
    "made": "(title: string) => Doc[]",
    "same": "(items: Lent<Doc[]>) => Read<Doc[]>",
    "count": "(items: Read<Doc[]>) => int",
    "consume": "(items: Own<Doc[]>) => int",
}


@dataclass(frozen=True)
class Way:
    name: str
    calls: dict[str, str]
    # what the function that holds the program takes, and what it is given
    types: tuple[str, ...] = ()
    params: tuple[str, ...] = ()
    given: tuple[str, ...] = ()
    start: tuple[str, ...] = ()
    # the class whose method has to hold the program
    inside: str = ""
    # the call may be skipped, so its number may be missing
    is_optional: bool = False
    # why the programs with this way are only checked and not run
    waits: str = ""


kPlain = Way("plain", {name: f"{name}({{}})" for name in kNames})

kNoBuild = "the compiler cannot build it yet"

kWays: tuple[Way, ...] = (
    kPlain,
    Way("method", on("desk"), (), ("desk: Desk",), ("new Desk()",)),
    Way("readonly method", on("quiet"), (), ("quiet: Read<Quiet>",), ("new Quiet()",)),
    Way("optional chain", on("maybe?", ("count", "consume")), (),
        ("maybe: Desk | undefined",), ("new Desk()",), is_optional=True),
    Way("static method", on("Desk")),
    Way("inherited method", on("child"), (), ("child: Child",), ("new Child()",)),
    Way("method of the parent", on("super"), inside="Child"),
    Way("abstract method", on("base"), (), ("base: Base",), ("new Room()",)),
    Way("method of a field", on("hall.desk"), (), ("hall: Hall",), ("new Hall()",)),
    Way("method of an element", on("picked"), (), ("desks: Desk[]",), ("[new Desk()]",),
        ("const picked = desks[0];", "if (picked == undefined) {", "  return;", "}")),
    Way("new object", on("new Desk()")),
    Way("object from a call", on("newDesk()")),
    Way("constructor", {"count": "new Seer({}).size", "consume": "new Eater({}).size"}),
    Way("constructor of the parent",
        {"count": "new NearSeer({}).size", "consume": "new NearEater({}).size"}),
    Way("ok", {"consume": "sizeIn(ok({}))"}),
    Way("err", {"consume": "sizeIn(err({}))"}),
    Way("interface", on("does"), (), ("does: Does",), ("new Desk()",), waits=kNoBuild),
    Way("union", on("either"), (), ("either: Desk | Room",), ("new Desk()",), waits=kNoBuild),
    Way("type parameter", on("bound"), ("B extends Desk",), ("bound: B",), ("new Desk()",)),
    Way("type parameter of a type parameter", on("deep"), ("D extends Desk", "E extends D"),
        ("near: D", "deep: E"), ("new Desk()", "new Desk()")),
    Way("type parameter of a union", on("split"), ("S extends Desk | Room",), ("split: S",),
        ("new Room()",)),
    Way("type parameter of an interface", on("face"), ("F extends Does",), ("face: F",),
        ("new Desk()",)),
    Way("field of a generic class", on("shelf.desk"), (), ("shelf: Shelf<Desk>",),
        ("new Shelf<Desk>(new Desk())",)),
    Way("arrow function", named("Arrow", names=kNames)),
    Way("generic function", named("Any")),
    Way("second argument", named("After", "1, ")),
    Way("beside a new value", named("Beside", after=', made("beside")')),
    Way("function parameter", values("take"), (),
        tuple(f"take{name.capitalize()}: {kShapes[name]}" for name in kNames), kNames),
    Way("function type parameter", values("call"),
        tuple(f"{name.capitalize()} extends {kShapes[name]}" for name in kNames),
        tuple(f"call{name.capitalize()}: {name.capitalize()}" for name in kNames), kNames),
    Way("function in a field", on("tool"), (), ("tool: Tool",),
        ("{ made, same, count, consume }",), waits=kNoBuild),
    Way("one function of two",
        {name: f"(Ask.left < 0 ? {name} : {name}Arrow)({{}})" for name in kNames}),
    Way("local arrow function", {"count": "see({})", "consume": "eat({})"}, start=(
        "const see = (items: Read<Doc[]>): int => items.length;",
        "const eat = (items: Own<Doc[]>): int => items.length;")),
    Way("local function", {"count": "watch({})", "consume": "swallow({})"}, start=(
        "function watch(items: Read<Doc[]>): int {", "  return items.length;", "}",
        "function swallow(items: Own<Doc[]>): int {", "  return items.length;", "}")),
)
