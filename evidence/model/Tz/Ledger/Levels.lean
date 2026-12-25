import Tz.Ledger.Frames

/-!
When the classes have levels.

`shared_is_empty` and `framed_is_empty` say that nothing is left at the end when the
classes have levels and the program keeps to them: what goes into a block that changes is
of a lower class, and what a fixed block is made of is of a class that is not higher. This
file says when such levels are there, by the classes alone.

The classes are drawn as arrows: an arrow goes from a class to a class its blocks may
hold. An arrow is loose when the block may come to hold the other one after it was made:
the block is the content of a `Shared`, or a list that is still being filled. A round is a
way along the arrows from a class back to itself.

The claims:

* `levels_exist`: when no round passes a loose arrow, the classes have levels. The level
  of a class is the number of loose arrows that are reached from it;
* `levels_need`: when the classes have levels, no round passes a loose arrow;
* `drawn_is_empty`, `framed_drawn_is_empty`: a program that holds only what the arrows
  say, and whose arrows have no round through a loose one, leaves no block alive when its
  last holder has let go.

So a compiler that draws the arrows from the types, and finds no round through a `Shared`,
may promise that nothing is left.
-/

namespace Tz.Ledger.Shares

variable {τ : Type} [DecidableEq τ]

/-- An arrow of the classes: a block of the class `top` may hold a block of the class
`under`. `loose`: it may come to hold it after it was made. -/
structure Arrow where
  top : Nat
  under : Nat
  loose : Bool
  deriving DecidableEq, Repr

/-- A class is reached from another one along the arrows. -/
inductive Reach (arrows : List Arrow) : Nat → Nat → Prop where
  | here (a : Nat) : Reach arrows a a
  | step {a : Nat} {arrow : Arrow} (first : Reach arrows a arrow.top) (among : arrow ∈ arrows) :
    Reach arrows a arrow.under

/-- The way goes on from where an arrow leads: it starts where the arrow starts. -/
theorem Reach.before {arrows : List Arrow} {arrow : Arrow} (among : arrow ∈ arrows) {c : Nat}
    (way : Reach arrows arrow.under c) : Reach arrows arrow.top c := by
  induction way with
  | here => exact .step (.here _) among
  | step _ inside further => exact .step further inside

/-- The levels fit the arrows: a class stands no higher than a class that may hold it, and
lower when the arrow is loose. -/
def leveled (arrows : List Arrow) (level : Nat → Nat) : Bool :=
  arrows.all fun arrow =>
    decide (level arrow.under ≤ level arrow.top) &&
      (!arrow.loose || decide (level arrow.under < level arrow.top))

/-- No round passes a loose arrow: from where a loose arrow leads, the class it starts at
is not reached. -/
def NoRound (arrows : List Arrow) : Prop :=
  ∀ arrow ∈ arrows, arrow.loose = true → ¬Reach arrows arrow.under arrow.top

theorem leveled_arrow {arrows : List Arrow} {level : Nat → Nat}
    (fits : leveled arrows level = true) {arrow : Arrow} (among : arrow ∈ arrows) :
    level arrow.under ≤ level arrow.top ∧
      (arrow.loose = true → level arrow.under < level arrow.top) := by
  have one := List.all_eq_true.mp fits arrow among
  simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq] at one
  refine ⟨one.1, ?_⟩
  intro loose
  rcases one.2 with tight | lower
  · rw [loose] at tight
    cases tight
  · exact lower

/-- Along the arrows the levels do not go up. -/
theorem Reach.down {arrows : List Arrow} {level : Nat → Nat}
    (fits : leveled arrows level = true) {a c : Nat} (way : Reach arrows a c) :
    level c ≤ level a := by
  induction way with
  | here => exact Nat.le_refl _
  | step _ among further => exact Nat.le_trans (leveled_arrow fits among).1 further

/-- The claim one way: when the classes have levels, no round passes a loose arrow. -/
theorem levels_need (arrows : List Arrow) (level : Nat → Nat)
    (fits : leveled arrows level = true) : NoRound arrows := by
  intro arrow among loose back
  have lower := (leveled_arrow fits among).2 loose
  have higher := back.down fits
  omega

