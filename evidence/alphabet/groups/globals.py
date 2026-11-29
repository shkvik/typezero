"""The target of a borrow lives longer than any function.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kGlobals = Group(
    "globals",
    "the target of a borrow lives longer than any function",
    (
        Move("constant", "const v1 = same(kDocs);"),
        Move("give-constant", "total += consume(kDocs);", ("TZ4024",)),
        Move("lent-constant", "return same(kDocs);", ("TZ4055",)),
        Move("static", "const v1 = same(Store.docs);"),
        Move("static-put", "Store.docs = made();", ("TZ4049",)),
        Move("static-give", "total += consume(Store.docs);", ("TZ4050",)),
        Move("static-lent", "return same(Store.docs);", ("TZ4051",)),
        Move("static-call", "Store.refill();", ("TZ4054",)),
    ),
)
