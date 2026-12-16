import Tz.Steps

/-!
The claim of the model: a program that the check accepts never touches freed memory, never
frees a block twice, never uses an empty variable, and leaves no block behind. It holds for
programs of any length with any number of variables, for every way the conditions go and
for any number of loop passes.
-/

namespace Tz

/-- The outcome is not a memory error, and the facts at that way out are true. -/
def Outcome.Good (ways : Ways n) : Outcome n → Prop
  | .error => False
  | .unfinished => True
  | .done .normal m _ => Fits ways.normal m
  | .done .stopped m _ => Fits ways.broken m
  | .done .continued m _ => Fits ways.continued m

/-- When the passes settle, there are facts at the start of the loop that cover the facts
before it and the facts that one more pass brings back. -/
theorem settled_covers {pass : Pass n} : ∀ {passes : Nat} {start out : Facts n},
    settled pass passes start = some out →
    ∃ head back, Covers start head ∧ pass head = some (out, back) ∧ Covers back head := by
  intro passes
  induction passes with
  | zero => intro start out h; simp [settled] at h
  | succ passes again =>
    intro start out h
    simp only [settled] at h
    split at h
    · simp at h
    · rename_i last back passed
      split at h
      · rename_i stable
        simp only [Option.some.injEq] at h
        subst h
        exact ⟨start, back, ⟨id, fun _ => id, fun _ => id, fun _ _ => id, fun _ => id⟩,
          passed, covers_of_within stable⟩
      · obtain ⟨head, back', covers, passed', stable⟩ := again h
        refine ⟨head, back', ?_, passed', stable⟩
        have first := covers_join_left start back
        simp only [kept_eq] at covers
        exact ⟨covers.reached ∘ first.reached, fun x => covers.empty x ∘ first.empty x,
          fun x => covers.own x ∘ first.own x, fun x y => covers.look x y ∘ first.look x y,
          fun x => covers.lost x ∘ first.lost x⟩

theorem run_good (s : Stmt n) : ∀ {a : Facts n} {ways : Ways n}, check s a = some ways →
    ∀ (steps : Nat) {m : Memory n} (answers : List Bool), Fits a m →
    (run steps s m answers).Good ways := by
  induction s with
  | skip =>
    intro a ways accepted steps m answers fits
    cases steps <;> simp_all [check, run, Outcome.Good]
    subst accepted; exact fits
  | stop =>
    intro a ways accepted steps m answers fits
    cases steps <;> simp_all [check, run, Outcome.Good]
    subst accepted; exact fits
  | again =>
    intro a ways accepted steps m answers fits
    cases steps <;> simp_all [check, run, Outcome.Good]
    subst accepted; exact fits
  | act s =>
    intro a ways accepted steps m answers fits
    cases steps with
    | zero => simp [run, Outcome.Good]
    | succ steps =>
      simp only [check, fits.reached, ite_true, Option.map_eq_some_iff, kept_eq] at accepted
      obtain ⟨b, passed, rfl⟩ := accepted
      obtain ⟨after, ran, good⟩ := act_fits s fits passed
      simpa [run, ran, Outcome.Good] using good
  | seq s t first second =>
    intro a ways accepted steps m answers fits
    cases steps with
    | zero => simp [run, Outcome.Good]
    | succ steps =>
      simp only [check] at accepted
      split at accepted
      · simp at accepted
      · rename_i one checkedOne
        split at accepted
        · simp at accepted
        · rename_i two checkedTwo
          simp only [Option.some.injEq, kept_eq] at accepted
          subst accepted
          have good := first checkedOne steps answers fits
          simp only [run]
          cases ran : run steps s m answers with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after rest =>
            rw [ran] at good
            cases exit with
            | normal =>
              have next := second checkedTwo steps rest good
              simp only
              cases ranTwo : run steps t after rest with
              | error => simp [ranTwo, Outcome.Good] at next
              | unfinished => simp [Outcome.Good]
              | done exit last left =>
                rw [ranTwo] at next
                cases exit with
                | normal => exact next
                | stopped => exact next.join_right _
                | continued => exact next.join_right _
            | stopped => exact Fits.join_left good _
            | continued => exact Fits.join_left good _
  | ite s t first second =>
    intro a ways accepted steps m answers fits
    cases steps with
    | zero => simp [run, Outcome.Good]
    | succ steps =>
      simp only [check] at accepted
      split at accepted
      · rename_i one two checkedOne checkedTwo
        simp only [Option.some.injEq, kept_eq] at accepted
        subst accepted
        match answers with
        | [] => simp [run, Outcome.Good]
        | true :: rest =>
          have good := first checkedOne steps rest fits
          simp only [run]
          cases ran : run steps s m rest with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after left =>
            rw [ran] at good
            cases exit <;> exact Fits.join_left good _
        | false :: rest =>
          have good := second checkedTwo steps rest fits
          simp only [run]
          cases ran : run steps t m rest with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after left =>
            rw [ran] at good
            cases exit <;> exact Fits.join_right good _
      · simp at accepted
  | scope x s inner =>
    intro a ways accepted steps m answers fits
    cases steps with
    | zero => simp [run, Outcome.Good]
    | succ steps =>
      simp only [check] at accepted
      split at accepted
      · simp at accepted
      · rename_i one checkedOne
        simp only [Option.some.injEq] at accepted
        subst accepted
        obtain ⟨opened, opens, openedFits⟩ := left_fits fits x
        have good := inner checkedOne steps answers openedFits
        simp only [run, opens]
        cases ran : run steps s opened answers with
        | error => simp [ran, Outcome.Good] at good
        | unfinished => simp [Outcome.Good]
        | done exit after rest =>
          rw [ran] at good
          cases exit
          all_goals
            obtain ⟨closed, closes, closedFits⟩ := left_fits good x
            simpa [closes, Outcome.Good] using closedFits
  | loop body step bodyGood stepGood =>
    intro a ways accepted steps m answers fits
    simp only [check, Option.map_eq_some_iff] at accepted
    obtain ⟨out, settles, rfl⟩ := accepted
    obtain ⟨head, back, covers, passed, stable⟩ := settled_covers settles
    split at passed
    · simp at passed
    · rename_i one checkedOne
      split at passed
      · simp at passed
      · rename_i two checkedTwo
        simp only [Option.some.injEq, Prod.mk.injEq, kept_eq] at passed checkedTwo
        obtain ⟨rfl, rfl⟩ := passed
        have turns : ∀ (steps : Nat) {m : Memory n} (answers : List Bool), Fits head m →
            (run steps (.loop body step) m answers).Good
              { normal := one.broken.join two.broken } := by
          intro steps
          induction steps with
          | zero => intro m answers _; simp [run, Outcome.Good]
          | succ steps again =>
            intro m answers fits
            have good := bodyGood checkedOne steps answers fits
            simp only [run]
            cases ran : run steps body m answers with
            | error => simp [ran, Outcome.Good] at good
            | unfinished => simp [Outcome.Good]
            | done exit after rest =>
              rw [ran] at good
              have onward : Fits (one.normal.join one.continued) after →
                  (match run steps step after rest with
                    | .done .stopped last left => Outcome.done .normal last left
                    | .done _ last left => run steps (.loop body step) last left
                    | other => other).Good { normal := one.broken.join two.broken } := by
                intro joined
                have next := stepGood checkedTwo steps rest joined
                cases ranTwo : run steps step after rest with
                | error => simp [ranTwo, Outcome.Good] at next
                | unfinished => simp [Outcome.Good]
                | done exit last left =>
                  rw [ranTwo] at next
                  cases exit with
                  | stopped => exact Fits.join_right next _
                  | normal => exact again left ((Fits.join_left next _).covered stable)
                  | continued => exact again left ((Fits.join_right next _).covered stable)
              cases exit with
              | stopped => exact Fits.join_left good _
              | normal => exact onward (Fits.join_left good _)
              | continued => exact onward (Fits.join_right good _)
        exact turns steps answers (fits.covered covers)

