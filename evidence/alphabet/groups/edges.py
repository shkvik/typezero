"""The function begins with parameters and gives a borrow back to its caller.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kEdges = Group(
    "edges",
    "the function begins with parameters and gives a borrow back to its caller",
    (
        Move("param-own", "function p(v0: Own<Doc[]>): int {"),
        Move("param-read", "function p(v0: Read<Doc[]>): int {", ("TZ4008",)),
        Move("param-mut", "function p(v0: Mut<Doc[]>): int {"),
        Move("param-lent", "function p(v0: Lent<Doc[]>): Read<Doc[]> {"),
        Move("this", "public p(): int { ... this.items ... }"),
        Move("keep-param", "this.items = v0;", ("TZ4010",)),
        Move("return-part", "return h0.items;", ("TZ4012",)),
        Move("return-other", "return same(v1);", ("TZ4013",)),
        Move("return-fresh", "return same(made());", ("TZ4015",)),
    ),
)
