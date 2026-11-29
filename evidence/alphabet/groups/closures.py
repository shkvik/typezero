"""A function keeps a look at a variable of another function.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kClosures = Group(
    "closures",
    "a function keeps a look at a variable of another function",
    (
        Move("capture", "const f0 = (): int => count(v0);"),
        Move("inner", "function inner(): int { return count(v0); }"),
        Move("kept-let", "kept.push(() => total);", ("TZ4016",)),
        Move("kept-this", "kept.push(() => this.size);", ("TZ4017",)),
        Move("kept-borrow", "kept.push(() => count(v1));", ("TZ4018",)),
        Move("yield", "yield same(v0);"),
    ),
)
