"""The text every program of the walk has around its moves.

A program is: kBase, the declarations of the groups of moves it is made of, kNoiseFunction,
and then the functions. Between two statements of a function stands kNoise: it takes
memory and gives it back, so that a read of freed memory finds other data there and the
program prints another number than node.
"""

kBase = """class Doc {
  public readonly name: string;
  public visits: int;

  public constructor(name: string) {
    this.name = name;
    this.visits = 0;
  }
}

function made(): Doc[] {
  const items: Doc[] = [];

  items.push(new Doc("first"));
  items.push(new Doc("second one"));
  items.push(new Doc("3"));

  return items;
}

"""

kNoiseFunction = """function noise(): Doc[] {
  const items: Doc[] = [];

  for (let index = 0; index < 8; index += 1) {
    items.push(new Doc(`noise that is long ${index}`));
  }

  return items;
}

"""

kNoise = "  total += noise().length - 8;"


def function_of(name: str, lines: list[str]) -> str:
    """The text of a function with the given body."""
    body = "\n".join(lines)
    return f"function {name}(): int {{\n{body}\n}}\n\n"
