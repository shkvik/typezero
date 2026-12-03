"""The statements the walk of strings is made of.

A string is a value with one owner, but the ownership check does not follow it: where an
array would be refused, the compiler copies the text. So no program of strings is refused,
the state the compiler prints tells nothing about them, and two programs cannot be merged
by it. This walk therefore runs every program up to a number of statements.

Every program has two variables, an object with a string in a field and an array of
strings. A statement makes a string, copies it, adds to it, takes a part of it, puts it
into the field or the array and takes it back, gives it to a function, or swaps the two
variables. `{seed}` in a statement is the number of the statement in the program, so the
strings it makes differ.

A constant that gets a string from a variable, a field, an element or a part of one only
looks at it: no copy is made unless the place changes while the constant is still read.
A value read in a statement is copied when a later part of the same statement changes the
place it was read from. The moves named `look-…` and `hold-…` are these cases.
"""

kHead = """class Note {
  public text: string;

  public constructor(text: string) {
    this.text = text;
  }
}

function long(seed: int): string {
  return `a text that is long enough to live in the heap, number ${seed}`;
}

function size(text: Read<string>): int {
  return text.length;
}

function kept(text: Own<string>): int {
  return text.length;
}

function same(text: string): string {
  return text;
}

function mark(text: Read<string>): int {
  return text.length * 3 + text.indexOf("1") + text.lastIndexOf("e");
}

function pair(text: Read<string>, more: int): int {
  return mark(text) + more;
}

function renew(note: Mut<Note>, seed: int): int {
  note.text = long(seed);

  return seed;
}

function drop(names: Mut<string[]>, seed: int): int {
  names.pop();
  names.push(long(seed));

  return names.length;
}

function reset(note: Mut<Note>, text: string): int {
  note.text = "none";

  return mark(text);
}

"""

kBefore = (
    "let v0 = long(1);",
    "let v1 = long(2);",
    "const note = new Note(long(3));",
    "const names: string[] = [long(4)];",
    "let total = 0;",
)

kAfter = (
    "total += mark(v0);",
    "total += mark(v1);",
    "total += mark(note.text);",
    "total += names.length;",
    "for (const name of names) { total += mark(name); }",
    "return total;",
)

kMoves: tuple[tuple[str, str], ...] = (
    ("new", "v0 = long({seed});"),
    ("short", 'v0 = "short";'),
    ("empty", 'v1 = "";'),
    ("copy", "v0 = v1;"),
    ("copy-back", "v1 = v0;"),
    ("add-new", "v0 += long({seed});"),
    ("add", "v0 += v1;"),
    ("add-self", "v1 += v1;"),
    ("join", "v0 = v0 + v1;"),
    ("template", "v1 = `${v0}:${v1}`;"),
    ("part", "v1 = v0.slice(3, 40);"),
    ("part-self", "v0 = v0.slice(1);"),
    ("upper", "v0 = v0.toUpperCase();"),
    ("field-set", "note.text = v0;"),
    ("field-get", "v1 = note.text;"),
    ("field-add", "note.text += v1;"),
    ("field-part", "v1 = note.text.slice(5, 30);"),
    ("push", "names.push(v0);"),
    ("item", 'v1 = names[0] ?? "";'),
    ("pop", 'v1 = names.pop() ?? "";'),
    ("read", "total += size(v0);"),
    ("give", "total += kept(v0);"),
    ("same", "v1 = same(v0);"),
    ("closure", "{ const shown = (): int => v0.length; total += shown(); }"),
    ("branch", "if (v0.length > 70) { v0 = v1; } else { v1 += v0; }"),
    ("loop", "for (let index = 0; index < 2; index += 1) { v0 += v1; }"),
    ("swap", "[v0, v1] = [v1, v0];"),
    ("keep", "{ const held = v0; v0 = v1; v1 = held; }"),
    ("look-field", "{ const seen = note.text; note.text = v0; total += mark(seen); }"),
    ("look-kept", "{ const seen = note.text; total += mark(seen); note.text = v1; }"),
    ("look-item", '{ const seen = names[0] ?? ""; names.pop(); total += mark(seen); }'),
    ("look-part", "{ const seen = v0.slice(2, 30); v0 = v1; total += mark(seen); }"),
    ("look-push", '{ const seen = note.text; names.push(seen); note.text += "!"; }'),
    (
        "look-chain",
        "{ const whole = v0; const part = whole.slice(1, 50); "
        "names.push(whole); total += mark(part); }",
    ),
    (
        "look-loop",
        "{ const seen = v0; for (let index = 0; index < 2; index += 1) "
        '{ total += size(seen); v0 += "x"; } }',
    ),
    (
        "look-call",
        "{ const seen = note.text; total += renew(note, {seed}) + mark(seen); }",
    ),
    ("hold-arg", "total += pair(note.text, renew(note, {seed}));"),
    ("hold-item", 'total += pair(names[0] ?? "", drop(names, {seed}));'),
    ("hold-plus", "v1 = note.text + `${renew(note, {seed})}`;"),
    ("hold-self", "total += reset(note, note.text);"),
    ("hold-part", "total += pair(note.text.slice(2, 30), renew(note, {seed}));"),
    ("part-arg", "total += pair(v0.slice(2, 30).trim(), 1);"),
)


def statement(move: int, seed: int) -> str:
    """The text of a move that stands at the given place in a program."""
    return kMoves[move][1].replace("{seed}", str(seed))


def function(name: str, moves: tuple[int, ...]) -> str:
    """A function that runs the moves and gives back a number that depends on every
    string the program has at its end."""
    rows = list(kBefore)
    rows.extend(statement(move, 10 + place) for place, move in enumerate(moves))
    rows.extend(kAfter)
    body = "".join(f"  {row}\n" for row in rows)
    return f"function {name}(): int {{\n{body}}}\n\n"


def shown(moves: tuple[int, ...]) -> str:
    """The statements of a program in one line, for a report."""
    return " | ".join(statement(move, 10 + place) for place, move in enumerate(moves))
