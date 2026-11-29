"""A mutant: the compiler with one rule switched off."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Mutant:
    """`file` is a source of the compiler (from compiler/), `old` is the text in it that is
    replaced with `new`. `what` says which programs the mutant wrongly accepts."""

    name: str
    what: str
    file: str
    old: str
    new: str
