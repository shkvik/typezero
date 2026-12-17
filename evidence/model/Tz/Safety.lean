import Tz.Calls

/-!
The claim of the model: a program that the check accepts never touches freed memory, never
frees a block twice, never uses an empty variable, and leaves no block behind. It holds for
programs of any length with any number of variables, constants and functions, for every way
the conditions go, for any number of loop passes and for any depth of calls.
-/

namespace Tz

/-- The outcome is not a memory error, and the facts at that way out are true. -/
def Outcome.Good (kept : Nat → Prop) (ways : Ways n) : Outcome n → Prop
  | .error => False
  | .unfinished => True
  | .done .normal m _ => Fits kept ways.normal m
  | .done .stopped m _ => Fits kept ways.broken m
  | .done .continued m _ => Fits kept ways.continued m

/-- When the passes settle, there are facts at the start of the loop that cover the facts
before it and the facts that one more pass brings back. -/
theorem settled_covers {pass : Pass n} : ∀ {passes : Nat} {start out : Facts n},
    settled pass passes start = some out →
    ∃ head back, Covers start head ∧ pass head = some (out, back) ∧
      back.within head = true := by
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
          passed, stable⟩
      · obtain ⟨head, back', covers, passed', stable⟩ := again h
        refine ⟨head, back', ?_, passed', stable⟩
        have first := covers_join_left start back
        simp only [kept_eq] at covers
        exact ⟨covers.reached ∘ first.reached, fun x => covers.empty x ∘ first.empty x,
          fun x => covers.own x ∘ first.own x, fun x y => covers.look x y ∘ first.look x y,
          fun x => covers.lost x ∘ first.lost x⟩

/-- Facts that one more pass does not change settle at once. -/
theorem settled_at_once {code : Code n} {body step : Stmt n} {head out back : Facts n}
    (passed : passOver code body step head = some (out, back))
    (stable : back.within head = true) :
    check code (.loop body step) head = some { normal := out } := by
  rw [check_loop, enoughPasses, settled]
  simp [passed, stable]

/-- The check has looked at every body. -/
structure Code.Fine (code : Code n) : Prop where
  words : ∀ f, keeps code f (code.body f) = true
  bodies : ∀ f, ∃ ways, check code (code.body f) (.entry code f) = some ways

theorem fine_of_isFine {code : Code n} (fine : code.isFine = true) : code.Fine := by
  simp only [Code.isFine, List.all_eq_true, List.mem_range, Bool.and_eq_true,
    Option.isSome_iff_exists] at fine
  have beyond : ∀ f, ¬ f < code.functions.length → code.body f = .skip := by
    intro f out
    simp [Code.body, List.getElem?_eq_none (Nat.le_of_not_lt out)]
  constructor <;> intro f <;> by_cases inside : f < code.functions.length
  · exact (fine f inside).1
  · simp [beyond f inside, keeps]
  · exact (fine f inside).2
  · exact ⟨_, by rw [beyond f inside, check]⟩

/-- A call only adds facts. -/
theorem covers_called (a : Facts n) (code : Code n) (f : Nat) : Covers a (a.called code f) := by
  constructor <;> simp_all [Facts.called]

/-- What a call of `f` leaves is true, when the check allows the call here. -/
def Code.Calls (code : Code n) (steps : Nat) : Prop :=
  ∀ {kept : Nat → Prop} {a : Facts n} {ways : Ways n} {m : Memory n} (f : Nat)
    (answers : List Bool), check code (.call f) a = some ways → Fits kept a m →
    (run code steps (.call f) m answers).Good kept ways

