import Tz.Bounds.Facts

/-!
The part of tz that matters for an index: whole variables, arrays with a length that changes,
conditions that compare, and reads of an element.

A read is marked `bare` when the code has no check of the index: the compiler took it out
because it proved the index. A bare read outside of the array is the error the model is about.
A read with a check can never go wrong: outside of the array it gives `undefined`.
-/

namespace Tz.Bounds

/-- A term and a constant: `i`, `i + 1`, `a.length - 1`, `5`. -/
structure Linear where
  term : Term
  offset : Int
  deriving Repr, DecidableEq

/-- What the expression is worth now. -/
def State.at (s : State) (value : Linear) : Int :=
  s.of value.term + value.offset

/-- A condition of an `if` or of a loop. -/
inductive Cond where
  /-- `small < large` -/
  | less (small large : Linear)
  /-- `small <= large` -/
  | most (small large : Linear)
  /-- `first == second` -/
  | same (first second : Linear)
  deriving Repr

def Cond.eval (s : State) : Cond → Bool
  | .less small large => decide (s.at small < s.at large)
  | .most small large => decide (s.at small ≤ s.at large)
  | .same first second => decide (s.at first = s.at second)

inductive Stmt where
  /-- `x = value;` The value may name `x` itself: `x = x + 1`. -/
  | set (x : Nat) (value : Linear)
  /-- `a[index]`; `bare` when there is no check of the index in the code. -/
  | read (a : Nat) (index : Linear) (bare : Bool)
  /-- `a[index] = item;` A write at the end makes the array longer by one. `bare` when the
  code has neither a check of the index nor the way that makes the array longer. -/
  | write (a : Nat) (index : Linear) (bare : Bool)
  /-- `a.push(item);` -/
  | push (a : Nat)
  /-- `a.pop();` An empty array stays empty. -/
  | pop (a : Nat)
  /-- Something the check does not follow gave the array another length: a call, `a.length = n`. -/
  | resize (a : Nat) (length : Nat)
  | seq (first second : Stmt)
  | branch (test : Cond) (yes no : Stmt)
  | loop (test : Cond) (body : Stmt)
  deriving Repr

def State.set (s : State) (x : Nat) (value : Int) : State :=
  { s with values := fun y => if y = x then value else s.values y }

def State.resize (s : State) (a : Nat) (length : Nat) : State :=
  { s with lengths := fun b => if b = a then length else s.lengths b }

/-- The index is inside the array. -/
def State.inside (s : State) (a : Nat) (index : Linear) : Bool :=
  decide (0 ≤ s.at index ∧ s.at index < (s.lengths a : Int))

inductive Result where
  /-- The statement ended. -/
  | done (s : State)
  /-- A read or a write without a check went outside of its array, or a write went past the
  end and would have left holes. -/
  | broken
  /-- The steps ran out: the program may run for ever. -/
  | unfinished

/-- Runs the statement for at most so many steps. -/
def run : Nat → Stmt → State → Result
  | 0, _, _ => .unfinished
  | _ + 1, .set x value, s => .done (s.set x (s.at value))
  | _ + 1, .read a index bare, s =>
    if bare && !s.inside a index then .broken else .done s
  | _ + 1, .write a index bare, s =>
    if s.inside a index then .done s
    else if bare then .broken
    else if s.at index = (s.lengths a : Int) then .done (s.resize a (s.lengths a + 1))
    else .broken
  | _ + 1, .push a, s => .done (s.resize a (s.lengths a + 1))
  | _ + 1, .pop a, s => .done (s.resize a (s.lengths a - 1))
  | _ + 1, .resize a length, s => .done (s.resize a length)
  | steps + 1, .seq first second, s =>
    match run steps first s with
    | .done after => run steps second after
    | other => other
  | steps + 1, .branch test yes no, s =>
    if test.eval s then run steps yes s else run steps no s
  | steps + 1, .loop test body, s =>
    if test.eval s then
      match run steps body s with
      | .done after => run steps (.loop test body) after
      | other => other
    else .done s

/-- How many times a simple term, a variable or a length, stands inside a term. -/
def Term.uses (t : Term) : Term → Nat
  | .sum first second => t.uses first + t.uses second
  | u => if u = t then 1 else 0

/-- A term grows by the change of a variable as many times as it names the variable. -/
theorem of_set (s : State) (x : Nat) (value : Int) (u : Term) :
    (s.set x value).of u = s.of u + ((Term.value x).uses u : Int) * (value - s.values x) := by
  induction u with
  | zero => simp [State.of, Term.uses]
  | length a => simp [State.of, State.set, Term.uses]
  | value y =>
    by_cases same : y = x
    · subst same
      simp only [State.of, State.set, Term.uses, ↓reduceIte]
      omega
    · simp [State.of, State.set, Term.uses, same]
  | sum first second one other =>
    simp only [State.of, Term.uses, one, other, Int.natCast_add, Int.add_mul]
    omega

/-- The same for the change of a length. -/
theorem of_resize (s : State) (a : Nat) (length : Nat) (u : Term) :
    (s.resize a length).of u =
      s.of u + ((Term.length a).uses u : Int) * ((length : Int) - (s.lengths a : Int)) := by
  induction u with
  | zero => simp [State.of, Term.uses]
  | value x => simp [State.of, State.resize, Term.uses]
  | length b =>
    by_cases same : b = a
    · subst same
      simp only [State.of, State.resize, Term.uses, ↓reduceIte]
      omega
    · simp [State.of, State.resize, Term.uses, same]
  | sum first second one other =>
    simp only [State.of, Term.uses, one, other, Int.natCast_add, Int.add_mul]
    omega

end Tz.Bounds
