"""A case ends with break or falls into the next one. A known hole is here.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kSwitch = Group(
    "switch",
    "a case ends with break or falls into the next one (a known hole is here)",
    (
        Move("switch", "switch (pick()) {"),
        Move("case-break", "case 1: ... break;"),
        Move("case-fall", "case 1: ... case 2:"),
    ),
)
