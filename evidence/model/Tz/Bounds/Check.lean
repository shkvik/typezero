import Tz.Bounds.Language

/-!
The check: which facts are known after each statement, and whether every read without a check
has a proved index.

A fact is forgotten when what it speaks about may have changed. A step by a constant, `x = x + k`
or `push`, moves the facts instead of dropping them. At an `if` the facts of both ways that
each way proves stay. At a loop the facts at its start are those that hold before it and come
back after one more pass.
-/

namespace Tz.Bounds

def Edge.mentions (e : Edge) (t : Term) : Bool :=
  decide (0 < t.uses e.upper) || decide (0 < t.uses e.lower)

/-- Drops every fact about a term whose worth may have changed. -/
def forget (facts : Facts) (t : Term) : Facts :=
  facts.filter fun e => !e.mentions t

/-- The fact after the term grew by `step`. -/
def Edge.shifted (e : Edge) (t : Term) (step : Int) : Edge :=
  { e with room := e.room + ((t.uses e.upper : Int) - (t.uses e.lower : Int)) * step }

/-- The facts after the term grew by `step`. -/
def shift (facts : Facts) (t : Term) (step : Int) : Facts :=
  facts.map fun e => e.shifted t step

/-- `upper - lower >= room` for two expressions. -/
def bound (upper lower : Linear) (room : Int) : Edge :=
  ⟨upper.term, lower.term, room - upper.offset + lower.offset⟩

theorem bound_holds (s : State) (upper lower : Linear) (room : Int) :
    (bound upper lower room).Holds s ↔ s.at upper - s.at lower ≥ room := by
  simp only [bound, Edge.Holds, State.at]
  constructor <;> intro held <;> omega

/-- The two expressions are worth the same. -/
def equal (first second : Linear) : Facts :=
  [bound first second 0, bound second first 0]

theorem equal_holds {s : State} {first second : Linear} (same : s.at first = s.at second) :
    Sat s (equal first second) := by
  intro e inside
  simp only [equal, List.mem_cons, List.mem_nil_iff, or_false] at inside
  cases inside with
  | inl one => subst one; exact (bound_holds s first second 0).mpr (by omega)
  | inr other => subst other; exact (bound_holds s second first 0).mpr (by omega)

/-- What is known on the way where the condition is true. -/
def Cond.whenTrue : Cond → Facts
  | .less small large => [bound large small 1]
  | .most small large => [bound large small 0]
  | .same first second => equal first second

/-- What is known on the way where the condition is false. -/
def Cond.whenFalse : Cond → Facts
  | .less small large => [bound small large 0]
  | .most small large => [bound small large 1]
  | .same _ _ => []

theorem whenTrue_holds {s : State} {test : Cond} (went : test.eval s = true) :
    Sat s test.whenTrue := by
  cases test with
  | less small large =>
    simp only [Cond.eval, decide_eq_true_eq] at went
    intro e inside
    simp only [Cond.whenTrue, List.mem_singleton] at inside
    subst inside
    exact (bound_holds s large small 1).mpr (by omega)
  | most small large =>
    simp only [Cond.eval, decide_eq_true_eq] at went
    intro e inside
    simp only [Cond.whenTrue, List.mem_singleton] at inside
    subst inside
    exact (bound_holds s large small 0).mpr (by omega)
  | same first second =>
    simp only [Cond.eval, decide_eq_true_eq] at went
    exact equal_holds went

theorem whenFalse_holds {s : State} {test : Cond} (went : test.eval s = false) :
    Sat s test.whenFalse := by
  cases test with
  | less small large =>
    simp only [Cond.eval, decide_eq_false_iff_not] at went
    intro e inside
    simp only [Cond.whenFalse, List.mem_singleton] at inside
    subst inside
    exact (bound_holds s small large 0).mpr (by omega)
  | most small large =>
    simp only [Cond.eval, decide_eq_false_iff_not] at went
    intro e inside
    simp only [Cond.whenFalse, List.mem_singleton] at inside
    subst inside
    exact (bound_holds s small large 1).mpr (by omega)
  | same first second => exact sat_nil s

/-- Facts that do not name the changed term stay true. -/
theorem forget_sat {s after : State} {t : Term} {step : Int} {facts : Facts}
    (moved : ∀ u, after.of u = s.of u + (t.uses u : Int) * step) (all : Sat s facts) :
    Sat after (forget facts t) := by
  intro e inside
  simp only [forget, List.mem_filter, Edge.mentions, Bool.not_eq_true', Bool.or_eq_false_iff,
    decide_eq_false_iff_not, Nat.not_lt, Nat.le_zero_eq] at inside
  obtain ⟨known, upper, lower⟩ := inside
  have held := all e known
  simp only [Edge.Holds] at held ⊢
  rw [moved e.upper, moved e.lower, upper, lower]
  simp only [Int.natCast_zero, Int.zero_mul, Int.add_zero]
  exact held

/-- Moved facts are true after the term grew by the step. -/
theorem shift_sat {s after : State} {t : Term} {step : Int} {facts : Facts}
    (moved : ∀ u, after.of u = s.of u + (t.uses u : Int) * step) (all : Sat s facts) :
    Sat after (shift facts t step) := by
  intro e inside
  simp only [shift, List.mem_map] at inside
  obtain ⟨source, known, made⟩ := inside
  subst made
  have held := all source known
  simp only [Edge.Holds] at held
  simp only [Edge.Holds, Edge.shifted, moved source.upper, moved source.lower, Int.sub_mul]
  omega

