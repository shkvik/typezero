"""A step of the pipeline."""

from abc import ABC, abstractmethod

from pipeline.outcome import Outcome
from pipeline.run import Run


class Step(ABC):
    """A step checks one thing. `about` says what a pass of the step proves."""

    name: str
    about: str

    @abstractmethod
    def run(self, run: Run) -> Outcome:
        """Checks the thing. A step that is only designed raises NotImplementedError with
        a line that says what is missing."""
