import Tz.Safety

/-!
In tz `x = y;` is written one way and means two things: the value leaves `y`, or `x` looks
where `y` looks. The check decides which, by what it knows about `y`. Here that choice is
made, what every function uses and changes is found, and the result is a program of the core
language.

Nothing has to be trusted in this file: whatever it answers, the program it answers is
checked again, and the proof is about that program.
-/

namespace Tz

/-- A statement as it is written. -/
inductive Source (n : Nat) where
  | plain (s : Stmt n)
  | assign (x y : Fin n)
  | seq (s t : Source n)
  | ite (s t : Source n)
  | scope (x : Fin n) (s : Source n)
  | loop (body step : Source n)

/-- A program as it is written: the functions, the top level of the module, which variables
are constants of the module, and what each constant holds. -/
structure Written (n : Nat) where
  functions : List (Source n)
  main : Source n
  isShared : Fin n → Bool
  disposer : Fin n → Option Nat := fun _ => none
  owns : Fin n → Bool
  refs : Fin n → Bool
  looks : Fin n → Fin n → Bool

/-- Where a statement stands. A function cannot take a constant away, it only looks. -/
inductive Home where
  | top
  | function
  deriving DecidableEq

def chosen (code : Code n) (home : Home) (a : Facts n) (x y : Fin n) : Stmt n :=
  if !a.ref y && !(home == .function && code.isShared y) then .act (.move x y)
  else .act (.look x y)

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
def resolve (code : Code n) (home : Home) : Source n → Facts n → Option (Stmt n × Ways n)
  | .plain s, a => (check code s a).map fun ways => (s, ways)
  | .assign x y, a =>
    let s := chosen code home a x y
    (check code s a).map fun ways => (s, ways)
  | .seq s t, a => do
    let (first, one) ← resolve code home s a
    let (second, two) ← resolve code home t one.normal
    some (.seq first second, { normal := two.normal
                               broken := (one.broken.join two.broken).kept
                               continued := (one.continued.join two.continued).kept })
  | .ite s t, a => do
    let (first, one) ← resolve code home s a
    let (second, two) ← resolve code home t a
    some (.ite first second, { normal := (one.normal.join two.normal).kept
                               broken := (one.broken.join two.broken).kept
                               continued := (one.continued.join two.continued).kept })
  | .scope x s, a => do
    let (inner, ways) ← resolve code home s (a.left x)
    some (.scope x inner, { normal := ← ways.normal.shut code x
                            broken := ← ways.broken.shut code x
                            continued := ← ways.continued.shut code x })
  | .loop body step, a =>
    let turn := fun start => do
      let (inner, one) ← resolve code home body start
      let (after, two) ← resolve code home step (one.normal.join one.continued).kept
      some (.loop inner after, (one.broken.join two.broken).kept,
        (two.normal.join two.continued).kept)
    (repeated turn (enoughPasses n) a).map fun (found, out) => (found, { normal := out })

/-- The variables a statement reads itself. -/
def Act.reads : Act n → List (Fin n)
  | .make _ => []
  | .move _ y => [y]
  | .look _ y => [y]
  | .read x _ => [x]
  | .give x => [x]
  | .gather x y => [x, y]
  | .spread x y => [x, y]
  | .pick _ y _ => [y]
  | .clear _ => []

def Stmt.reads : Stmt n → List (Fin n)
  | .act a => a.reads
  | .seq s t => s.reads ++ t.reads
  | .ite s t => s.reads ++ t.reads
  | .scope _ s => s.reads
  | .loop s t => s.reads ++ t.reads
  | _ => []

/-- The variables a statement gives a new value itself. -/
def Stmt.makes : Stmt n → List (Fin n)
  | .act (.make x) => [x]
  | .seq s t => s.makes ++ t.makes
  | .ite s t => s.makes ++ t.makes
  | .scope _ s => s.makes
  | .loop s t => s.makes ++ t.makes
  | _ => []

/-- The functions a statement calls itself, also by freeing a value. -/
def Stmt.calls (disposer : Fin n → Option Nat) : Stmt n → List Nat
  | .call f => [f]
  | .act a => (a.frees.bind disposer).toList
  | .seq s t => s.calls disposer ++ t.calls disposer
  | .ite s t => s.calls disposer ++ t.calls disposer
  | .scope x s => (disposer x).toList ++ s.calls disposer
  | .loop s t => s.calls disposer ++ t.calls disposer
  | _ => []

/-- The source with every `x = y;` made a move, or every one made a look. -/
def Source.everywhere (isMove : Bool) (code : Code n) (home : Home) : Source n → Stmt n
  | .plain s => s
  | .assign x y =>
    if isMove && !(home == .function && code.isShared y) then .act (.move x y)
    else .act (.look x y)
  | .seq s t => .seq (s.everywhere isMove code home) (t.everywhere isMove code home)
  | .ite s t => .ite (s.everywhere isMove code home) (t.everywhere isMove code home)
  | .scope x s => .scope x (s.everywhere isMove code home)
  | .loop s t => .loop (s.everywhere isMove code home) (t.everywhere isMove code home)

/-- Adds to every function what the functions it calls have, once for every function. -/
def spread (calls : Array (List Nat)) (known : Array (List (Fin n))) : Array (List (Fin n)) :=
  calls.foldl (init := known) fun found _ =>
    found.mapIdx fun f own => (calls.getD f []).foldl (init := own) fun all g =>
      all ++ (found.getD g []).filter fun x => !all.contains x

/-- What is known about the functions before any of them is checked. -/
def Written.code (w : Written n) : Code n :=
  let start : Code n := { isShared := w.isShared, disposer := w.disposer
                          owns := w.owns, refs := w.refs, looks := w.looks }
  let bodies := (w.functions.map fun s => s.everywhere false start .function).toArray
  let calls := bodies.map (Stmt.calls w.disposer)
  let uses := spread calls (bodies.map fun s => s.reads.filter w.isShared)
  let changes := spread calls (bodies.map fun s => s.makes.filter w.isShared)
  { start with
    uses := fun f x => (uses.getD f []).contains x
    changes := fun f x => (changes.getD f []).contains x }

/-- The program of the core language, when the check accepts it. -/
def accepted (w : Written n) : Option (Code n × Stmt n) := do
  let code := w.code
  let bodies ← (List.range w.functions.length).mapM fun f => do
    let source ← w.functions[f]?
    (resolve code .function source (.entry code f)).map Prod.fst
  let whole := { code with functions := bodies }
  let (main, _) ← resolve whole .top w.main .initial
  if accepts whole main then some (whole, main) else none

theorem written_is_safe (w : Written n) (code : Code n) (main : Stmt n)
    (fine : accepted w = some (code, main)) (steps : Nat) (answers : List Bool) :
    runProgram code steps main answers ≠ .error ∧
    ∀ exit m rest, runProgram code steps main answers = .done exit m rest →
      ∀ block, m.alive block = false := by
  have checked : accepts code main = true := by
    simp only [accepted, Option.bind_eq_bind, Option.bind_eq_some_iff] at fine
    obtain ⟨bodies, _, ⟨other, ways⟩, _, fine⟩ := fine
    split at fine
    · simp only [Option.some.injEq, Prod.mk.injEq] at fine
      obtain ⟨rfl, rfl⟩ := fine
      assumption
    · simp at fine
  exact accepted_is_safe code main checked steps answers

end Tz
