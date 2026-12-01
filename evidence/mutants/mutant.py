"""A mutant: the compiler with one rule switched off."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Mutant:
    """`file` is a source of the compiler (from compiler/), `old` is the text in it that is
    replaced with `new`. `what` says which programs the mutant wrongly accepts. `group` is
    the last group of moves the walk needs to catch it: the mutant is walked with that
    group and the groups before it. A group in which the real compiler has holes proves
    nothing here: every mutant would look caught. A mutant that is `mixed` shows only
    inside a branch or a loop: it is walked with its group and the first five."""

    name: str
    group: str
    what: str
    file: str
    old: str
    new: str
    mixed: bool = False
