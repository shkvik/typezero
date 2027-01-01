import Tz.Bounds.Safety

/-!
The numbers of the model are exact; the numbers of a program have 64 bits. The compiler leaves a
check at every sum the facts lean on, and a value that does not fit stops the program
(`panic: Integer overflow`).

This file says what that buys. A machine with such checks never goes on with a wrapped number:
at every step it either stops, or does exactly what the exact model does. So a program the check
accepted reads and writes inside of its arrays on the machine too.
-/

namespace Tz.Bounds

/-- The value fits in an `int`. -/
def fits (value : Int) : Bool :=
  decide (-9223372036854775808 ≤ value ∧ value ≤ 9223372036854775807)

/-- Both sides of the condition fit. -/
def Cond.fits (s : State) : Cond → Bool
  | .less small large => Tz.Bounds.fits (s.at small) && Tz.Bounds.fits (s.at large)
  | .most small large => Tz.Bounds.fits (s.at small) && Tz.Bounds.fits (s.at large)
  | .same first second => Tz.Bounds.fits (s.at first) && Tz.Bounds.fits (s.at second)

inductive Outcome where
  | done (s : State)
  | broken
  | unfinished
  /-- A value did not fit: `panic: Integer overflow`. -/
  | stopped

/-- The run of a machine that checks every value it computes. -/
def runChecked : Nat → Stmt → State → Outcome
  | 0, _, _ => .unfinished
  | _ + 1, .set x value, s =>
    if fits (s.at value) then .done (s.set x (s.at value)) else .stopped
  | _ + 1, .read a index bare, s =>
    if fits (s.at index) then
      if bare && !s.inside a index then .broken else .done s
    else .stopped
  | _ + 1, .write a index bare, s =>
    if fits (s.at index) then
      if s.inside a index then .done s
      else if bare then .broken
      else if s.at index = (s.lengths a : Int) then .done (s.resize a (s.lengths a + 1))
      else .broken
    else .stopped
  | _ + 1, .push a, s => .done (s.resize a (s.lengths a + 1))
  | _ + 1, .pop a, s => .done (s.resize a (s.lengths a - 1))
  | _ + 1, .resize a length, s => .done (s.resize a length)
  | steps + 1, .seq first second, s =>
    match runChecked steps first s with
    | .done after => runChecked steps second after
    | other => other
  | steps + 1, .branch test yes no, s =>
    if test.fits s then
      if test.eval s then runChecked steps yes s else runChecked steps no s
    else .stopped
  | steps + 1, .loop test body, s =>
    if test.fits s then
      if test.eval s then
        match runChecked steps body s with
        | .done after => runChecked steps (.loop test body) after
        | other => other
      else .done s
    else .stopped

/-- The machine stopped, or it did what the exact model does. -/
def Agrees : Outcome → Result → Prop
  | .stopped, _ => True
  | .done s, .done t => s = t
  | .broken, .broken => True
  | .unfinished, .unfinished => True
  | _, _ => False

/-- One statement after another: the machine agrees when both parts agree. -/
theorem then_agrees {first : Outcome} {exact : Result} {next : State → Outcome}
    {after : State → Result} (one : Agrees first exact)
    (other : ∀ s, Agrees (next s) (after s)) :
    Agrees
      (match (generalizing := false) first with
        | .done s => next s
        | other => other)
      (match (generalizing := false) exact with
        | .done s => after s
        | other => other) := by
  cases first with
  | stopped => trivial
  | done s =>
    cases exact with
    | done t =>
      simp only [Agrees] at one
      subst one
      exact other s
    | broken => exact one.elim
    | unfinished => exact one.elim
  | broken =>
    cases exact with
    | done t => exact one.elim
    | broken => trivial
    | unfinished => exact one.elim
  | unfinished =>
    cases exact with
    | done t => exact one.elim
    | broken => exact one.elim
    | unfinished => trivial

theorem checked_agrees : ∀ (steps : Nat) (p : Stmt) (s : State),
    Agrees (runChecked steps p s) (run steps p s) := by
  intro steps
  induction steps with
  | zero =>
    intro p s
    simp only [runChecked, run, Agrees]
  | succ steps before =>
    intro p s
    cases p with
    | set x value =>
      simp only [runChecked, run]
      cases fits (s.at value) <;> simp [Agrees]
    | read a index bare =>
      simp only [runChecked, run]
      cases fits (s.at index) with
      | false => simp [Agrees]
      | true =>
        simp only [↓reduceIte]
        cases (bare && !s.inside a index) <;> simp [Agrees]
    | write a index bare =>
      simp only [runChecked, run]
      cases fits (s.at index) with
      | false => simp [Agrees]
      | true =>
        simp only [↓reduceIte]
        cases s.inside a index with
        | true => simp [Agrees]
        | false =>
          simp only [Bool.false_eq_true, ↓reduceIte]
          cases bare with
          | true => simp [Agrees]
          | false =>
            simp only [Bool.false_eq_true, ↓reduceIte]
            split <;> simp [Agrees]
    | push a => simp [runChecked, run, Agrees]
    | pop a => simp [runChecked, run, Agrees]
    | resize a length => simp [runChecked, run, Agrees]
    | seq first second =>
      simp only [runChecked, run]
      exact then_agrees (before first s) (before second)
    | branch test yes no =>
      simp only [runChecked, run]
      cases test.fits s with
      | false => simp [Agrees]
      | true =>
        simp only [↓reduceIte]
        cases test.eval s with
        | true => simpa using before yes s
        | false => simpa using before no s
    | loop test body =>
      simp only [runChecked, run]
      cases test.fits s with
      | false => simp [Agrees]
      | true =>
        simp only [↓reduceIte]
        cases test.eval s with
        | false => simp [Agrees]
        | true =>
          simp only [↓reduceIte]
          exact then_agrees (before body s) (before (.loop test body))

/-- A program the check accepted never reads or writes outside of an array on the machine
with 64 bits: where a sum does not fit, the machine stops before the read. -/
theorem machine_is_inside (p : Stmt) (out : Facts) (s : State) (steps : Nat)
    (checked : check p [] = some out) : runChecked steps p s ≠ .broken := by
  intro wrong
  have same := checked_agrees steps p s
  have exact := program_is_inside p out s steps checked
  rw [wrong] at same
  cases ran : run steps p s with
  | broken => exact exact ran
  | done after => rw [ran] at same; exact same.elim
  | unfinished => rw [ran] at same; exact same.elim

end Tz.Bounds

#print axioms Tz.Bounds.machine_is_inside
