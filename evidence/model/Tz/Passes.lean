import Tz.Meaning

/-!
A loop is never refused because the passes ran out: each pass that does not settle adds a
fact, and there are fewer facts than passes.
-/

namespace Tz

/-- Every yes-or-no question the facts answer. -/
def questions (n : Nat) : List (Facts n → Bool) :=
  (fun a => a.reached) :: (List.finRange n).flatMap fun x =>
    (fun a => a.empty x) :: (fun a => a.own x) :: (fun a => a.lost x) ::
      (List.finRange n).map fun y => fun a => a.look x y

def Facts.size (a : Facts n) : Nat :=
  (questions n).countP fun question => question a

theorem questions_length (n : Nat) : (questions n).length < enoughPasses n := by
  have each : ∀ xs : List (Fin n),
      (xs.flatMap fun x => (fun a : Facts n => a.empty x) :: (fun a => a.own x) ::
        (fun a => a.lost x) :: (List.finRange n).map fun y => fun a => a.look x y).length =
      xs.length * (n + 3) := by
    intro xs
    induction xs with
    | nil => simp
    | cons x xs again => simp [again, Nat.add_mul]; omega
  simp only [questions, List.length_cons, each, List.length_finRange, enoughPasses]
  rw [Nat.mul_add, Nat.mul_comm n 3]
  omega

theorem count_grows {p q : α → Bool} : ∀ {xs : List α}, (∀ x ∈ xs, p x = true → q x = true) →
    (∃ x ∈ xs, q x = true ∧ p x = false) → xs.countP p < xs.countP q := by
  intro xs
  induction xs with
  | nil => intro _ found; simp at found
  | cons x xs again =>
    intro more found
    have rest : xs.countP p ≤ xs.countP q :=
      List.countP_mono_left fun y mem => more y (List.mem_cons_of_mem x mem)
    simp only [List.countP_cons]
    obtain ⟨y, mem, yes, no⟩ := found
    rcases List.mem_cons.mp mem with rfl | inRest
    · simp [yes, no]; omega
    · have := again (fun z mem => more z (List.mem_cons_of_mem x mem)) ⟨y, inRest, yes, no⟩
      have head := more x List.mem_cons_self
      cases first : p x <;> cases second : q x <;> simp_all <;> omega

theorem join_grows {start back : Facts n} (new : back.within start = false) :
    start.size < (start.join back).size := by
  apply count_grows
  · intro question mem yes
    simp only [questions, List.mem_cons, List.mem_flatMap, List.mem_finRange, List.mem_map,
      true_and] at mem
    rcases mem with rfl | ⟨x, rfl | rfl | rfl | ⟨y, rfl⟩⟩ <;> simp_all [Facts.join]
  · false_or_by_contra
    rename_i none
    have all : ∀ question ∈ questions n, question back = true → question start = true := by
      intro question mem yes
      cases known : question start with
      | true => rfl
      | false =>
        refine absurd ⟨question, mem, ?_, known⟩ none
        simp only [questions, List.mem_cons, List.mem_flatMap, List.mem_finRange, List.mem_map,
          true_and] at mem
        rcases mem with rfl | ⟨x, rfl | rfl | rfl | ⟨y, rfl⟩⟩ <;> simp_all [Facts.join]
    have within : back.within start = true := by
      simp only [questions, List.mem_cons, List.mem_flatMap, List.mem_finRange, List.mem_map,
        true_and] at all
      simp only [Facts.within, Bool.and_eq_true, List.all_eq_true, List.mem_finRange,
        forall_const, Bool.or_eq_true, Bool.not_eq_true']
      have implies : ∀ {p q : Bool}, (p = true → q = true) → p = false ∨ q = true := by
        intro p q h; cases p <;> simp_all
      refine ⟨implies (all _ (.inl rfl)), fun x => ⟨⟨⟨?_, ?_⟩, ?_⟩, fun y => ?_⟩⟩
      · exact implies (all (fun a => a.empty x) (.inr ⟨x, .inl rfl⟩))
      · exact implies (all (fun a => a.own x) (.inr ⟨x, .inr (.inl rfl)⟩))
      · exact implies (all (fun a => a.lost x) (.inr ⟨x, .inr (.inr (.inl rfl))⟩))
      · exact implies (all (fun a => a.look x y) (.inr ⟨x, .inr (.inr (.inr ⟨y, rfl⟩))⟩))
    simp [within] at new

theorem settled_reason {pass : Pass n} : ∀ {passes : Nat} {start : Facts n},
    (questions n).length < passes + start.size → settled pass passes start = none →
    ∃ head, Covers start head ∧ pass head = none := by
  intro passes
  induction passes with
  | zero =>
    intro start room _
    have : start.size ≤ (questions n).length := List.countP_le_length
    omega
  | succ passes again =>
    intro start room refused
    simp only [settled] at refused
    split at refused
    · exact ⟨start, ⟨id, fun _ => id, fun _ => id, fun _ _ => id, fun _ => id⟩, by assumption⟩
    · rename_i out back passed
      split at refused
      · simp at refused
      · rename_i more
        have grows := join_grows (start := start) (back := back) (by simpa using more)
        simp only [kept_eq] at refused
        obtain ⟨head, covers, none⟩ := again (by omega) refused
        have first := covers_join_left start back
        exact ⟨head, ⟨covers.reached ∘ first.reached, fun x => covers.empty x ∘ first.empty x,
          fun x => covers.own x ∘ first.own x, fun x y => covers.look x y ∘ first.look x y,
          fun x => covers.lost x ∘ first.lost x⟩, none⟩

/-- A refused loop has a pass that is refused by itself: the limit on passes never is the
reason. -/
theorem loop_refused_for_a_reason {code : Code n} {body step : Stmt n} {a : Facts n}
    (refused : check code (.loop body step) a = none) :
    ∃ head, Covers a head ∧ passOver code body step head = none := by
  rw [check_loop, Option.map_eq_none_iff] at refused
  have := questions_length n
  exact settled_reason (by omega) refused

end Tz
