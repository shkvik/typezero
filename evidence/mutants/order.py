"""The mutants the walk has to catch."""

from mutants.mutant import Mutant

kOwnership = "semantic/ownership/ownership-check/partial/"

kNoBlockEnds = Mutant(
    "no-block-ends",
    "straight",
    "a borrow may be read after the block of its target has ended (TZ4059 is off)",
    kOwnership + "ownership-check.partial.variables.tz",
    "    if (frame == undefined || this.isLeftByReturn(stmt)) {\n"
    "      return;\n"
    "    }\n"
    "\n"
    "    const start = stmt.loc;",
    "    if (frame == undefined || this.isLeftByReturn(stmt) || stmt.loc >= 0) {\n"
    "      return;\n"
    "    }\n"
    "\n"
    "    const start = stmt.loc;",
)

kNoKeptTemporaries = Mutant(
    "no-kept-temporaries",
    "straight",
    "a temporary value that something borrows from is freed right after the call",
    kOwnership + "ownership-check.partial.call-results.tz",
    "    const kept = this.keptLoans(expr, receiver, uses);\n",
    "    const kept: Loan[] = [];\n",
)

kNoFlaggedMoves = Mutant(
    "no-flagged-moves",
    "owners",
    "a value given away from a variable that borrows elsewhere stays in the variable",
    "lower/lowering/partial/lowering.partial.expressions.tz",
    "      const moved =\n"
    "        this.movedLocal(frame, expr) ?? this.movedFlagged(frame, expr);\n",
    "      const moved = this.movedLocal(frame, expr);\n",
)

kNoBranchHoldings = Mutant(
    "no-branch-holdings",
    "branches",
    "after an `if` a variable holds what the last branch left in it, whatever the other did",
    kOwnership + "ownership-check.partial.flow.tz",
    "    if (first.isEmpty && !second.isEmpty) {\n",
    "    if (first.isEmpty || !first.isEmpty) {\n",
)

kNoSecondPass = Mutant(
    "no-second-pass",
    "loops",
    "the body of a loop is checked as if it ran once: what its end leaves is not met at its start",
    kOwnership + "ownership-check.partial.statements.tz",
    "    this.loopPass(cond, body, step);\n"
    "    this.joinWith(before);\n"
    "    this.loopPass(cond, body, step);\n"
    "    this.joinWith(before);\n",
    "    this.loopPass(cond, body, step);\n" "    this.joinWith(before);\n",
)

kNoFallThrough = Mutant(
    "no-fall-through",
    "switch",
    "every case of a `switch` starts with what was before it, whatever the case before left",
    kOwnership + "ownership-check.partial.statements.tz",
    "      const start = this.merged(fallen, before);\n",
    "      const start = this.copyState(before);\n",
)

kMutants: tuple[Mutant, ...] = (
    kNoBlockEnds,
    kNoKeptTemporaries,
    kNoFlaggedMoves,
    kNoBranchHoldings,
    kNoSecondPass,
    kNoFallThrough,
)
