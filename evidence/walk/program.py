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


kHome = """  public items: Doc[];

  public constructor() {
    this.items = made();
  }

"""


def home_of(name: str) -> str:
    """The name of the class a program is a method of."""
    return "Home" + name.capitalize()


def function_of(
    name: str,
    lines: list[str],
    params: str = "",
    result: str = "int",
    method: bool = False,
) -> tuple[str, int, int]:
    """The text of a function with the given body, or of a class with one method that
    has it; and how many lines of the text stand before the body and after it."""
    body = "\n".join(lines)
    head = f"{name}({params}): {result} {{"
    if not method:
        return f"function {head}\n{body}\n}}\n\n", 1, 2
    home = f"class {home_of(name)} {{\n{kHome}  public {head}\n{body}\n  }}\n}}\n\n"
    return home, 2 + kHome.count("\n"), 3
