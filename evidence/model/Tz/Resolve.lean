import Tz.Safety

/-!
In tz `x = y;` is written one way and means two things: the value leaves `y`, or `x` looks
where `y` looks. The check decides which, by what it knows about `y`. Here that choice is
made, and the result is a program of the core language.

Nothing has to be trusted in this file: whatever it answers, the program it answers is
checked again, and the proof is about that program.
-/

namespace Tz

/-- A program as it is written. -/
inductive Source (n : Nat) where
  | plain (s : Stmt n)
  | assign (x y : Fin n)
  | seq (s t : Source n)
  | ite (s t : Source n)
  | scope (x : Fin n) (s : Source n)
  | loop (body step : Source n)

def chosen (a : Facts n) (x y : Fin n) : Stmt n :=
  if a.looksNowhere y then .act (.move x y) else .act (.look x y)

/-- Repeats a pass over a loop until it adds no fact. -/
def repeated (turn : Facts n → Option (Stmt n × Facts n × Facts n)) :
    Nat → Facts n → Option (Stmt n × Facts n)
  | 0, _ => none
  | passes + 1, start =>
    match turn start with
    | none => none
    | some (found, out, back) =>
      if back.within start then some (found, out)
      else repeated turn passes (start.join back).kept

/-- Chooses for every `x = y;` by the facts at that place. In a loop the choice is made
again until the facts at its start stay the same. -/
def resolve : Source n → Facts n → Option (Stmt n × Ways n)
  | .plain s, a => (check s a).map fun ways => (s, ways)
  | .assign x y, a =>
    let s := chosen a x y
    (check s a).map fun ways => (s, ways)
  | .seq s t, a => do
    let (first, one) ← resolve s a
    let (second, two) ← resolve t one.normal
    some (.seq first second, { normal := two.normal
                               broken := (one.broken.join two.broken).kept
                               continued := (one.continued.join two.continued).kept })
  | .ite s t, a => do
    let (first, one) ← resolve s a
    let (second, two) ← resolve t a
    some (.ite first second, { normal := (one.normal.join two.normal).kept
                               broken := (one.broken.join two.broken).kept
                               continued := (one.continued.join two.continued).kept })
  | .scope x s, a => do
    let (inner, ways) ← resolve s (a.left x)
    some (.scope x inner, { normal := ways.normal.left x
                            broken := ways.broken.left x
                            continued := ways.continued.left x })
  | .loop body step, a =>
    let turn := fun start => do
      let (inner, one) ← resolve body start
      let (after, two) ← resolve step (one.normal.join one.continued).kept
      some (.loop inner after, (one.broken.join two.broken).kept,
        (two.normal.join two.continued).kept)
    (repeated turn (enoughPasses n) a).map fun (found, out) => (found, { normal := out })

/-- The program of the core language, when the check accepts it. -/
def accepted (s : Source n) : Option (Stmt n) := do
  let (found, _) ← resolve s .initial
  if accepts found then some found else none

theorem source_is_safe (s : Source n) (found : Stmt n) (fine : accepted s = some found)
    (steps : Nat) (answers : List Bool) :
    runProgram steps found answers ≠ .error ∧
    ∀ exit m rest, runProgram steps found answers = .done exit m rest →
      ∀ block, m.alive block = false := by
  have checked : accepts found = true := by
    simp only [accepted, Option.bind_eq_bind, Option.bind_eq_some_iff] at fine
    obtain ⟨⟨other, ways⟩, _, fine⟩ := fine
    split at fine
    · simp only [Option.some.injEq] at fine
      subst fine
      assumption
    · simp at fine
  exact accepted_is_safe found checked steps answers

end Tz
