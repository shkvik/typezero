"""A value is given away on one way and kept on the other.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kBranches = Group(
    "branches",
    "a value is given away on one way and kept on the other",
    (
        Move("if", "if (flag()) {"),
        Move("else", "} else {"),
        Move("return", "return total;"),
        Move("choose", "total += count(flag() ? v0 : made());"),
        Move("default", "total += count(maybe(v0) ?? made());"),
        Move("chain", "total += maybe(v0)?.length ?? 0;"),
    ),
)
