import Tz.Safety
import Tz.Passes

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
def canFail (s : Stmt n) (length : Nat) : Bool :=
  let rec lists : Nat → List (List Bool)
    | 0 => [[]]
    | k + 1 => (lists k).flatMap fun rest => [true :: rest, false :: rest]
  (lists length).any fun answers => Outcome.isError (runProgram 60 s answers)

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
#guard !accepts shift

/-- With two passes the same program would be accepted. -/
def shiftByTwoPasses : Option (Ways 5) := do
  let before ← check shiftStart .initial
  let after ← twoPasses (passOver (.seq .skip (.ite shiftBody .stop)) .skip) before.normal
  check shiftEnd after

#guard shiftByTwoPasses.isSome

/-! H63: the loop is left right after the condition, and the condition gave the value away. -/

def condition : Stmt 1 :=
  all [.act (make 0), whileLoop (.act (give 0)) (.act (make 0)), .act (read 0)]

#guard canFail condition 2
#guard !accepts condition

/-! H64: `break` leaves the block, so the variable of the block is freed. -/

def blockLeft : Stmt 3 :=
  all [.act (make 0), .act (look 1 0),
    whileLoop .skip
      (.scope 2 (all [.act (make 2), .ite (all [.act (look 1 2), .stop]) .skip,
        .act (look 1 0)])),
    .act (read 1)]

#guard canFail blockLeft 2
#guard !accepts blockLeft

/-! Good programs. -/

def refill : Stmt 2 :=
  all [.act (make 0),
    whileLoop .skip (all [.act (look 1 0), .act (read 1), .act (give 0), .act (make 0)]),
    .act (give 0)]

#guard accepts refill
#guard !canFail refill 6

def ownShift : Stmt 3 :=
  all [.act (make 0), .act (make 1), .act (make 2),
    whileLoop .skip (all [.act (move 0 1), .act (move 1 2), .act (make 2)]),
    .act (give 0), .act (give 1), .act (give 2)]

#guard accepts ownShift
#guard !canFail ownShift 6

def fillAfter : Stmt 1 :=
  all [.act (make 0), .act (give 0), doWhile (.act (make 0)) .skip, .act (read 0)]

#guard accepts fillAfter
#guard !canFail fillAfter 4

end Tz.Examples

#print axioms Tz.accepted_is_safe
#print axioms Tz.loop_refused_for_a_reason