/-- The value of `x` was freed: `before` is the memory with it, `after` without it. Either no
code runs, or it runs as a call, and the facts of the check are true in the end. -/
theorem disposed_good {code : Code n} {steps : Nat} (calls : code.Calls steps)
    {kept : Nat → Prop} {a b c : Facts n} {before after : Memory n} {x : Fin n}
    (fits : Fits kept a before) (left : Fits kept b after)
    (allowed : a.disposed b code x = some c) (answers : List Bool) :
    (before.disposed code x = none ∧ Fits kept c after) ∨
    ∃ f, before.disposed code x = some f ∧
      (run code steps (.call f) after answers).Good kept { normal := c } := by
  simp only [Facts.disposed] at allowed
  cases runs : code.disposer x with
  | none =>
    simp only [runs, Option.some.injEq] at allowed
    subst allowed
    refine .inl ⟨?_, left⟩
    simp only [Memory.disposed]
    split <;> simp [runs]
  | some f =>
    simp only [runs, fits.reached, Bool.true_and, kept_eq] at allowed
    cases held : before.value x with
    | own block =>
      have owner := fits.own x block held
      simp only [owner, ite_true] at allowed
      split at allowed
      · rename_i ready
        refine .inr ⟨f, by simp [Memory.disposed, held, runs], ?_⟩
        refine calls f answers ?_ left
        simp only [check, left.reached, ready, ite_true]
        simp_all
      · simp at allowed
    | empty | ref block =>
      refine .inl ⟨by simp [Memory.disposed, held], ?_⟩
      split at allowed
      · split at allowed <;> simp at allowed
        subst allowed
        exact left.covered (covers_called b code f)
      · simp at allowed
        subst allowed
        exact left

/-- The facts at the way out that `exit` names. -/
def Ways.at (ways : Ways n) : Exit → Facts n
  | .normal => ways.normal
  | .stopped => ways.broken
  | .continued => ways.continued

theorem good_done {kept : Nat → Prop} {ways : Ways n} {exit : Exit} {m : Memory n}
    {rest : List Bool} :
    (Outcome.done exit m rest).Good kept ways ↔ Fits kept (ways.at exit) m := by
  cases exit <;> rfl

/-- The code that runs at the end of a block does not change the way out of it. -/
theorem exit_kept {kept : Nat → Prop} {c : Facts n} {ways : Ways n} {outcome : Outcome n}
    (exit : Exit) (same : ways.at exit = c)
    (good : outcome.Good kept { normal := c }) :
    (match outcome with
      | .done _ last left => Outcome.done exit last left
      | other => other).Good kept ways := by
  cases outcome with
  | error => simp [Outcome.Good] at good
  | unfinished => simp [Outcome.Good]
  | done other last left =>
    cases other with
    | normal => simp only [good_done]; rw [same]; exact good
    | stopped => exact absurd good.reached (by simp [Facts.nowhere])
    | continued => exact absurd good.reached (by simp [Facts.nowhere])

