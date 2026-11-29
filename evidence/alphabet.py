"""The alphabet of the walk: every move the walk makes or is planned to make.

A move is one statement, one way to begin a function, or one kind of value. The moves
stand in groups. The pipeline (main.py) walks the groups in order, each one together
with all the groups before it. `ready` says that walk/walk.py can already make the move.

`rules` are the errors of the ownership check a move is added for. Only the rules whose
answer depends on the order of statements are listed here (kRules); the rules about
declarations are left to ordinary tests.

The examples of the moves that are not ready are a sketch: they were not run through
the compiler.
"""

from dataclasses import dataclass


@dataclass(frozen=True)
class Move:
    name: str
    example: str
    rules: tuple[str, ...] = ()
    ready: bool = False


@dataclass(frozen=True)
class Group:
    name: str
    about: str
    moves: tuple[Move, ...]


kRules: dict[str, str] = {
    "TZ4004": "use a value that was given away",
    "TZ4005": "give a value away inside a loop",
    "TZ4006": "change a value while something looks at it",
    "TZ4007": "use a value while something changes it",
    "TZ4008": "give away a value that is only lent",
    "TZ4009": "keep a borrow",
    "TZ4010": "keep a parameter that is only lent",
    "TZ4011": "pass a value to be changed and once more in the same call",
    "TZ4012": "return a part of another value as a value of its own",
    "TZ4013": "return a borrow of another source than the one named",
    "TZ4015": "return a new value as a borrow",
    "TZ4016": "a kept callback uses a let",
    "TZ4017": "a kept callback uses this",
    "TZ4018": "a kept callback uses a borrow",
    "TZ4021": "change a value lent for reading",
    "TZ4022": "change an array while for...of goes over it",
    "TZ4023": "change a readonly array",
    "TZ4024": "give away a module constant",
    "TZ4025": "give away an element of an array",
    "TZ4029": "take a value that has no empty value to leave",
    "TZ4032": "free with 'using' an item the array still owns",
    "TZ4033": "replace or take on a new value, not on a place",
    "TZ4037": "pass a copied value to be changed",
    "TZ4038": "pass a value to be changed as a wider type",
    "TZ4044": "clone a value that cannot be copied",
    "TZ4047": "pass a changeable value as a copy type",
    "TZ4048": "pass copied values as values with one owner",
    "TZ4049": "replace the value of a static field",
    "TZ4050": "give away what a static field holds",
    "TZ4051": "return a borrow of a static field",
    "TZ4054": "a call changes a static field that is looked at",
    "TZ4055": "return a borrow of a module constant",
    "TZ4059": "read a borrow after the block of its target has ended",
}

kStraight = Group(
    "straight",
    "code without branches over whole arrays",
    (
        Move("new", "const v0 = made();", ready=True),
        Move("temp", "let v0 = same(made());", ready=True),
        Move("ref", "let v1 = same(v0);", ready=True),
        Move("set", "v1 = same(v0);", ready=True),
        Move("read", "total += count(v0);", ready=True),
        Move("give", "total += consume(v0);", ("TZ4004", "TZ4009"), ready=True),
        Move("push", 'v0.push(new Doc("p"));', ("TZ4006", "TZ4021"), ready=True),
        Move("open", "{", ready=True),
        Move("close", "}", ("TZ4059",), ready=True),
    ),
)

kOwners = Group(
    "owners",
    "a value changes its owner or gets a second look that writes",
    (
        Move("renew", "v0 = made();"),
        Move("move", "const v1 = v0;"),
        Move("back", "v0 = v1;"),
        Move("edit", "const v1 = edited(v0);", ("TZ4007",)),
        Move("twice", "mixed(v0, v0);", ("TZ4011",)),
    ),
)

kLoops = Group(
    "loops",
    "a statement runs no times, once or twice; a jump leaves the loop early",
    (
        Move("while", "while (turn()) {", ("TZ4005",)),
        Move("do", "do { ... } while (turn());"),
        Move("for", "for (let index = 0; index < turns(); index += 1) {"),
        Move("break", "break;"),
        Move("continue", "continue;"),
        Move("labeled", "break outer;"),
        Move("each", "for (const item of v0) {", ("TZ4022",)),
        Move("each-temp", "for (const item of made()) {"),
    ),
)

kSwitch = Group(
    "switch",
    "a case ends with break or falls into the next one (a known hole is here)",
    (
        Move("switch", "switch (pick()) {"),
        Move("case-break", "case 1: ... break;"),
        Move("case-fall", "case 1: ... case 2:"),
    ),
)

kBranches = Group(
    "branches",
    "a value is given away on one way and kept on the other",
    (
        Move("if", "if (flag()) {"),
        Move("else", "} else {"),
        Move("return", "return total;"),
        Move("choose", "total += count(flag() ? v0 : made());"),
        Move("default", "total += count(maybe(v0) ?? made());"),
        Move("chain", "total += maybe(v0)?.length ?? 0;"),
    ),
)

