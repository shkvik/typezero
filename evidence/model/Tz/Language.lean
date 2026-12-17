/-!
The core of tz that the model covers: variables that hold arrays with one owner, arrays of
looks `Read<Doc>[]` that own only themselves, functions, and the constants of a module that
every function sees.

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
  /-- `show(x);` It reads the value, and when that is an array of looks, what its items look
  at too, `deep` steps far: an array of looks may hold arrays of looks. -/
  | read (x : Fin n) (deep : Nat := 1)
  /-- `consume(x);` where `consume` takes `Own`. -/
  | give (x : Fin n)
  /-- `x.push(y);` where `x` is an array of looks: it looks at the value of `y` too. -/
  | gather (x y : Fin n)
  /-- `x.push(...y);` where both are arrays of looks. -/
  | spread (x y : Fin n)
  /-- `x = y[place];` where `y` is an array of looks: `x` looks where the item looks. Past the
  end it gets `undefined`. -/
  | pick (x y : Fin n) (place : Nat)
  /-- `x = undefined;` -/
  | clear (x : Fin n)
  deriving Repr, DecidableEq

/-- The variable whose old value the statement frees. -/
def Act.frees : Act n → Option (Fin n)
  | .make x => some x
  | .move x _ => some x
  | .look x _ => some x
  | .read _ _ => none
  | .give x => some x
  | .gather _ _ => none
  | .spread _ _ => none
  | .pick x _ _ => some x
  | .clear x => some x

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

/-- The statement may give `x` a value. -/
def fills : Stmt n → Fin n → Bool
  | .act a, x => a.frees == some x
  | .seq s t, x => s.fills x || t.fills x
  | .ite s t, x => s.fills x || t.fills x
  | .scope _ s, x => s.fills x
  | .loop s t, x => s.fills x || t.fills x
  | _, _ => false

/-- The blocks of several variables, one in another. -/
def scopes : List (Fin n) → Stmt n → Stmt n
  | [], s => s
  | x :: rest, s => .scope x (scopes rest s)

end Stmt

/-- The functions of a program, and what the check knows about them and about the constants
of the module. Everything but `functions`, `isShared` and `disposer` is only a guess that the check
proves right or refuses. -/
structure Code (n : Nat) where
  /-- The bodies. `call f` runs the one with the number `f`. -/
  functions : List (Stmt n) := []
  /-- A constant of the module: one for the whole program, seen by every function. The other
  variables are new in every call. -/
  isShared : Fin n → Bool := fun _ => false
  /-- The values of `x` have a `[Symbol.dispose]`: the function that runs, with no call in
  the text, when such a value is freed. -/
  disposer : Fin n → Option Nat := fun _ => none
  /-- `uses f x`: `f`, or something it calls, may read the constant `x`. -/
  uses : Nat → Fin n → Bool := fun _ _ => false
  /-- `changes f x`: `f`, or something it calls, may change the constant `x`. -/
  changes : Nat → Fin n → Bool := fun _ _ => false
  /-- The constant may own its value. -/
  owns : Fin n → Bool := fun _ => false
  /-- The constant may be a look itself. An array of looks is not: it owns the array. -/
  refs : Fin n → Bool := fun _ => false
  /-- `looks x y`: the constant `x`, or an item of it, may look at what the constant `y`
  owns. -/
  looks : Fin n → Fin n → Bool := fun _ _ => false

namespace Code

/-- A program without functions. -/
def alone : Code n := {}

/-- The variables that are new in every call. -/
def locals (code : Code n) : List (Fin n) :=
  (List.finRange n).filter fun x => !code.isShared x

/-- Those of them whose values run code when they are freed. -/
def guards (code : Code n) : List (Fin n) :=
  code.locals.filter fun x => (code.disposer x).isSome

/-- The body of `f` is a block of its own: the guards it makes are freed at the end of it. -/
def body (code : Code n) (f : Nat) : Stmt n :=
  match code.functions[f]? with
  | some s => .scopes (code.guards.filter s.fills) s
  | none => .skip

end Code

end Tz
