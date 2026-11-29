"""A statement runs no times, once or twice; a jump leaves the loop early.

Planned: the walk cannot make these moves yet, and the examples were not run through
the compiler.
"""

from walk.group import Group
from walk.move import Move

kLoops = Group(
    "loops",
    "a statement runs no times, once or twice; a jump leaves the loop early",
    (
        Move("while", "while (turn()) {", ("TZ4005",)),
        Move("do", "do { ... } while (turn());"),
        Move("for", "for (let index = 0; index < turns(); index += 1) {"),
        Move("break", "break;"),
        Move("continue", "continue;"),
        Move("labeled", "break outer;"),
        Move("each", "for (const item of v0) {", ("TZ4022",)),
        Move("each-temp", "for (const item of made()) {"),
    ),
)