kElements = Group(
    "elements",
    "a borrow looks at an item of an array, not at the whole array",
    (
        Move("item", "const d0 = v0[0];"),
        Move("put", 'v0[0] = new Doc("x");'),
        Move("pop", "v0.pop();"),
        Move("clear", "v0.length = 0;"),
        Move("give-item", "keep(v0[0]);", ("TZ4025",)),
        Move("take", "const d0 = take(v0[0]);", ("TZ4029",)),
        Move("replace-temp", 'replace(made(), new Doc("x"));', ("TZ4033",)),
        Move("using-item", "using d0 = v0[0];", ("TZ4032",)),
        Move("readonly-push", 'fixed.push(new Doc("p"));', ("TZ4023",)),
        Move("list", "const both = [v0, made()];"),
        Move("split", "const [first, second] = v0;"),
    ),
)

kFields = Group(
    "fields",
    "a value lives in a field of another value",
    (
        Move("holder", "const h0 = new Holder(made());"),
        Move("field", "const v1 = same(h0.items);"),
        Move("field-put", "h0.items = made();"),
        Move("field-give", "total += consume(h0.items);"),
        Move("object", "const o0 = { items: v0 };"),
        Move("unpack", "const { items } = h0;"),
        Move("method-temp", "const v1 = made().slice(0, 1);"),
    ),
)

kClosures = Group(
    "closures",
    "a function keeps a look at a variable of another function",
    (
        Move("capture", "const f0 = (): int => count(v0);"),
        Move("inner", "function inner(): int { return count(v0); }"),
        Move("kept-let", "kept.push(() => total);", ("TZ4016",)),
        Move("kept-this", "kept.push(() => this.size);", ("TZ4017",)),
        Move("kept-borrow", "kept.push(() => count(v1));", ("TZ4018",)),
        Move("yield", "yield same(v0);"),
    ),
)

kEdges = Group(
    "edges",
    "the function begins with parameters and gives a borrow back to its caller",
    (
        Move("param-own", "function p(v0: Own<Doc[]>): int {"),
        Move("param-read", "function p(v0: Read<Doc[]>): int {", ("TZ4008",)),
        Move("param-mut", "function p(v0: Mut<Doc[]>): int {"),
        Move("param-lent", "function p(v0: Lent<Doc[]>): Read<Doc[]> {"),
        Move("this", "public p(): int { ... this.items ... }"),
        Move("keep-param", "this.items = v0;", ("TZ4010",)),
        Move("return-part", "return h0.items;", ("TZ4012",)),
        Move("return-other", "return same(v1);", ("TZ4013",)),
        Move("return-fresh", "return same(made());", ("TZ4015",)),
    ),
)

kGlobals = Group(
    "globals",
    "the target of a borrow lives longer than any function",
    (
        Move("constant", "const v1 = same(kDocs);"),
        Move("give-constant", "total += consume(kDocs);", ("TZ4024",)),
        Move("lent-constant", "return same(kDocs);", ("TZ4055",)),
        Move("static", "const v1 = same(Store.docs);"),
        Move("static-put", "Store.docs = made();", ("TZ4049",)),
        Move("static-give", "total += consume(Store.docs);", ("TZ4050",)),
        Move("static-lent", "return same(Store.docs);", ("TZ4051",)),
        Move("static-call", "Store.refill();", ("TZ4054",)),
    ),
)

kValues = Group(
    "values",
    "the value is not an array of objects",
    (
        Move("instance", 'const v0 = new Doc("one");'),
        Move("string", 'const v0 = `made ${"here"}`;'),
        Move("dict", "const v0 = new Map<string, Doc>();"),
        Move("tuple", "const v0: [Doc, Doc] = pair();"),
        Move("literal", 'const v0 = { name: "one", items: made() };'),
        Move("optional", "const v0: Doc[] | undefined = maybe(made());"),
        Move("result", "const v0 = tried();"),
        Move("json", "const v0 = JSON.parse(text);"),
        Move("iterator", "const v0 = made().values();"),
        Move("function", "const v0 = counter();"),
        Move("copy", "const v0 = new Point(1, 2);"),
        Move("cast", "const v1 = v0 as Read<Doc[]>;"),
        Move("sequence", "total += (count(v0), consume(v0));"),
        Move("template", "const s0 = `${v0.length} of ${count(v0)}`;"),
        Move("mut-copy", "moved(point);", ("TZ4037",)),
        Move("mut-wider", "filled(circles);", ("TZ4038",)),
        Move("clone", "const v1 = structuredClone(handle);", ("TZ4044",)),
        Move("copy-shared", "drawn(changeable);", ("TZ4047",)),
        Move("copy-widened", "owned(points);", ("TZ4048",)),
    ),
)

kGroups: tuple[Group, ...] = (
    kStraight,
    kOwners,
    kLoops,
    kSwitch,
    kBranches,
    kElements,
    kFields,
    kClosures,
    kEdges,
    kGlobals,
    kValues,
)