/-- Freeing the variables one by one is safe, and what is freed stays freed. -/
theorem close_fits : ∀ (xs : List (Fin n)) {a : Facts n} {m : Memory n}, Fits a m →
    ∃ b closed, m.close xs = some closed ∧ Fits b closed ∧
      (∀ x, m.value x = .empty → closed.value x = .empty) ∧
      ∀ x ∈ xs, closed.value x = .empty := by
  intro xs
  induction xs with
  | nil => intro a m fits; exact ⟨a, m, rfl, fits, fun _ h => h, by simp⟩
  | cons x rest again =>
    intro a m fits
    obtain ⟨after, stores, afterFits⟩ := left_fits fits x
    obtain ⟨b, closed, closes, closedFits, stays, done⟩ := again afterFits
    have emptied : ∀ z, z = x ∨ m.value z = .empty → after.value z = .empty := by
      intro z which
      simp only [Memory.store, Option.map_eq_some_iff] at stores
      obtain ⟨freed, frees, rfl⟩ := stores
      have same : freed.value = m.value := by
        simp only [Memory.drop, Memory.free] at frees
        split at frees
        · split at frees <;> simp at frees
          rw [← frees]
        · simp at frees; rw [← frees]
      simp only [Memory.put, same]
      grind
    refine ⟨b, closed, by simp [Memory.close, stores, closes], closedFits, ?_, ?_⟩
    · intro z held
      exact stays z (emptied z (.inr held))
    · intro z mem
      rcases List.mem_cons.mp mem with rfl | inRest
      · exact stays z (emptied z (.inl rfl))
      · exact done z inRest

/-- **The main claim.** A program that the check accepts makes no memory error, and when it
ends, every block is freed. -/
theorem accepted_is_safe (s : Stmt n) (accepted : accepts s = true) (steps : Nat)
    (answers : List Bool) :
    runProgram steps s answers ≠ .error ∧
    ∀ exit m rest, runProgram steps s answers = .done exit m rest →
      ∀ block, m.alive block = false := by
  simp only [accepts, Option.isSome_iff_exists] at accepted
  obtain ⟨ways, checked⟩ := accepted
  have good := run_good s checked steps answers initial_fits
  simp only [runProgram]
  cases ran : run steps s .initial answers with
  | error => simp [ran, Outcome.Good] at good
  | unfinished => simp
  | done exit m rest =>
    rw [ran] at good
    have fits : ∃ a, Fits a m := by cases exit <;> exact ⟨_, good⟩
    obtain ⟨a, fits⟩ := fits
    obtain ⟨b, closed, closes, closedFits, _, done⟩ := close_fits (List.finRange n) fits
    simp only [closes]
    refine ⟨by simp, ?_⟩
    intro exit' m' rest' same block
    simp only [Outcome.done.injEq] at same
    obtain ⟨_, rfl, _⟩ := same
    cases living : closed.alive block with
    | false => rfl
    | true =>
      obtain ⟨x, owner⟩ := closedFits.held block living
      simp [done x (List.mem_finRange x)] at owner

end Tz
