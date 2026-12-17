import Tz.Safety
import Tz.Passes
import Tz.Resolve

/-!
Programs that show the model means something: it accepts good programs, it refuses the bad
ones found in December 2026, and those really make a memory error when they run.
-/

namespace Tz.Examples

open Stmt Act

def Outcome.isError : Outcome n → Bool
  | .error => true
  | _ => false

/-- Some way the conditions may go, up to `length` answers, ends in a memory error. -/
def canFail (s : Stmt n) (length : Nat) (code : Code n := .alone) : Bool :=
  let rec lists : Nat → List (List Bool)
    | 0 => [[]]
    | k + 1 => (lists k).flatMap fun rest => [true :: rest, false :: rest]
  (lists length).any fun answers => Outcome.isError (runProgram code 60 s answers)

def all : List (Stmt n) → Stmt n
  | [] => .skip
  | [s] => s
  | s :: rest => .seq s (all rest)

/-- The loop rule of the compiler before 16.12.2026: two passes, settled or not. -/
def twoPasses (pass : Pass n) (start : Facts n) : Option (Facts n) := do
  let (_, back) ← pass start
  let (out, _) ← pass (start.join back)
  some (start.join out)

/-! H62: a borrow walks one variable further with each pass.
`0` is `base`, `1` is `last`, `2`, `3`, `4` are `first`, `second`, `third`. -/

def shiftStart : Stmt 5 :=
  all [.act (make 0), .act (make 1), .act (look 2 0), .act (look 3 0), .act (look 4 0)]

def shiftBody : Stmt 5 :=
  all [.act (look 2 3), .act (look 3 4), .act (look 4 1)]

def shiftEnd : Stmt 5 :=
  all [.act (make 1), .act (read 2)]

def shift : Stmt 5 :=
  all [shiftStart, whileLoop .skip shiftBody, shiftEnd]

#guard canFail shift 4
#guard !accepts .alone shift

/-- With two passes the same program would be accepted. -/
def shiftByTwoPasses : Option (Ways 5) := do
  let before ← check .alone shiftStart .initial
  let after ← twoPasses (passOver .alone (.seq .skip (.ite shiftBody .stop)) .skip) before.normal
  check .alone shiftEnd after

#guard shiftByTwoPasses.isSome

/-! H63: the loop is left right after the condition, and the condition gave the value away. -/

def condition : Stmt 1 :=
  all [.act (make 0), whileLoop (.act (give 0)) (.act (make 0)), .act (read 0)]

#guard canFail condition 2
#guard !accepts .alone condition

/-! H64: `break` leaves the block, so the variable of the block is freed. -/

def blockLeft : Stmt 3 :=
  all [.act (make 0), .act (look 1 0),
    whileLoop .skip
      (.scope 2 (all [.act (make 2), .ite (all [.act (look 1 2), .stop]) .skip,
        .act (look 1 0)])),
    .act (read 1)]

#guard canFail blockLeft 2
#guard !accepts .alone blockLeft

/-! Good programs. -/

def refill : Stmt 2 :=
  all [.act (make 0),
    whileLoop .skip (all [.act (look 1 0), .act (read 1), .act (give 0), .act (make 0)]),
    .act (give 0)]

#guard accepts .alone refill
#guard !canFail refill 6

def ownShift : Stmt 3 :=
  all [.act (make 0), .act (make 1), .act (make 2),
    whileLoop .skip (all [.act (move 0 1), .act (move 1 2), .act (make 2)]),
    .act (give 0), .act (give 1), .act (give 2)]

#guard accepts .alone ownShift
#guard !canFail ownShift 6

def fillAfter : Stmt 1 :=
  all [.act (make 0), .act (give 0), doWhile (.act (make 0)) .skip, .act (read 0)]

#guard accepts .alone fillAfter
#guard !canFail fillAfter 4

