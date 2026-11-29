"""The body of a function, written turn by turn."""

from walk.program import kNoise


class Body:
    """The lines of the function, and for each turn the line (from 0) of the statement the
    compiler reports the state at: the statement itself, or the `{` of the block that a
    `}` ends. A turn that only opens a block has no such line (-1)."""

    def __init__(self) -> None:
        self.lines = ["  let total = 0;"]
        self.at: list[int] = []
        self.opened: list[int] = []
        self.declared = 0

    def variable(self) -> str:
        """The name of a new variable."""
        name = f"v{self.declared}"
        self.declared += 1
        return name

    def statement(self, text: str) -> None:
        self.at.append(len(self.lines))
        self.lines.append("  " + text)
        self.lines.append(kNoise)

    def open(self) -> None:
        self.opened.append(len(self.lines))
        self.at.append(-1)
        self.lines.append("  {")

    def close(self) -> None:
        self.at.append(self.opened.pop())
        self.lines.append("  }")
        self.lines.append(kNoise)

    def end(self) -> None:
        """Closes the blocks that are still open and returns the total."""
        for _ in self.opened:
            self.lines.append("  }")
        self.lines.append("  return total;")
