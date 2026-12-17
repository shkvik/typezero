/-!
The core of tz that the model covers: variables that hold arrays with one owner, functions,
and the constants of a module that every function sees.

A condition is not modelled: which way an `if` goes comes from outside, as a list of
answers. So a claim about every list of answers is a claim about every condition.
-/

namespace Tz

/-- What one simple statement does. `n` is the number of variables. -/
inductive Act (n : Nat) where
  /-- `x = made();` -/
  | make (x : Fin n)
  /-- `x = y;` when `y` owns its value: the value leaves `y`. -/
  | move (x y : Fin n)
  /-- `x = same(y);` where `same` returns a borrow of its argument. Also `x = y;` when `y`
  looks at a value of somebody else, at least on some way. -/
  | look (x y : Fin n)
  /-- `count(x);` -/
  | read (x : Fin n)
  /-- `consume(x);` where `consume` takes `Own`. -/
  | give (x : Fin n)
  deriving Repr, DecidableEq

inductive Stmt (n : Nat) where
  | skip
  | act (a : Act n)
  | seq (s t : Stmt n)
  | ite (s t : Stmt n)
  /-- `{ let x; s }`: `x` is freed at the end, however the block is left. -/
  | scope (x : Fin n) (s : Stmt n)
  /-- Runs `body`, then `step`, again and again. Only `stop` leaves it. `again` in the
  body goes to `step`. -/
  | loop (body step : Stmt n)
  /-- `break;` -/
  | stop
  /-- `continue;` -/
  | again
  /-- `f();` -/
  | call (f : Nat)
  deriving Repr, DecidableEq

namespace Stmt

/-- `while (cond) { body }`: the loop is left right after the condition. -/
def whileLoop (cond body : Stmt n) : Stmt n :=
  loop (seq cond (ite body .stop)) skip

/-- `do { body } while (cond);` -/
def doWhile (body cond : Stmt n) : Stmt n :=
  loop body (seq cond (ite skip .stop))

/-- `for (init; cond; step) { body }` -/
def forLoop (init cond step body : Stmt n) : Stmt n :=
  seq init (loop (seq cond (ite body .stop)) step)

end Stmt

/-- The functions of a program, and what the check knows about them and about the constants
of the module. Everything but `functions` and `isShared` is only a guess that the check
proves right or refuses. -/
structure Code (n : Nat) where
  /-- The bodies. `call f` runs the one with the number `f`. -/
  functions : List (Stmt n) := []
  /-- A constant of the module: one for the whole program, seen by every function. The other
  variables are new in every call. -/
  isShared : Fin n → Bool := fun _ => false
  /-- `uses f x`: `f`, or something it calls, may read the constant `x`. -/
  uses : Nat → Fin n → Bool := fun _ _ => false
  /-- `changes f x`: `f`, or something it calls, may change the constant `x`. -/
  changes : Nat → Fin n → Bool := fun _ _ => false
  /-- The constant may own its value. -/
  owns : Fin n → Bool := fun _ => false
  /-- `looks x y`: the constant `x` may look at what the constant `y` owns. -/
  looks : Fin n → Fin n → Bool := fun _ _ => false

namespace Code

/-- A program without functions. -/
def alone : Code n := {}

def body (code : Code n) (f : Nat) : Stmt n :=
  code.functions.getD f .skip

/-- The variables that are new in every call. -/
def locals (code : Code n) : List (Fin n) :=
  (List.finRange n).filter fun x => !code.isShared x

end Code

end Tz
