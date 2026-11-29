"""A value lives in a field of another value.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kFields = Group(
    "fields",
    "a value lives in a field of another value",
    (
        Move("holder", "const h0 = new Holder(made());"),
        Move("field", "const v1 = same(h0.items);"),
        Move("field-put", "h0.items = made();"),
        Move("field-give", "total += consume(h0.items);"),
        Move("object", "const o0 = { items: v0 };"),
        Move("unpack", "const { items } = h0;"),
        Move("method-temp", "const v1 = made().slice(0, 1);"),
    ),
)