/-! H94: a constant that looks into another one, `const first = shared[0]`.
`0` is `shared`, `1` is `first`, `2` is a variable of a function. -/

/-- The functions are `clear`, `rename`, and the body of a third one. -/
def withFirst (third : Source 3) (main : Source 3) : Written 3 :=
  { functions := [.plain (.act (make 0)), .plain (.act (read 1)), third]
    main := .seq (.plain (all [.act (make 0), .act (look 1 0)])) main
    isShared := fun x => x != 2
    owns := fun x => x == 0
    refs := fun x => x == 1
    looks := fun x y => x == 1 && y == 0 }

def calls (functions : List Nat) : Source 3 :=
  .plain (all (functions.map Stmt.call))

def failsWhenRun (w : Written 3) : Bool :=
  let code := w.code
  let bodies := w.functions.map fun s => s.everywhere false code .function
  canFail (w.main.everywhere false code .top) 2 { code with functions := bodies }

def isAccepted (w : Written 3) : Bool :=
  (accepted w).isSome

/-- `clear(); rename();` -/
def clearedFirst : Written 3 := withFirst (calls []) (calls [0, 1])

#guard failsWhenRun clearedFirst
#guard !isAccepted clearedFirst

/-- `rename(); clear();` -/
def clearedLast : Written 3 := withFirst (calls []) (calls [1, 0])

#guard !failsWhenRun clearedLast
#guard isAccepted clearedLast

/-- The same two calls in a function: once is fine, and the second time `first` is lost. -/
def bothInside : Written 3 := withFirst (calls [1, 0]) (calls [2])
def twiceInside : Written 3 := withFirst (calls [1, 0]) (calls [2, 2])

#guard isAccepted bothInside
#guard failsWhenRun twiceInside
#guard !isAccepted twiceInside

/-- TZ4054: a function looks at a constant and calls a function that changes it. -/
def lookedOver : Written 3 :=
  withFirst (.seq (.assign 2 0) (.plain (all [.call 0, .act (read 2)]))) (calls [2])

#guard failsWhenRun lookedOver
#guard !isAccepted lookedOver

/-- The constant is given away at the top level, then a function reads it. -/
def givenAway : Written 3 :=
  withFirst (.plain (.act (read 0))) (.plain (all [.act (give 0), .call 2]))

#guard failsWhenRun givenAway
#guard !isAccepted givenAway

/-! H96: freeing a value runs its `[Symbol.dispose]`, with no call in the text.
`0` is the constant `shared`, `1` looks at it, `2` holds a guard whose dispose is function `0`:
it changes `shared`. -/

def withGuard (body : Source 3) : Written 3 :=
  { functions := [.plain (.act (make 0)), body]
    main := .plain (all [.act (make 0), .call 1])
    isShared := fun x => x == 0
    disposer := fun x => if x == 2 then some 0 else none
    owns := fun x => x == 0
    refs := fun _ => false
    looks := fun _ _ => false }

/-- `const first = same(shared); { const guard = new Guard(); } count(first);` -/
def blockOver : Written 3 :=
  withGuard (.seq (.plain (.act (look 1 0)))
    (.seq (.scope 2 (.plain (.act (make 2)))) (.plain (.act (read 1)))))

#guard failsWhenRun blockOver
#guard !isAccepted blockOver

/-- The same block before the look. -/
def blockFirst : Written 3 :=
  withGuard (.seq (.scope 2 (.plain (.act (make 2))))
    (.plain (all [.act (look 1 0), .act (read 1)])))

#guard !failsWhenRun blockFirst
#guard isAccepted blockFirst

/-- `guard = new Guard();` frees the old guard, and `consume(guard)` frees it too. -/
def replacedOver : Written 3 :=
  withGuard (.plain (all [.act (make 2), .act (look 1 0), .act (make 2), .act (read 1)]))
def eatenOver : Written 3 :=
  withGuard (.plain (all [.act (make 2), .act (look 1 0), .act (give 2), .act (read 1)]))