/-- Fewer are counted by a test that fewer pass. -/
theorem countP_le {α : Type} (p q : α → Bool) :
    ∀ (l : List α), (∀ x ∈ l, p x = true → q x = true) → l.countP p ≤ l.countP q
  | [], _ => Nat.le_refl _
  | x :: rest, more => by
    have further := countP_le p q rest (fun y among => more y (List.mem_cons_of_mem _ among))
    have first := more x (by simp)
    simp only [List.countP_cons]
    cases at_p : p x with
    | false =>
      cases q x <;> simp <;> omega
    | true =>
      simp [first at_p]
      exact further

/-- And one less, when something passes the one test and not the other. -/
theorem countP_lt {α : Type} (p q : α → Bool) :
    ∀ (l : List α), (∀ x ∈ l, p x = true → q x = true) →
      (∃ x ∈ l, q x = true ∧ p x = false) → l.countP p < l.countP q
  | [], _, ⟨_, among, _⟩ => by simp at among
  | x :: rest, more, ⟨y, among, passes, fails⟩ => by
    have rest_more : ∀ z ∈ rest, p z = true → q z = true :=
      fun z inside => more z (List.mem_cons_of_mem _ inside)
    have weak := countP_le p q rest rest_more
    simp only [List.countP_cons]
    rcases List.mem_cons.mp among with first | later
    · subst first
      simp [passes, fails]
      omega
    · have strict := countP_lt p q rest rest_more ⟨y, later, passes, fails⟩
      cases at_p : p x with
      | false =>
        cases q x <;> simp <;> omega
      | true =>
        simp [more x (by simp) at_p]
        exact strict

/-- The claim the other way: when no round passes a loose arrow, the classes have levels.
The level of a class is the number of loose arrows that start at a class reached from it.
An arrow reaches all that its end reaches; and a loose arrow is itself counted at its
start and not at its end, or a round would pass it. -/
theorem levels_exist (arrows : List Arrow) (open_ways : NoRound arrows) :
    ∃ level : Nat → Nat, leveled arrows level = true := by
  classical
  let counted : Nat → Arrow → Bool := fun a arrow => arrow.loose && decide (Reach arrows a arrow.top)
  refine ⟨fun a => arrows.countP (counted a), ?_⟩
  apply List.all_eq_true.mpr
  intro arrow among
  have wider : ∀ x ∈ arrows, counted arrow.under x = true → counted arrow.top x = true := by
    intro x _ passes
    simp only [counted, Bool.and_eq_true, decide_eq_true_eq] at passes ⊢
    exact ⟨passes.1, Reach.before among passes.2⟩
  have weak := countP_le (counted arrow.under) (counted arrow.top) arrows wider
  simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq]
  refine ⟨weak, ?_⟩
  cases loose : arrow.loose with
  | false => exact .inl rfl
  | true =>
    right
    apply countP_lt (counted arrow.under) (counted arrow.top) arrows wider
    refine ⟨arrow, among, ?_, ?_⟩
    · simp only [counted, loose, Bool.true_and, decide_eq_true_eq]
      exact .here _
    · simp only [counted, loose, Bool.true_and, decide_eq_false_iff_not]
      exact open_ways arrow among loose

/-! A program that holds only what the arrows say. -/

/-- An arrow says that a block of the one class may hold a block of the other: when it is
made, or, by a loose arrow, later too. -/
def Arrow.lets (arrow : Arrow) (top under : Nat) (later : Bool) : Bool :=
  arrow.top == top && arrow.under == under && (arrow.loose || !later)

/-- The event keeps to the arrows: a block is made of what an arrow of its class says, a
loose one when the block is not fixed; and what is put into a block is what a loose arrow
of its class says. The class of each is known. -/
def drawn (arrows : List Arrow) (k : Known τ) : Event τ → Bool
  | .make _ tag kids =>
    kids.all fun c =>
      match k.kind c with
      | .known g => arrows.any fun arrow => arrow.lets tag.cls g.cls (tag.state != .fixed)
      | _ => false
  | .put r c =>
    match k.kindOf r with
    | some (.known g) =>
      match k.kind c with
      | .known inner => arrows.any fun arrow => arrow.lets g.cls inner.cls true
      | _ => false
    | _ => false
  | _ => true

def drawnAll (arrows : List Arrow) (k : Known τ) : List (Event τ) → Bool
  | [] => true
  | event :: rest =>
    drawn arrows k event &&
      match allowed k event with
      | some after => drawnAll arrows after rest
      | none => false

