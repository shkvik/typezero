"""A borrow looks at an item of an array, not at the whole array.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kElements = Group(
    "elements",
    "a borrow looks at an item of an array, not at the whole array",
    (
        Move("item", "const d0 = v0[0];"),
        Move("put", 'v0[0] = new Doc("x");'),
        Move("pop", "v0.pop();"),
        Move("clear", "v0.length = 0;"),
        Move("give-item", "keep(v0[0]);", ("TZ4025",)),
        Move("take", "const d0 = take(v0[0]);", ("TZ4029",)),
        Move("replace-temp", 'replace(made(), new Doc("x"));', ("TZ4033",)),
        Move("using-item", "using d0 = v0[0];", ("TZ4032",)),
        Move("readonly-push", 'fixed.push(new Doc("p"));', ("TZ4023",)),
        Move("list", "const both = [v0, made()];"),
        Move("split", "const [first, second] = v0;"),
    ),
)
