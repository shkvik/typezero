import Tz.Bounds.Check

/-!
The claim of the model: a program that the check accepts never reads outside of an array at
a read whose check was taken out of the code. It holds for any values of the variables and
lengths of the arrays at the start that fit the facts given to the check, for every way the
conditions go and for any number of passes of the loops.
-/

namespace Tz.Bounds

/-- The run did not go wrong, and where it ended the facts are true. -/
def Good (out : Facts) : Result → Prop
  | .broken => False
  | .unfinished => True
  | .done after => Sat after out

/-- A loop whose start facts come back after every pass is safe for one more step, when every
statement and the loop itself are safe for the steps before. -/
theorem loop_safe {steps : Nat}
    (all : ∀ (p : Stmt) (facts out : Facts) (s : State),
      check p facts = some out → Sat s facts → Good out (run steps p s))
    (loops : ∀ (test : Cond) (body : Stmt) (head back : Facts) (s : State),
      check body (head ++ test.whenTrue) = some back → provesAll back head = true →
      Sat s head → Good (head ++ test.whenFalse) (run steps (.loop test body) s))
    (test : Cond) (body : Stmt) (head back : Facts) (s : State)
    (checked : check body (head ++ test.whenTrue) = some back)
    (covers : provesAll back head = true) (known : Sat s head) :
    Good (head ++ test.whenFalse) (run (steps + 1) (.loop test body) s) := by
  simp only [run]
  cases went : test.eval s with
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    exact sat_append.mpr ⟨known, whenFalse_holds went⟩
  | true =>
    simp only [↓reduceIte]
    have inner := all body (head ++ test.whenTrue) back s checked
      (sat_append.mpr ⟨known, whenTrue_holds went⟩)
    cases ran : run steps body s with
    | broken => rw [ran] at inner; exact inner.elim
    | unfinished => trivial
    | done after =>
      rw [ran] at inner
      exact loops test body head back after checked covers (provesAll_sound inner covers)

