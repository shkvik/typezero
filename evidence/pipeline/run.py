"""What every step is given."""

import os
from dataclasses import dataclass, field

from pipeline.outcome import Outcome


@dataclass
class Run:
    """Where things are, and what the steps before this one found (`done`)."""

    root: str
    compiler: str
    out: str
    verbose: bool = False
    done: list[Outcome] = field(default_factory=list[Outcome])

    def folder(self, step: str) -> str:
        """The folder a step keeps its files in."""
        path = os.path.join(self.out, step)
        os.makedirs(path, exist_ok=True)
        return path

    def say(self, text: str) -> None:
        """A line about the work of a step; shown only when the run is verbose."""
        if self.verbose:
            print("      " + text, flush=True)
