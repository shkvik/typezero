"""The body of a function, written turn by turn."""

from walk.program import kNoise


class Body:
    """The lines of the function, and for each turn the line (from 0) of the statement the
    compiler reports the state at: the statement itself, or the first line of the block or
    `if` that a `}` ends. A turn that only opens something has no such line (-1). What is
    open is kept with the text that ends it."""

    def __init__(self) -> None:
        self.lines = ["  let total = 0;"]
        self.at: list[int] = []
        self.opened: list[tuple[int, str]] = []
        self.declared = 0

    def variable(self) -> str:
        """The name of a new variable."""
        name = f"v{self.declared}"
        self.declared += 1
        return name

    def depth(self) -> int:
        """How many blocks, branches and loops are open."""
        return len(self.opened)

    def statement(self, text: str) -> None:
        self.at.append(len(self.lines))
        self.lines.append("  " + text)
        self.lines.append(kNoise)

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
        """Closes what is still open and returns the total."""
        for _, ending in reversed(self.opened):
            self.lines.append("  " + ending)
        self.lines.append("  return total;")
