"""Writes what a walk found: report.txt and one file for each hole."""

import os

from walk.moves import Moves
from walk.program import kNoise
from walk.walker import Result


def summary(result: Result) -> list[str]:
    bounds = result.bounds
    refused = sum(result.rejected.values())
    spent = result.seconds
    return [
        f"variables {bounds.variables}, block depth {bounds.depth}, "
        f"conditions {bounds.conditions}, "
        f"levels walked {len(result.levels)} of {bounds.levels}",
        f"positions {result.positions}, pairs {result.pairs}, "
        f"accepted {result.accepted}, rejected {refused}, holes {len(result.holes)}",
        f"left in the queue {result.left} (0 means the walk is complete)",
        f"time {spent:.0f} s, {1000 * spent / max(result.pairs, 1):.0f} ms for a pair",
    ]


def written(result: Result, moves: Moves, folder: str) -> str:
    """Writes the report and the holes into the folder. Returns the path of the report."""
    rows = summary(result) + [""]
    rows.append("level: positions walked from, pairs, accepted, new positions")
    for level in result.levels:
        rows.append(f"  {level[0]}: {level[1]}, {level[2]}, {level[3]}, {level[4]}")
    rows.append("")
    rows.append("rejected, by code")
    for code, count in sorted(result.rejected.items(), key=lambda item: -item[1]):
        rows.append(f"  {count} {code}")
    rows.append("")
    rows.append("holes")
    for number, (position, why) in enumerate(result.holes):
        name = f"hole{number}.tz"
        lines = moves.body(position.turns).lines
        head = moves.imports + moves.head
        probe = head + moves.function("probe", position.turns)
        with open(
            os.path.join(folder, name), "w", encoding="utf-8", newline=""
        ) as file:
            call = moves.call("probe", position.turns)
            before = "".join(row + "\n" for row in moves.before)
            file.write(probe + before + f"console.log({call});\n")
        rows.append(f"  {name}: {why}")
        rows.append("    " + " | ".join(row.strip() for row in lines if row != kNoise))
    path = os.path.join(folder, "report.txt")
    with open(path, "w", encoding="utf-8") as file:
        file.write("\n".join(rows) + "\n")
    return path