/-- The facts after `x = value;`. -/
def assigned (facts : Facts) (x : Nat) (value : Linear) : Facts :=
  if value.term = .value x then shift facts (.value x) value.offset
  else if (Term.value x).uses value.term = 0 then
    equal ⟨.value x, 0⟩ value ++ forget facts (.value x)
  else forget facts (.value x)

theorem assigned_sat {s : State} {facts : Facts} (x : Nat) (value : Linear)
    (all : Sat s facts) : Sat (s.set x (s.at value)) (assigned facts x value) := by
  have moved := of_set s x (s.at value)
  have own : (s.set x (s.at value)).of (.value x) = s.at value := by
    simp [State.of, State.set]
  unfold assigned
  by_cases self : value.term = .value x
  · simp only [self, ↓reduceIte]
    have step : s.at value - s.values x = value.offset := by
      simp only [State.at, self, State.of]
      omega
    rw [step] at moved
    exact shift_sat moved all
  · simp only [self, ↓reduceIte]
    by_cases free : (Term.value x).uses value.term = 0
    · simp only [free, ↓reduceIte]
      refine sat_append.mpr ⟨equal_holds ?_, forget_sat moved all⟩
      have kept := moved value.term
      simp only [free, Int.natCast_zero, Int.zero_mul, Int.add_zero] at kept
      simp only [State.at] at kept own ⊢
      rw [own, kept]
      omega
    · simp only [free, ↓reduceIte]
      exact forget_sat moved all

/-- The index is proved to be inside the array. -/
def inside (facts : Facts) (a : Nat) (index : Linear) : Bool :=
  proves facts (bound index ⟨.zero, 0⟩ 0) && proves facts (bound ⟨.length a, 0⟩ index 1)

theorem inside_sound {s : State} {facts : Facts} {a : Nat} {index : Linear}
    (all : Sat s facts) (proved : inside facts a index = true) :
    s.inside a index = true := by
  simp only [inside, Bool.and_eq_true] at proved
  have low := (bound_holds s index ⟨.zero, 0⟩ 0).mp (proves_sound all proved.1)
  have high := (bound_holds s ⟨.length a, 0⟩ index 1).mp (proves_sound all proved.2)
  have zero : s.at ⟨.zero, 0⟩ = 0 := by simp [State.at, State.of]
  have length : s.at ⟨.length a, 0⟩ = (s.lengths a : Int) := by simp [State.at, State.of]
  rw [zero] at low
  rw [length] at high
  have both : 0 ≤ s.at index ∧ s.at index < (s.lengths a : Int) := by
    constructor <;> omega
  simpa [State.inside] using both

/-- The index is proved to be inside the array or right at its end. -/
def within (facts : Facts) (a : Nat) (index : Linear) : Bool :=
  proves facts (bound index ⟨.zero, 0⟩ 0) && proves facts (bound ⟨.length a, 0⟩ index 0)

theorem within_sound {s : State} {facts : Facts} {a : Nat} {index : Linear}
    (all : Sat s facts) (proved : within facts a index = true) :
    0 ≤ s.at index ∧ s.at index ≤ (s.lengths a : Int) := by
  simp only [within, Bool.and_eq_true] at proved
  have low := (bound_holds s index ⟨.zero, 0⟩ 0).mp (proves_sound all proved.1)
  have high := (bound_holds s ⟨.length a, 0⟩ index 0).mp (proves_sound all proved.2)
  have zero : s.at ⟨.zero, 0⟩ = 0 := by simp [State.at, State.of]
  have length : s.at ⟨.length a, 0⟩ = (s.lengths a : Int) := by simp [State.at, State.of]
  rw [zero] at low
  rw [length] at high
  constructor <;> omega

/-- What both ways of an `if` agree on. -/
def join (first second : Facts) : Facts :=
  first.filter (proves second)

theorem join_sat {s : State} {first second : Facts}
    (either : Sat s first ∨ Sat s second) : Sat s (join first second) := by
  intro e inside
  simp only [join, List.mem_filter] at inside
  cases either with
  | inl one => exact one e inside.1
  | inr other => exact proves_sound other inside.2

/-- Drops the facts at the start of a loop that a pass does not bring back, until none is
dropped. The result is checked once more where it is used, so nothing rests on this search. -/
def settle (pass : Facts → Option Facts) : Nat → Facts → Facts
  | 0, head => head
  | tries + 1, head =>
    match pass head with
    | none => head
    | some back =>
      let kept := head.filter (proves back)
      if kept.length = head.length then head else settle pass tries kept

/-- The facts after the statement, or nothing when a read without a check is not proved. -/
def check : Stmt → Facts → Option Facts
  | .set x value, facts => some (assigned facts x value)
  | .read a index bare, facts =>
    if bare && !inside facts a index then none else some facts
  | .write a index bare, facts =>
    if bare then
      if inside facts a index then some facts else none
    else if within facts a index then some (forget facts (.length a))
    else none
  | .push a, facts => some (shift (facts ++ natural (.length a)) (.length a) 1)
  | .pop a, facts => some (forget facts (.length a))
  | .resize a _, facts => some (forget facts (.length a))
  | .seq first second, facts =>
    match check first facts with
    | some between => check second between
    | none => none
  | .branch test yes no, facts =>
    match check yes (facts ++ test.whenTrue), check no (facts ++ test.whenFalse) with
    | some one, some other => some (join one other)
    | _, _ => none
  | .loop test body, facts =>
    let head := settle (fun start => check body (start ++ test.whenTrue)) (facts.length + 1) facts
    match check body (head ++ test.whenTrue) with
    | some back =>
      if provesAll facts head && provesAll back head then some (head ++ test.whenFalse)
      else none
    | none => none

end Tz.Bounds
