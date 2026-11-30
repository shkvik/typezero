"""The body of a function, written turn by turn."""

from collections.abc import Sequence

from walk.program import kNoise


class Body:
    """The lines of the function, and for each turn the line (from 0) of the statement the
    compiler reports the state at: the statement itself, or the first line of the block or
    `if` that a `}` ends. A turn that only opens something has no such line (-1). What is
    open is kept with the text that ends it.

    A statement that uses what only the compiler has is given a second text, for node:
    plain statements that do the same.

    The function may have parameters, be a method of a class, and give back an array or
    a borrow in place of its total: then it puts the total away before it returns."""

    def __init__(self, locals: Sequence[str] = ()) -> None:
        self.lines = ["  let total = 0;"] + ["  " + row for row in locals]
        self.plain: dict[int, str] = {}
        self.at: list[int] = []
        self.opened: list[tuple[int, str]] = []
        self.declared = 0
        # the parameters, each as its mode and the text that declares it
        self.params: list[tuple[str, str]] = []
        # what the function gives back: "int", "own" (an array) or "lent" (a borrow of
        # the parameter `source`)
        self.result = "int"
        self.source = -1
        self.method = False
        # whether a `return` at the top of the function has ended it
        self.done = False

    def param(self, mode: str) -> None:
        """A new parameter: the state is reported at the first line of the body."""
        name = self.variable()
        self.params.append((mode, f"{name}: {mode}<Doc[]>"))
        self.at.append(0)

    def shape(self) -> None:
        """A turn that changes what stands around the body, not the body."""
        self.at.append(-1)

    def back(self, text: str) -> None:
        """A `return` of what the function gives back in place of its total."""
        self.lines.append("  Totals.keep(total);")
        self.last(text)
        if not self.opened:
            self.done = True

    def variable(self) -> str:
        """The name of a new variable."""
        name = f"v{self.declared}"
        self.declared += 1
        return name

    def depth(self) -> int:
        """How many blocks, branches and loops are open."""
        return len(self.opened)

    def statement(self, text: str, plain: str | None = None) -> None:
        if plain is not None:
            self.plain[len(self.lines)] = "  " + plain
        self.at.append(len(self.lines))
        self.lines.append("  " + text)
        self.lines.append(kNoise)

    def for_node(self) -> list[str]:
        """The lines of the function as node is given them."""
        return [self.plain.get(number, row) for number, row in enumerate(self.lines)]

    def line(self, text: str) -> None:
        """A line that is not a statement: the compiler reports no state at it."""
        self.lines.append("  " + text)

    def last(self, text: str) -> None:
        """A statement after which nothing runs, so no noise follows it."""
        self.at.append(len(self.lines))
        self.lines.append("  " + text)

    def open(self, text: str = "{", ending: str = "}") -> None:
        self.opened.append((len(self.lines), ending))
        self.at.append(-1)
        self.lines.append("  " + text)

    def turn(self, text: str) -> None:
        """A line in the middle of what is open: one part of it ends, another begins."""
        self.at.append(-1)
        self.lines.append("  " + text)

    def close(self) -> None:
        line, ending = self.opened.pop()
        self.at.append(line)
        self.lines.append("  " + ending)
        self.lines.append(kNoise)

    def end(self) -> None:
        """Closes what is still open and returns: the total, a new array, or a borrow of
        the parameter the function names."""
        for _, ending in reversed(self.opened):
            self.lines.append("  " + ending)
        if self.done:
            return
        if self.result == "int":
            self.lines.append("  return total;")
            return
        self.lines.append("  Totals.keep(total);")
        if self.result == "own":
            self.lines.append("  return made();")
        else:
            self.lines.append(f"  return v{self.source};")