theorem run_good {code : Code n} (fine : code.Fine) : ∀ (steps : Nat) (s : Stmt n)
    {kept : Nat → Prop} {a : Facts n} {ways : Ways n} {m : Memory n} (answers : List Bool),
    check code s a = some ways → Fits kept a m →
    (run code steps s m answers).Good kept ways := by
  intro steps
  induction steps with
  | zero => intro s kept a ways m answers _ _; simp [run, Outcome.Good]
  | succ steps again =>
    intro s kept a ways m answers accepted fits
    cases s with
    | skip =>
      simp only [check, Option.some.injEq] at accepted
      subst accepted; exact fits
    | stop =>
      simp only [check, Option.some.injEq] at accepted
      subst accepted; exact fits
    | again =>
      simp only [check, Option.some.injEq] at accepted
      subst accepted; exact fits
    | act s =>
      simp only [check, fits.reached, ite_true, Option.map_eq_some_iff, kept_eq] at accepted
      obtain ⟨c, passed, rfl⟩ := accepted
      simp only [Facts.acted] at passed
      split at passed
      · simp at passed
      · rename_i b acted
        obtain ⟨after, ran, good⟩ := act_fits s fits acted
        simp only [run, ran, Memory.after]
        split at passed
        · rename_i none
          simp only [Option.some.injEq] at passed
          subst passed
          simpa [none, Outcome.Good] using good
        · rename_i x target
          rcases disposed_good (fun f rest => again _ rest) fits good passed answers with
            ⟨quiet, left⟩ | ⟨f, runs, left⟩
          · simpa [target, quiet, Outcome.Good] using left
          · simpa [target, runs] using left
    | call f =>
      simp only [check, fits.reached, ite_true] at accepted
      split at accepted
      · rename_i ready
        simp only [Option.some.injEq, kept_eq] at accepted
        subst accepted
        obtain ⟨inner, checked⟩ := fine.bodies f
        have good := again _ answers checked (entered_fits fits ready)
        have near := run_near fine.words steps f _ (m.entered code) answers (fine.words f)
        simp only [run]
        cases ran : run code steps (code.body f) (m.entered code) answers with
        | error => simp [ran, Outcome.Good] at good
        | unfinished => simp [Outcome.Good]
        | done exit after rest =>
          rw [ran] at good near
          have left : ∃ b, Fits (code.waiting kept m) b after := by
            cases exit <;> exact ⟨_, good⟩
          obtain ⟨b, left⟩ := left
          obtain ⟨_, closed, closes, closedFits⟩ := close_fits code.locals left
          simpa [closes, Outcome.Good] using returned_fits fits near closes closedFits
      · simp at accepted
    | seq s t =>
      simp only [check] at accepted
      split at accepted
      · simp at accepted
      · rename_i one checkedOne
        split at accepted
        · simp at accepted
        · rename_i two checkedTwo
          simp only [Option.some.injEq, kept_eq] at accepted
          subst accepted
          have good := again s answers checkedOne fits
          simp only [run]
          cases ran : run code steps s m answers with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after rest =>
            rw [ran] at good
            cases exit with
            | normal =>
              have next := again t rest checkedTwo good
              simp only
              cases ranTwo : run code steps t after rest with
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
    | ite s t =>
      simp only [check] at accepted
      split at accepted
      · rename_i one two checkedOne checkedTwo
        simp only [Option.some.injEq, kept_eq] at accepted
        subst accepted
        match answers with
        | [] => simp [run, Outcome.Good]
        | true :: rest =>
          have good := again s rest checkedOne fits
          simp only [run]
          cases ran : run code steps s m rest with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after left =>
            rw [ran] at good
            cases exit <;> exact Fits.join_left good _
        | false :: rest =>
          have good := again t rest checkedTwo fits
          simp only [run]
          cases ran : run code steps t m rest with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after left =>
            rw [ran] at good
            cases exit <;> exact Fits.join_right good _
      · simp at accepted
    | scope x s =>
      simp only [check] at accepted
      split at accepted
      · simp at accepted
      · rename_i one checkedOne
        split at accepted
        · rename_i normal broken continued shutNormal shutBroken shutContinued
          simp only [Option.some.injEq] at accepted
          subst accepted
          obtain ⟨opened, opens, openedFits⟩ := left_fits fits x
          have good := again s answers checkedOne openedFits
          simp only [run, opens]
          cases ran : run code steps s opened answers with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after rest =>
            rw [ran] at good
            have shutting : ∀ {b c : Facts n}, Fits kept b after → b.shut code x = some c →
                ∃ closed, after.store x .empty = some closed ∧
                  ((after.disposed code x = none ∧ Fits kept c closed) ∨
                  ∃ f, after.disposed code x = some f ∧
                    (run code steps (.call f) closed rest).Good kept { normal := c }) := by
              intro b c inside shut
              obtain ⟨closed, closes, closedFits⟩ := left_fits inside x
              exact ⟨closed, closes,
                disposed_good (fun f rest => again _ rest) inside closedFits shut rest⟩
            cases exit
            case normal =>
              obtain ⟨closed, closes, ends⟩ := shutting good shutNormal
              rcases ends with ⟨quiet, left⟩ | ⟨f, runs, left⟩
              · simpa [closes, quiet, Outcome.Good] using left
              · simp only [closes, runs]
                exact exit_kept .normal rfl left
            case stopped =>
              obtain ⟨closed, closes, ends⟩ := shutting good shutBroken
              rcases ends with ⟨quiet, left⟩ | ⟨f, runs, left⟩
              · simpa [closes, quiet, Outcome.Good] using left
              · simp only [closes, runs]
                exact exit_kept .stopped rfl left
            case continued =>
              obtain ⟨closed, closes, ends⟩ := shutting good shutContinued
              rcases ends with ⟨quiet, left⟩ | ⟨f, runs, left⟩
              · simpa [closes, quiet, Outcome.Good] using left
              · simp only [closes, runs]
                exact exit_kept .continued rfl left
        · simp at accepted
    | loop body step =>
      rw [check_loop, Option.map_eq_some_iff] at accepted
      obtain ⟨out, settles, rfl⟩ := accepted
      obtain ⟨head, back, covers, passed, stable⟩ := settled_covers settles
      have whole := settled_at_once passed stable
      have headFits := fits.covered covers
      have backCovers := covers_of_within stable
      simp only [passOver] at passed
      split at passed
      · simp at passed
      · rename_i one checkedOne
        split at passed
        · simp at passed
        · rename_i two checkedTwo
          simp only [Option.some.injEq, Prod.mk.injEq, kept_eq] at passed checkedTwo
          obtain ⟨rfl, rfl⟩ := passed
          have good := again body answers checkedOne headFits
          simp only [run]
          cases ran : run code steps body m answers with
          | error => simp [ran, Outcome.Good] at good
          | unfinished => simp [Outcome.Good]
          | done exit after rest =>
            rw [ran] at good
            have onward : Fits kept (one.normal.join one.continued) after →
                (match run code steps step after rest with
                  | .done .stopped last left => Outcome.done .normal last left
                  | .done _ last left => run code steps (.loop body step) last left
                  | other => other).Good kept { normal := one.broken.join two.broken } := by
              intro joined
              have next := again step rest checkedTwo joined
              cases ranTwo : run code steps step after rest with
              | error => simp [ranTwo, Outcome.Good] at next
              | unfinished => simp [Outcome.Good]
              | done exit last left =>
                rw [ranTwo] at next
                cases exit with
                | stopped => exact Fits.join_right next _
                | normal =>
                  exact again _ left whole ((Fits.join_left next _).covered backCovers)
                | continued =>
                  exact again _ left whole ((Fits.join_right next _).covered backCovers)
            cases exit with
            | stopped => exact Fits.join_left good _
            | normal => exact onward (Fits.join_left good _)
            | continued => exact onward (Fits.join_right good _)

