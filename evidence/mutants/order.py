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

kNoHolderCheck = Mutant(
    "no-holder-check",
    "elements",
    "an item of an array that was given away may be written to",
    kOwnership + "ownership-check.partial.places.tz",
    "      const isAbove = moved.place.depth < place.depth;\n",
    "      const isAbove = moved.place.depth > place.depth;\n",
)

kNoOptionalMoves = Mutant(
    "no-optional-moves",
    "elements",
    "an item that may be absent stays in its variable when it is given away from one that borrows elsewhere",
    "lower/lowering/partial/lowering.partial.statements.tz",
    "    const alone = this.optionalInner(place.tz) ?? place.tz;\n",
    "    const alone = place.tz;\n",
)

kNoFieldMoves = Mutant(
    "no-field-moves",
    "fields",
    "a value given away from a field stays in the field",
    kOwnership + "ownership-check.partial.values.tz",
    "    const isField = expr.kind == ExprKind.Member || this.isTupleItem(expr);\n",
    "    const isField = this.isTupleItem(expr);\n",
)

kNoWholeOverPart = Mutant(
    "no-whole-over-part",
    "fields",
    "a value may be given away or replaced while something looks at a part of it",
    kOwnership + "ownership-check.partial.places.tz",
    "    if (shorter.depth == 0 || shorter.path == longer.path) {\n",
    "    if (shorter.path == longer.path) {\n",
)

kNoUseInFunctions = Mutant(
    "no-use-in-functions",
    "closures",
    "a function may be made around a variable whose value is given away",
    kOwnership + "ownership-check.partial.closures.tz",
    "    this.evaluateName(name, true);\n\n    const holding = this.holdingOf(key);\n",
    "    const holding = this.holdingOf(key);\n",
)

kNoCapturedCheck = Mutant(
    "no-captured-check",
    "closures",
    "a function may be called after a variable it uses was given away",
    kOwnership + "ownership-check.partial.expressions.tz",
    "      this.checkCaptured(key, expr.loc);\n",
    "",
)

kNoKeptInPlace = Mutant(
    "no-kept-in-place",
    "closures",
    "a function that uses variables where they stand may be given away to be kept",
    kOwnership + "ownership-check.partial.closures.tz",
    "    if (first == undefined) {\n      return false;\n    }\n",
    "    if (first == undefined || loc >= 0) {\n      return false;\n    }\n",
)

kNoCallUse = Mutant(
    "no-call-use",
    "closures",
    "a function that was given away may be called",
    kOwnership + "ownership-check.partial.calls.tz",
    "      this.evaluateName(callee, true);\n",
    "",
)

kNoReturnSource = Mutant(
    "no-return-source",
    "edges",
    "a function may give back a borrow of anything, also of what dies with it",
    kOwnership + "ownership-check.partial.returns.tz",
    "    this.errors.writeFound(this.home, problem);\n",
    "",
)

kNoLentKeep = Mutant(
    "no-lent-keep",
    "edges",
    "a parameter that is only lent may be given away",
    kOwnership + "ownership-check.partial.values.tz",
    "        return this.reportLentTaken(place.root, place, expr.loc);\n",
    "        return this.ownedTaken(place, expr);\n",
)

kNoFarTargets = Mutant(
    "no-far-targets",
    "globals",
    "a value put into a field that is not reached from a variable is not given away",
    "semantic/code/expression-types/partial/assignments/"
    "expression-types.partial.assignment-checks.tz",
    "    if (key == undefined) {\n"
    "      return this.peekType(target, module);\n"
    "    }\n",
    "    if (key == undefined) {\n      return undefined;\n    }\n",
)

kNoStaticCalls = Mutant(
    "no-static-calls",
    "globals",
    "a call may change a value that lives longer than the program while something looks at it",
    kOwnership + "ownership-check.partial.static-calls.tz",
    "      if (!this.isChangedBy(check)) {\n",
    "      if (!this.isChangedBy(check) || check.loc >= 0) {\n",
)

kNoUnwrapTake = Mutant(
    "no-unwrap-take",
    "values",
    "`unwrapOr` gives out what is inside a Result and leaves it in the variable too",
    kOwnership + "ownership-check.partial.rules.tz",
    "      return !this.values.isCopy(this.values.types.store.valueOf(type));\n",
    "      return false;\n",
)

kNoResultMoves = Mutant(
    "no-result-moves",
    "values",
    "a Result given away from a variable that borrows elsewhere stays in the variable",
    "lower/lowering/partial/lowering.partial.statements.tz",
    "    const isAlone = this.isSingleOwner(probe) || this.hasOwnHalf(alone);\n",
    "    const isAlone = this.isSingleOwner(probe);\n",
)

kNoTakenHalf = Mutant(
    "no-taken-half",
    "values",
    "`unwrapOr` counts what it takes out of a Result once more and never frees the Result",
    "lower/lowering/partial/lowering.partial.result-moves.tz",
    "    const isTaken = result.owned == true;\n",
    "    const isTaken = false;\n",
)

kNoNextPass = Mutant(
    "no-next-pass",
    "loops",
    "a borrow of what lives in the body of a loop may be read on the next pass",
    kOwnership + "ownership-check.partial.variables.tz",
    "    if (variable.lost != undefined) {\n      return variable.lost;\n    }\n",
    "",
)

kNoShortArrays = Mutant(
    "no-short-arrays",
    "elements",
    "the first item taken by the shape of an array is read even when the array is empty",
    "semantic/code/expression-types/partial/indexing/"
    "expression-types.partial.patterns.tz",
    "    return this.types.optional(item);\n",
    "    return item;\n",
)

kNoWriterCalls = Mutant(
    "no-writer-calls",
    "closures",
    "a function that writes to a variable may be called while a loop goes over it",
    kOwnership + "ownership-check.partial.variables.tz",
    "      this.changePlace(whole, loc);\n",
    "      this.checkUsable(whole, loc);\n",
    True,
)

kNoInsideLooks = Mutant(
    "no-inside-looks",
    "fields",
    "an array reached through a method of an object may be changed while a loop goes over it",
    kOwnership + "ownership-check.partial.call-results.tz",
    "      this.loanInside(loan.place, kind, loan.frozen),\n",
    "      this.loanOn(loan.place, kind, loan.frozen),\n",
    True,
)

kMutants: tuple[Mutant, ...] = (
    kNoBlockEnds,
    kNoKeptTemporaries,
    kNoFlaggedMoves,
    kNoBranchHoldings,
    kNoSecondPass,
    kNoFallThrough,
    kNoHolderCheck,
    kNoOptionalMoves,
    kNoFieldMoves,
    kNoWholeOverPart,
    kNoUseInFunctions,
    kNoCapturedCheck,
    kNoKeptInPlace,
    kNoCallUse,
    kNoReturnSource,
    kNoLentKeep,
    kNoFarTargets,
    kNoStaticCalls,
    kNoUnwrapTake,
    kNoResultMoves,
    kNoTakenHalf,
    kNoNextPass,
    kNoShortArrays,
    kNoWriterCalls,
    kNoInsideLooks,
)
