"""The value is not an array of objects.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kValues = Group(
    "values",
    "the value is not an array of objects",
    (
        Move("instance", 'const v0 = new Doc("one");'),
        Move("string", 'const v0 = `made ${"here"}`;'),
        Move("dict", "const v0 = new Map<string, Doc>();"),
        Move("tuple", "const v0: [Doc, Doc] = pair();"),
        Move("literal", 'const v0 = { name: "one", items: made() };'),
        Move("optional", "const v0: Doc[] | undefined = maybe(made());"),
        Move("result", "const v0 = tried();"),
        Move("json", "const v0 = JSON.parse(text);"),
        Move("iterator", "const v0 = made().values();"),
        Move("function", "const v0 = counter();"),
        Move("copy", "const v0 = new Point(1, 2);"),
        Move("cast", "const v1 = v0 as Read<Doc[]>;"),
        Move("sequence", "total += (count(v0), consume(v0));"),
        Move("template", "const s0 = `${v0.length} of ${count(v0)}`;"),
        Move("mut-copy", "moved(point);", ("TZ4037",)),
        Move("mut-wider", "filled(circles);", ("TZ4038",)),
        Move("clone", "const v1 = structuredClone(handle);", ("TZ4044",)),
        Move("copy-shared", "drawn(changeable);", ("TZ4047",)),
        Move("copy-widened", "owned(points);", ("TZ4048",)),
    ),
)