/-- An arrow that lets a block hold another: the levels of the two classes fit. -/
theorem lets_levels {arrows : List Arrow} {level : Nat → Nat}
    (fits : leveled arrows level = true) {top under : Nat} {later : Bool}
    (some_arrow : (arrows.any fun arrow => arrow.lets top under later) = true) :
    level under ≤ level top ∧ (later = true → level under < level top) := by
  obtain ⟨arrow, among, says⟩ := List.any_eq_true.mp some_arrow
  simp only [Arrow.lets, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
    beq_iff_eq] at says
  obtain ⟨⟨from_top, to_under⟩, kind⟩ := says
  have both := leveled_arrow fits among
  rw [from_top, to_under] at both
  refine ⟨both.1, ?_⟩
  intro is_later
  rcases kind with loose | early
  · exact both.2 loose
  · rw [is_later] at early
    cases early

/-- An event that keeps to the arrows keeps the levels. -/
theorem drawn_ranked {arrows : List Arrow} {level : Nat → Nat}
    (fits : leveled arrows level = true) (k : Known τ) (event : Event τ)
    (kept : drawn arrows k event = true) : ranked level k event = true := by
  cases event with
  | make t tag kids =>
    simp only [drawn, List.all_eq_true] at kept
    simp only [ranked, List.all_eq_true]
    intro c among
    have one := kept c among
    cases known : k.kind c with
    | unknown => simp [known] at one
    | many => simp [known] at one
    | known g =>
      simp only [known] at one
      have both := lets_levels fits one
      by_cases fixed : tag.state = .fixed
      · simp [fixed, both.1]
      · simp only [fixed, ite_false, decide_eq_true_eq]
        exact both.2 (by simp [fixed])
  | put r c =>
    simp only [drawn] at kept
    simp only [ranked]
    cases told : k.kindOf r with
    | none => simp [told] at kept
    | some kd =>
      cases kd with
      | unknown => simp [told] at kept
      | many => simp [told] at kept
      | known g =>
        simp only [told] at kept
        cases known : k.kind c with
        | unknown => simp [known] at kept
        | many => simp [known] at kept
        | known inner =>
          simp only [known] at kept
          have both := lets_levels fits kept
          simp [both.2 rfl]
  | share t r => rfl
  | use r => rfl
  | drop t => rfl
  | look v r part told => rfl
  | close v => rfl
  | take t r i told => rfl
  | freeze t => rfl
  | forget r => rfl
  | narrow r tag => rfl

theorem drawnAll_ranked {arrows : List Arrow} {level : Nat → Nat}
    (fits : leveled arrows level = true) :
    ∀ (events : List (Event τ)) (k : Known τ), drawnAll arrows k events = true →
      rankedAll level k events = true
  | [], _, _ => rfl
  | event :: rest, k, kept => by
    simp only [drawnAll, Bool.and_eq_true] at kept
    simp only [rankedAll, drawn_ranked fits k event kept.1, Bool.true_and]
    cases stepped : allowed k event with
    | none => simp [stepped] at kept
    | some after =>
      simp only [stepped] at kept
      exact drawnAll_ranked fits rest after kept.2

/-- The claim about what is left, by the classes alone: a program that the check lets pass
and that holds only what the arrows of its classes say, when no round of the arrows passes
a loose one, leaves no block alive once no holder is left. -/
theorem drawn_is_empty (arrows : List Arrow) (open_ways : NoRound arrows)
    (events : List (Event τ)) (last : Known τ)
    (passed : allowedAll Known.initial events = some last)
    (kept : drawnAll arrows Known.initial events = true) (none_left : last.live = []) :
    match Heap.initial.run events with
    | .on final => ∀ b, final.alive b = false
    | _ => True := by
  obtain ⟨level, fits⟩ := levels_exist arrows open_ways
  exact shared_is_empty level events last passed
    (drawnAll_ranked fits events Known.initial kept) none_left

/-- The arrows are kept in the code of a function and of the functions it calls. -/
def draws (arrows : List Arrow) (k : Known τ) : Code τ → Bool
  | .done => true
  | .does event next =>
    drawn arrows k event &&
      match allowed k event with
      | some after => draws arrows after next
      | none => false
  | .call c body next => draws arrows (c.inside k) body && draws arrows (c.after k) next