/-- **The main claim.** A program that the check accepts makes no memory error, and when it
ends, every block is freed. -/
theorem accepted_is_safe (code : Code n) (s : Stmt n) (accepted : accepts code s = true)
    (steps : Nat) (answers : List Bool) :
    runProgram code steps s answers ≠ .error ∧
    ∀ exit m rest, runProgram code steps s answers = .done exit m rest →
      ∀ block, m.alive block = false := by
  simp only [accepts, Bool.and_eq_true, Option.isSome_iff_exists] at accepted
  obtain ⟨fine, ways, checked⟩ := accepted
  have good := run_good (fine_of_isFine fine) steps s answers checked initial_fits
  simp only [runProgram]
  cases ran : run code steps s .initial answers with
  | error => simp [ran, Outcome.Good] at good
  | unfinished => simp
  | done exit m rest =>
    rw [ran] at good
    have fits : ∃ a, Fits (fun _ => False) a m := by cases exit <;> exact ⟨_, good⟩
    obtain ⟨a, fits⟩ := fits
    obtain ⟨b, closed, closes, closedFits⟩ := close_fits (List.finRange n) fits
    simp only [closes]
    refine ⟨by simp, ?_⟩
    intro exit' m' rest' same block
    simp only [Outcome.done.injEq] at same
    obtain ⟨_, rfl, _⟩ := same
    cases living : closed.alive block with
    | false => rfl
    | true =>
      rcases closedFits.held block living with none | ⟨x, owner⟩
      · exact none.elim
      · simp [close_value closes x] at owner

end Tz