/-- Both claims for a given number of steps: about every statement and about a loop alone. -/
theorem safe_steps : ∀ (steps : Nat),
    (∀ (p : Stmt) (facts out : Facts) (s : State),
      check p facts = some out → Sat s facts → Good out (run steps p s)) ∧
    (∀ (test : Cond) (body : Stmt) (head back : Facts) (s : State),
      check body (head ++ test.whenTrue) = some back → provesAll back head = true →
      Sat s head → Good (head ++ test.whenFalse) (run steps (.loop test body) s)) := by
  intro steps
  induction steps with
  | zero =>
    constructor
    · intro p facts out s _ _
      simp only [run]
      trivial
    · intro test body head back s _ _ _
      simp only [run]
      trivial
  | succ steps before =>
    obtain ⟨all, loops⟩ := before
    have next := loop_safe all loops
    refine ⟨?_, next⟩
    intro p facts out s checked known
    cases p with
    | set x value =>
      simp only [check, Option.some.injEq] at checked
      subst checked
      simp only [run]
      exact assigned_sat x value known
    | read a index bare =>
      simp only [check] at checked
      cases bare with
      | false =>
        simp only [Bool.false_and, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at checked
        subst checked
        simp only [run, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
        exact known
      | true =>
        cases proved : inside facts a index with
        | false => simp [proved] at checked
        | true =>
          simp only [proved, Bool.not_true, Bool.and_false, Bool.false_eq_true, ↓reduceIte,
            Option.some.injEq] at checked
          subst checked
          have really := inside_sound known proved
          simp only [run, really, Bool.not_true, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
          exact known
    | write a index bare =>
      simp only [check] at checked
      cases bare with
      | true =>
        cases proved : inside facts a index with
        | false => simp [proved] at checked
        | true =>
          simp only [proved, ↓reduceIte, Option.some.injEq] at checked
          subst checked
          have really := inside_sound known proved
          simp only [run, really, ↓reduceIte]
          exact known
      | false =>
        cases proved : within facts a index with
        | false => simp [proved] at checked
        | true =>
          simp only [proved, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at checked
          subst checked
          have range := within_sound known proved
          simp only [run]
          cases really : s.inside a index with
          | true =>
            simp only [↓reduceIte]
            refine forget_sat (step := 0) ?_ known
            intro u
            simp
          | false =>
            simp only [Bool.false_eq_true, ↓reduceIte]
            have outside : ¬(0 ≤ s.at index ∧ s.at index < (s.lengths a : Int)) := by
              simpa [State.inside] using really
            have last : s.at index = (s.lengths a : Int) := by omega
            simp only [last, ↓reduceIte]
            exact forget_sat (of_resize s a _) known
    | push a =>
      simp only [check, Option.some.injEq] at checked
      subst checked
      simp only [run]
      have moved := of_resize s a (s.lengths a + 1)
      have step : ((s.lengths a + 1 : Nat) : Int) - (s.lengths a : Int) = 1 := by omega
      rw [step] at moved
      exact shift_sat moved (sat_append.mpr ⟨known, natural_holds s _⟩)
    | pop a =>
      simp only [check, Option.some.injEq] at checked
      subst checked
      simp only [run]
      exact forget_sat (of_resize s a _) known
    | resize a length =>
      simp only [check, Option.some.injEq] at checked
      subst checked
      simp only [run]
      exact forget_sat (of_resize s a _) known
    | seq first second =>
      simp only [check] at checked
      cases one : check first facts with
      | none => simp [one] at checked
      | some between =>
        simp only [one] at checked
        have head := all first facts between s one known
        simp only [run]
        cases ran : run steps first s with
        | broken => rw [ran] at head; exact head.elim
        | unfinished => trivial
        | done after =>
          rw [ran] at head
          exact all second between out after checked head
    | branch test yes no =>
      simp only [check] at checked
      cases one : check yes (facts ++ test.whenTrue) with
      | none => simp [one] at checked
      | some first =>
        cases other : check no (facts ++ test.whenFalse) with
        | none => simp [one, other] at checked
        | some second =>
          simp only [one, other, Option.some.injEq] at checked
          subst checked
          simp only [run]
          cases went : test.eval s with
          | true =>
            simp only [↓reduceIte]
            have way := all yes (facts ++ test.whenTrue) first s one
              (sat_append.mpr ⟨known, whenTrue_holds went⟩)
            cases ran : run steps yes s with
            | broken => rw [ran] at way; exact way.elim
            | unfinished => trivial
            | done after =>
              rw [ran] at way
              exact join_sat (Or.inl way)
          | false =>
            simp only [Bool.false_eq_true, ↓reduceIte]
            have way := all no (facts ++ test.whenFalse) second s other
              (sat_append.mpr ⟨known, whenFalse_holds went⟩)
            cases ran : run steps no s with
            | broken => rw [ran] at way; exact way.elim
            | unfinished => trivial
            | done after =>
              rw [ran] at way
              exact join_sat (Or.inr way)
    | loop test body =>
      simp only [check] at checked
      generalize settle (fun start => check body (start ++ test.whenTrue)) (facts.length + 1)
        facts = head at checked
      cases pass : check body (head ++ test.whenTrue) with
      | none => simp [pass] at checked
      | some back =>
        simp only [pass] at checked
        cases fits : (provesAll facts head && provesAll back head) with
        | false => simp [fits] at checked
        | true =>
          simp only [fits, ↓reduceIte, Option.some.injEq] at checked
          subst checked
          simp only [Bool.and_eq_true] at fits
          exact next test body head back s pass fits.2 (provesAll_sound known fits.1)

/-- A program that the check accepts never reads outside of an array without a check, however
long it runs. Where it ends, the facts that the check gives are true. -/
theorem accepted_is_inside (p : Stmt) (facts out : Facts) (s : State) (steps : Nat)
    (checked : check p facts = some out) (known : Sat s facts) :
    Good out (run steps p s) :=
  (safe_steps steps).1 p facts out s checked known

/-- The same for a program that starts knowing nothing. -/
theorem program_is_inside (p : Stmt) (out : Facts) (s : State) (steps : Nat)
    (checked : check p [] = some out) : run steps p s ≠ .broken := by
  intro wrong
  have good := accepted_is_inside p [] out s steps checked (sat_nil s)
  rw [wrong] at good
  exact good

end Tz.Bounds