theorem draws_ranks {arrows : List Arrow} {level : Nat → Nat}
    (fits : leveled arrows level = true) (code : Code τ) :
    ∀ (k : Known τ), draws arrows k code = true → ranks level k code = true := by
  induction code with
  | done =>
    intro _ _
    rfl
  | does event next further =>
    intro k kept
    simp only [draws, Bool.and_eq_true] at kept
    simp only [ranks, drawn_ranked fits k event kept.1, Bool.true_and]
    cases stepped : allowed k event with
    | none => simp [stepped] at kept
    | some after =>
      simp only [stepped] at kept
      exact further after kept.2
  | call c body next inner further =>
    intro k kept
    simp only [draws, Bool.and_eq_true] at kept
    simp only [ranks, Bool.and_eq_true]
    exact ⟨inner _ kept.1, further _ kept.2⟩

/-- The same, function by function: every function passes its own check and holds only
what the arrows say, and no round of the arrows passes a loose one. -/
theorem framed_drawn_is_empty (arrows : List Arrow) (open_ways : NoRound arrows)
    (code : Code τ) (may : List Nat) (last : Known τ)
    (passed : passes (Frame.top may) Known.initial code = some last)
    (kept : draws arrows Known.initial code = true) (none_left : last.live = []) :
    match Heap.initial.run code.flat with
    | .on final => ∀ b, final.alive b = false
    | _ => True := by
  obtain ⟨level, fits⟩ := levels_exist arrows open_ways
  exact framed_is_empty level code may last passed (draws_ranks fits code Known.initial kept)
    none_left

/-! Examples. The levels of `levels_exist` are counted here, and that they fit is tested:
so a compiler may count levels any way it likes and test them. -/

/-- The class `b` is reached from the class `a` within so many arrows. -/
def near (arrows : List Arrow) (b : Nat) : Nat → Nat → Bool
  | 0, a => a == b
  | n + 1, a => a == b || arrows.any fun arrow => arrow.top == a && near arrows b n arrow.under

/-- The number of loose arrows that start at a class reached from the class. -/
def measured (arrows : List Arrow) (a : Nat) : Nat :=
  arrows.countP fun arrow => arrow.loose && near arrows arrow.top arrows.length a

/-- The classes of the examples of `Shares`: notes hold a note, a note a text, a list of
names texts, a room players, a bus handlers, a service its notes, a table services. -/
def sketch : List Arrow :=
  [⟨2, 1, true⟩, ⟨1, 0, false⟩, ⟨3, 0, true⟩, ⟨4, 5, true⟩, ⟨6, 7, true⟩, ⟨8, 2, false⟩,
    ⟨9, 8, true⟩]

/-- The same, and a player holds its room. -/
def sketchRound : List Arrow := sketch ++ [⟨5, 4, false⟩]

/-- The program holds only what the arrows say. -/
def sketched (arrows : List Arrow) (events : List (Event Nat)) : Bool :=
  drawnAll arrows Known.initial events

example : leveled sketch (measured sketch) = true := by native_decide
example : NoRound sketch := levels_need sketch (measured sketch) (by native_decide)
example : sketched sketch twoHandlers = true := by native_decide
example : left twoHandlers = some 0 := by native_decide
example : sketched sketch filledThenShut = true := by native_decide
example : sketched sketch byNumber = true := by native_decide
example : draws sketch Known.initial serviceAdds = true := by native_decide
example : left serviceAdds.flat = some 0 := by native_decide
example : sketched sketch circle = false := by native_decide
example : sketched sketchRound circle = true := by native_decide
example : leveled sketchRound (measured sketchRound) = false := by native_decide
example : left circle = some 2 := by native_decide

/-- With the player that holds its room a round passes the loose arrow from the room to
the player. -/
example : ¬NoRound sketchRound := by
  intro open_ways
  have among : (⟨5, 4, false⟩ : Arrow) ∈ sketchRound := by decide
  have loose : (⟨4, 5, true⟩ : Arrow) ∈ sketchRound := by decide
  exact open_ways ⟨4, 5, true⟩ loose rfl (Reach.step (arrow := ⟨5, 4, false⟩) (.here 5) among)

end Tz.Ledger.Shares

#print axioms Tz.Ledger.Shares.levels_exist
#print axioms Tz.Ledger.Shares.levels_need
#print axioms Tz.Ledger.Shares.drawn_is_empty
#print axioms Tz.Ledger.Shares.framed_drawn_is_empty
