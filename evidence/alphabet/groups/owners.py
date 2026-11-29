"""A value changes its owner, or gets a second look that writes.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kOwners = Group(
    "owners",
    "a value changes its owner or gets a second look that writes",
    (
        Move("renew", "v0 = made();"),
        Move("move", "const v1 = v0;"),
        Move("back", "v0 = v1;"),
        Move("edit", "const v1 = edited(v0);", ("TZ4007",)),
        Move("twice", "mixed(v0, v0);", ("TZ4011",)),
    ),
)
