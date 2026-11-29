"""The outcome of a step."""

from dataclasses import dataclass, field
from enum import Enum


class Status(Enum):
    PASSED = "ok"
    FAILED = "FAIL"
    TODO = "todo"
    SKIPPED = "skip"


@dataclass
class Outcome:
    """`facts` are numbers a later step may read; `rules` are the errors of the ownership
    check the step made the compiler give."""

    status: Status
    note: str
    facts: dict[str, int] = field(default_factory=dict[str, int])
    rules: set[str] = field(default_factory=set[str])
    step: str = ""
    seconds: float = 0.0