#guard failsWhenRun replacedOver
#guard !isAccepted replacedOver
#guard failsWhenRun eatenOver
#guard !isAccepted eatenOver

/-- The block of an empty variable frees nothing, so nothing runs. -/
def emptyBlock : Written 3 :=
  withGuard (.seq (.plain (.act (look 1 0)))
    (.seq (.scope 2 (.plain (all [.act (make 2), .act (look 1 0), .act (read 1)])))
      (.seq (.plain (.act (look 1 0)))
        (.seq (.scope 2 (.plain .skip)) (.plain (.act (read 1)))))))

#guard !failsWhenRun emptyBlock
#guard isAccepted emptyBlock

/-! H99, H106: arrays of looks. `0` and `1` are `ann` and `bob`, `2` and `3` are the arrays
`views` and `more`, `4` is a look. -/

/-- `ann = made(); bob = made(); views = [ann, bob];` -/
def filled : Stmt 5 :=
  all [.act (make 0), .act (make 1), .act (make 2), .act (gather 2 0), .act (gather 2 1)]

/-- `show(views); last = views[0]; views = []; count(last);` and then both are given away. -/
def taken : Stmt 5 :=
  all [filled, .act (read 2 5), .act (pick 4 2 1), .act (make 2), .act (read 4),
    .act (give 0), .act (give 1)]

#guard accepts .alone taken
#guard !canFail taken 0

/-- The array frees only itself: `eat(views); count(ann);` -/
def eaten : Stmt 5 := all [filled, .act (give 2), .act (read 0)]

#guard accepts .alone eaten
#guard !canFail eaten 0

/-- `consume(ann); show(views);` -/
def itemGone : Stmt 5 := all [filled, .act (give 0), .act (read 2)]

#guard canFail itemGone 0
#guard !accepts .alone itemGone

/-- The same under another name: `more = views; ann = made(); show(more);` -/
def renamed : Stmt 5 := all [filled, .act (move 3 2), .act (make 0), .act (read 3)]

#guard canFail renamed 0
#guard !accepts .alone renamed

/-- `last = views[0]; eat(views); ann = made(); count(last);` -/
def itemOutlives : Stmt 5 :=
  all [filled, .act (pick 4 2 0), .act (give 2), .act (make 0), .act (read 4)]

#guard canFail itemOutlives 0
#guard !accepts .alone itemOutlives

/-- The items go on: `more.push(...views); consume(bob); show(more);` -/
def spreadOver : Stmt 5 :=
  all [filled, .act (make 3), .act (Act.spread 3 2), .act (give 2), .act (give 1), .act (read 3)]

#guard canFail spreadOver 0
#guard !accepts .alone spreadOver

/-- A loop fills the array with what dies at the end of the pass. -/
def filledInLoop : Stmt 5 :=
  all [.act (make 2),
    whileLoop .skip (.scope 0 (all [.act (make 0), .act (gather 2 0)])), .act (read 2)]

#guard canFail filledInLoop 2
#guard !accepts .alone filledInLoop

/-- A loop that shows the array before its end is fine. -/
def shownInLoop : Stmt 5 :=
  whileLoop .skip (.scope 0 (all [.act (make 0), .scope 2 (all [.act (make 2),
    .act (gather 2 0), .act (read 2)])]))

#guard accepts .alone shownInLoop
#guard !canFail shownInLoop 4

/-- An array of arrays of looks: `more.push(views); consume(ann);` and reading two steps far. -/
def nested : Stmt 5 :=
  all [filled, .act (make 3), .act (gather 3 2), .act (give 0), .act (read 3 2)]

#guard canFail nested 0
#guard !accepts .alone nested

end Tz.Examples

#print axioms Tz.accepted_is_safe
#print axioms Tz.written_is_safe
#print axioms Tz.loop_refused_for_a_reason
