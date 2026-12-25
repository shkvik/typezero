import Tz.Ledger.Zooms

/-!
The caller after a call that was judged with a block inside a value lent for a change:
`grow(grid[0])`, a method that changes `this.items`.

The callee may have freed what was under the block and put other blocks there. So the
value of the root is, after the call, what it was outside the block and what the judged
call left under it; every look into the value is gone. Calm roots are what they were.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

open Check

theorem kept_iff {c : Check} {args : List Nat} {k : Nat} :
    c.kept args k = true ↔
      c.calm args k = true ∧
        ∃ root, c.root k = some root ∧ ∀ j ∈ root.srcs, c.calm args j = true := by
  unfold Check.kept
  rw [Bool.and_eq_true]
  cases known : c.root k with
  | none => simp
  | some root => simp

/-- A root of the state of the caller after the call: the root whose value was lent in
part, a root that is known as it was, or one the judged call left. -/
theorem relent_root {c judged : Check} {r n : Nat} {args : List Nat} {s : Shape} {into k : Nat}
    {root : Root} (known : (c.relent r n s args into judged).root k = some root) :
    (k = n ∧ ∃ old, c.root n = some old ∧ root.alive = old.alive ∧ root.shape = old.shape ∧
        root.lent = old.lent ∧ root.frozen = old.frozen ∧ root.param = old.param ∧
        root.empty = [] ∧ root.srcs = old.srcs ∧
        (root.stale = false → old.stale = false ∧ ∀ j ∈ old.srcs, c.calm args j = true)) ∨
      (k ≠ n ∧ c.kept args k = true ∧ c.root k = some root) ∨
      (k ≠ n ∧ c.kept args k = false ∧ k ≠ c.next ∧ ∃ now, judged.root k = some now ∧
        root.alive = now.alive ∧ root.shape = now.shape ∧ root.lent = now.lent ∧
        root.frozen = now.frozen ∧ root.param = now.param ∧ root.empty = now.empty ∧
        root.srcs = now.srcs.flatMap (c.unnamed [n]) ∧
        (root.stale = false → now.stale = false ∧ n ∉ now.srcs)) := by
  dsimp only [Check.relent] at known
  by_cases top : k = n
  · rw [if_yes top] at known
    cases found : c.root n with
    | none =>
      rw [found] at known
      cases known
    | some old =>
      rw [found] at known
      have shape : ({ old with
          stale := old.stale || !old.srcs.all (c.calm args), empty := []
          full := if within n (c.note r).way then old.full else [] } : Root) = root :=
        Option.some.inj known
      subst shape
      refine Or.inl ⟨top, old, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun clear => ?_⟩
      have both : (old.stale || !old.srcs.all (c.calm args)) = false := clear
      simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at both
      exact ⟨both.1, fun j among => List.all_eq_true.mp both.2 j among⟩
  · rw [if_no top] at known
    by_cases still : c.kept args k = true
    · rw [if_yes still] at known
      exact Or.inr (Or.inl ⟨top, still, known⟩)
    · rw [if_no still] at known
      have lost : c.kept args k = false := by
        cases value : c.kept args k with
        | false => rfl
        | true => exact absurd value still
      by_cases new : k = c.next
      · rw [if_yes new] at known
        cases known
      · rw [if_no new] at known
        cases found : judged.root k with
        | none =>
          rw [found] at known
          cases known
        | some now =>
          rw [found] at known
          have shape : ({ now with
              srcs := now.srcs.flatMap (c.unnamed [n])
              stale := now.stale || now.srcs.any [n].contains } : Root) = root :=
            Option.some.inj known
          subst shape
          refine Or.inr (Or.inr ⟨top, lost, new, now, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
            fun clear => ?_⟩)
          have both : (now.stale || now.srcs.any [n].contains) = false := clear
          simp only [Bool.or_eq_false_iff] at both
          refine ⟨both.1, fun inside => ?_⟩
          have mixed : now.srcs.any [n].contains = true :=
            any_has.mpr ⟨n, inside, by simp⟩
          rw [both.2] at mixed
          cases mixed

theorem relent_top {c judged : Check} {r n : Nat} {args : List Nat} {s : Shape} {into : Nat}
    {old : Root} (found : c.root n = some old) :
    (c.relent r n s args into judged).root n =
      some { old with
        stale := old.stale || !old.srcs.all (c.calm args), empty := []
        full := if within n (c.note r).way then old.full else [] } := by
  dsimp only [Check.relent]
  rw [if_yes rfl, found]
  rfl

theorem relent_kept {c judged : Check} {r n : Nat} {args : List Nat} {s : Shape} {into k : Nat}
    (other : k ≠ n) (still : c.kept args k = true) :
    (c.relent r n s args into judged).root k = c.root k := by
  dsimp only [Check.relent]
  rw [if_no other, if_yes still]

theorem relent_lost {c judged : Check} {r n : Nat} {args : List Nat} {s : Shape} {into k : Nat}
    {now : Root} (other : k ≠ n) (lost : c.kept args k = false) (new : k ≠ c.next)
    (found : judged.root k = some now) :
    (c.relent r n s args into judged).root k =
      some
        { now with
          srcs := now.srcs.flatMap (c.unnamed [n])
          stale := now.stale || now.srcs.any [n].contains } := by
  dsimp only [Check.relent]
  rw [if_no other, if_no (by rw [lost]; exact Bool.false_ne_true), if_no new, found]
  rfl

theorem relent_none {c judged : Check} {r n : Nat} {args : List Nat} {s : Shape} {into k : Nat}
    (other : k ≠ n) (lost : c.kept args k = false) (gone : judged.root k = none) :
    (c.relent r n s args into judged).root k = none := by
  dsimp only [Check.relent]
  rw [if_no other, if_no (by rw [lost]; exact Bool.false_ne_true)]
  by_cases new : k = c.next
  · rw [if_yes new]
  · rw [if_no new, gone]
    rfl

/-- A part of a value of one of `tops` that is not under the block. -/
def restOf (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine) (tops : List Nat)
    (s : Shape) (b : Blk) (x : Blk) : Prop :=
  ∃ t, tag x = some t ∧ (∃ k ∈ tops, t.top = place k) ∧ ¬∃ u, Under m.cells s b u x

open Classical in
/-- The parts of values after the call: outside the block the value of the root is what it
was; what the judged call left under the block is a part of the value of the root again;
the rest is what the judged call left. -/
noncomputable def relentTag (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (n : Nat) (s : Shape) (b : Blk) (level : Nat) (marks : Blk → Option Tag) (x : Blk) :
    Option Tag :=
  if restOf place tag m [n] s b x then tag x
  else (marks x).map fun t => if t.top = b then ⟨place n, t.shape, t.level + level⟩ else t

section Tags

variable {place : Nat → Blk} {tag : Blk → Option Tag} {m : Machine} {n : Nat} {s : Shape}
  {b x : Blk} {level : Nat} {marks : Blk → Option Tag}

open Classical in
theorem relentTag_rest (rest : restOf place tag m [n] s b x) :
    relentTag place tag m n s b level marks x = tag x := by
  unfold relentTag
  rw [if_yes rest]

open Classical in
theorem relentTag_new {t : Tag} (loud : ¬restOf place tag m [n] s b x)
    (known : marks x = some t) (top : t.top = b) :
    relentTag place tag m n s b level marks x =
      some ⟨place n, t.shape, t.level + level⟩ := by
  unfold relentTag
  rw [if_no loud, known]
  show some (if t.top = b then _ else _) = _
  rw [if_yes top]

open Classical in
theorem relentTag_other {t : Tag} (loud : ¬restOf place tag m [n] s b x)
    (known : marks x = some t) (top : t.top ≠ b) :
    relentTag place tag m n s b level marks x = some t := by
  unfold relentTag
  rw [if_no loud, known]
  show some (if t.top = b then _ else _) = _
  rw [if_no top]

open Classical in
theorem relentTag_cases {t : Tag} (known : relentTag place tag m n s b level marks x = some t) :
    (restOf place tag m [n] s b x ∧ tag x = some t) ∨
      (¬restOf place tag m [n] s b x ∧ ∃ inner, marks x = some inner ∧ inner.top = b ∧
        t = ⟨place n, inner.shape, inner.level + level⟩) ∨
      (¬restOf place tag m [n] s b x ∧ ∃ inner, marks x = some inner ∧ inner.top ≠ b ∧
        t = inner) := by
  unfold relentTag at known
  by_cases rest : restOf place tag m [n] s b x
  · rw [if_yes rest] at known
    exact Or.inl ⟨rest, known⟩
  · rw [if_no rest] at known
    cases value : marks x with
    | none =>
      rw [value] at known
      cases known
    | some inner =>
      rw [value] at known
      have shape : (if inner.top = b then ⟨place n, inner.shape, inner.level + level⟩
          else inner) = t := Option.some.inj known
      by_cases top : inner.top = b
      · rw [if_yes top] at shape
        exact Or.inr (Or.inl ⟨rest, inner, rfl, top, shape.symm⟩)
      · rw [if_no top] at shape
        exact Or.inr (Or.inr ⟨rest, inner, rfl, top, shape.symm⟩)

end Tags

section Back

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- The state of the caller after the call describes the machine the callee came back
with, when the judged state does. -/
theorem Fits.relent (fits : Fits frame guest origin place tag c m) {r n : Nat} {top : Root}
    {params : List Param} {args : List Nat} {into : Nat} {b : Blk} {tb : Tag}
    (among_r : r ∈ args) (seen : c.seen r = .item [n] tb.shape)
    (known_n : c.root n = some top) (alive_n : top.alive = true) (soft : top.frozen = false)
    (given : notGiven params args r = true) (plain : tb.shape.hasLooks = false)
    (unfixed : tb.shape.still = false)
    (known_b : tag b = some tb) (top_b : tb.top = place n) (value_r : m.reg r = .ptr b)
    {moved : Nat → Blk} {marks : Blk → Option Tag} {judged : Check} {machine : Machine}
    {result : Val}
    (fits₂ : Fits (focusFrame frame place tag m [n] tb.shape b)
      (focusGuest guest place [n] tb.shape b) origin moved marks judged
      { machine with reg := fun x => if x = into then result else m.reg x })
    (stays₂ : Stays (focusPlace place c b) (focusTag place tag m [n] tb.shape b tb.level)
      (c.focused r [n] tb.shape) m params args moved marks judged machine)
    (kept₂ : Kept (focusFrame frame place tag m [n] tb.shape b)
      (focusGuest guest place [n] tb.shape b) m machine) :
    Fits frame guest origin (unfocusPlace place [n] moved)
        (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged)
        { machine with reg := fun x => if x = into then result else m.reg x } ∧
      Stays place tag c m params args (unfocusPlace place [n] moved)
        (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine := by
  have self_top : n ∈ [n] := List.mem_singleton.mpr rfl
  have living : ∀ t ∈ [n], c.Live t := by
    intro t among
    rw [List.mem_singleton.mp among]
    exact ⟨top, known_n, alive_n⟩
  have soft_all : ∀ t ∈ [n], ∀ root, c.root t = some root → root.frozen = false := by
    intro t among root found
    rw [List.mem_singleton.mp among, known_n] at found
    cases found
    exact soft
  have outer : Kept frame guest m machine :=
    kept₂.unfocused_lent fits known_n alive_n soft known_b top_b unfixed
  have frame_cells : ∀ x, frame x → machine.cells x = m.cells x :=
    fun x framed => kept₂.cells x (Or.inl framed)
  have frame_alive : ∀ x, frame x → machine.alive x = m.alive x :=
    fun x framed => kept₂.alive x (Or.inl (Or.inl framed))
  have frame_sizes : ∀ x, frame x → machine.size x = m.size x :=
    fun x framed => kept₂.sizes x (fits.outside x framed)
  have on_b : ∃ k ∈ [n], tb.top = place k := ⟨n, self_top, top_b⟩
  have apart : ∀ {k : Nat} {root : Root}, c.root k = some root → k ≠ n → place k ≠ b :=
    fun known other => fits.off_part living soft_all known_b on_b known
      (fun among => other (List.mem_singleton.mp among)) (Or.inl unfixed)
  have below : ∀ {u : Shape} {x : Blk}, Under m.cells tb.shape b u x →
      ∃ t, tag x = some t ∧ t.shape = u ∧ t.top = tb.top ∧ tb.level ≤ t.level ∧
        (t.level = tb.level → x = b) :=
    fun under => fits.forest.under known_b under
  have low_n : n < c.next := fits.known_lt known_n
  have at_top : unfocusPlace place [n] moved n = place n := by
    unfold unfocusPlace
    rw [if_yes self_top]
  have off_top : ∀ {k : Nat}, k ≠ n → unfocusPlace place [n] moved k = moved k := by
    intro k other
    unfold unfocusPlace
    rw [if_no fun among => other (List.mem_singleton.mp among)]
  have rest_of : ∀ {x : Blk} {t : Tag}, tag x = some t → t.top = place n →
      (¬∃ u, Under m.cells tb.shape b u x) → restOf place tag m [n] tb.shape b x :=
    fun known top none => ⟨_, known, ⟨n, self_top, top⟩, none⟩
  have rest_top : ∀ {x : Blk}, restOf place tag m [n] tb.shape b x →
      ∃ t, tag x = some t ∧ t.top = place n ∧ ¬∃ u, Under m.cells tb.shape b u x := by
    rintro x ⟨t, known, ⟨k, among, top⟩, none⟩
    rw [List.mem_singleton.mp among] at top
    exact ⟨t, known, top, none⟩
  -- The root whose value is lent in part is not calm: the register points into it.
  have calm_other : ∀ {k : Nat}, c.calm args k = true → k ≠ n := by
    intro k is_calm same
    have none := (calm_iff.mp is_calm).2 r among_r
    rw [seen, same] at none
    simp [Seen.points] at none
  -- The block is still a root that is lent.
  have reads_at : ∀ (i a : Nat) (param : Param), args[i]? = some a → params[i]? = some param →
      (c.focused r [n] tb.shape).seen a = .root c.next → param.pass ≠ .own := by
    intro i a param at_a at_param is
    have here : a = r := focused_seen_new is fun k seen_a => by
      have agree := fits.regs a
      rw [seen_a] at agree
      exact agree.1
    rw [here] at at_a
    exact notGiven_at given at_a at_param
  obtain ⟨⟨held, known_held, alive_held, shape_new, soft_new⟩, placed⟩ :=
    stays₂.roots c.next _ focused_new rfl reads_at
  have shape_held : held.shape = tb.shape := shape_new
  have soft_held : held.frozen = false := soft_new
  have place_held : moved c.next = b := by
    rw [placed]
    unfold focusPlace
    rw [if_yes rfl]
  have high : c.next < judged.next := fits₂.known_lt known_held
  have held_tag : marks b = some ⟨b, tb.shape, 0⟩ := by
    have tagged := fits₂.roots c.next held known_held alive_held soft_held
    rw [place_held, shape_held] at tagged
    exact tagged
  -- What is outside the block holds what it held, and the judged call knows nothing of it.
  have quiet : ∀ {x : Blk}, restOf place tag m [n] tb.shape b x →
      machine.cells x = m.cells x ∧ machine.alive x = true ∧ marks x = none := by
    intro x rest
    obtain ⟨t, known, _, _⟩ := rest_top rest
    have framed : focusFrame frame place tag m [n] tb.shape b x := Or.inr rest
    refine ⟨kept₂.cells x framed, (kept₂.alive x (Or.inl framed)).trans (fits.tops x t known).1,
      ?_⟩
    cases value : marks x with
    | none => rfl
    | some inner => exact absurd framed (fits₂.tops x inner value).2.1
  have loud_of : ∀ {x : Blk} {inner : Tag}, marks x = some inner →
      ¬restOf place tag m [n] tb.shape b x := by
    intro x inner known rest
    rw [(quiet rest).2.2] at known
    cases known
  have top_tag := fits.roots n top known_n alive_n soft
  -- The block of the root is outside the block that is lent, or it is that block.
  have top_spot : restOf place tag m [n] tb.shape b (place n) ∨ place n = b := by
    by_cases under : ∃ u, Under m.cells tb.shape b u (place n)
    · obtain ⟨u, under_u⟩ := under
      obtain ⟨t, known, _, _, deeper, only⟩ := below under_u
      rw [top_tag] at known
      cases known
      exact Or.inr (only (Nat.le_antisymm deeper (Nat.zero_le _)).symm)
    · exact Or.inl (rest_of top_tag rfl under)
  have top_alive : machine.alive (place n) = true := by
    rcases top_spot with rest | here
    · exact (quiet rest).2.1
    · rw [here]
      exact (kept₂.alive b (Or.inr ⟨_, focusGuest_at⟩)).trans (fits.tops b tb known_b).1
  -- What an owning part outside the block points at is outside the block, or is the block.
  have rest_kid : ∀ {x : Blk} {t : Tag} {i : Nat} {u : Shape} {y : Blk},
      restOf place tag m [n] tb.shape b x → tag x = some t →
      t.shape.part i = some (.own u) → y ∈ m.cells x i →
      restOf place tag m [n] tb.shape b y ∨ y = b := by
    intro x t i u y rest known own inside
    obtain ⟨t', known', top_x, none⟩ := rest_top rest
    rw [known] at known'
    cases known'
    have kid := (fits.down x t i u known own).2 y inside
    by_cases under : ∃ w, Under m.cells tb.shape b w y
    · obtain ⟨w, under_w⟩ := under
      cases under_w with
      | self => exact Or.inr rfl
      | down above part inside' =>
        obtain ⟨tx, known_x, shape_x, _⟩ := below above
        have same := (fits.sole _ _ t tx _ _ _ _ _ known known_x own (shape_x ▸ part) inside
          inside').1
        exact absurd ⟨_, same ▸ above⟩ none
    · exact Or.inl (rest_of kid top_x under)
  -- What the judged call knows of is a part of the value of the root only under the block.
  have not_top : ∀ {x : Blk} {inner : Tag}, marks x = some inner → inner.top = place n →
      inner.top = b := by
    intro x inner known top_inner
    obtain ⟨_, _, _, j, ⟨root_j, found_j, alive_j⟩, here_j⟩ := fits₂.tops x inner known
    have tagged := fits₂.roots j root_j found_j alive_j (fits₂.top_soft known found_j here_j)
    rw [here_j, top_inner] at tagged
    rcases top_spot with rest | here
    · exact absurd rest (loud_of tagged)
    · exact top_inner.trans here
  -- A calm root: the judged call left it and its value alone.
  have calm_full : ∀ {k : Nat}, c.calm args k = true →
      ∃ root now, c.root k = some root ∧ root.alive = true ∧ judged.root k = some now ∧
        now.alive = true ∧ moved k = place k ∧ now.shape = root.shape ∧
        now.frozen = root.frozen ∧
        ∀ x t, t.top = place k →
          (tag x = some t → marks x = some t ∧ machine.cells x = m.cells x) ∧
            (marks x = some t → tag x = some t) := by
    intro k is_calm
    have differ := calm_other is_calm
    have out : k ∉ [n] := fun among => differ (List.mem_singleton.mp among)
    obtain ⟨⟨root, known, alive⟩, untouched⟩ := calm_iff.mp is_calm
    have other : k ≠ c.next := Nat.ne_of_lt (fits.known_lt known)
    obtain ⟨inner, known_inner, same_alive, same_shape, _, same_frozen⟩ :=
      focused_known (r := r) (s := tb.shape) other out known
    have alive_inner := same_alive.trans alive
    have untouched_inner : ∀ a ∈ args,
        ((c.focused r [n] tb.shape).seen a).points k = false := by
      intro a among
      cases value : ((c.focused r [n] tb.shape).seen a).points k with
      | false => rfl
      | true =>
        have old := focused_points value other
        rw [untouched a among] at old
        cases old
    obtain ⟨⟨now, found, alive_now, shape_now, frozen_now⟩, placed⟩ :=
      stays₂.roots k inner known_inner alive_inner
      fun i a param at_a _ is => by
        have none := untouched a (List.mem_of_getElem? at_a)
        rw [focused_seen_old is other] at none
        simp [Seen.points] at none
    have placed : moved k = place k := by
      rw [placed]
      unfold focusPlace
      rw [if_no other]
    refine ⟨root, now, known, alive, found, alive_now, placed, shape_now.trans same_shape,
      frozen_now.trans same_frozen, ?_⟩
    intro x t top_t
    have off : ¬∃ j ∈ [n], t.top = place j := fun ⟨j, among, same⟩ =>
      out (fits.top_one living soft_all known among (top_t.symm.trans same))
    have both := stays₂.values k inner known_inner alive_inner untouched_inner x t (by
      unfold focusPlace
      rw [if_no other]
      exact top_t)
    constructor
    · intro tagged
      exact both.1 (focusTag_off tagged off)
    · intro marked
      obtain ⟨t', was, _, either⟩ := focusTag_some (both.2 marked)
      rcases either with ⟨_, _, top_inner, _⟩ | ⟨_, same⟩
      · exact absurd (top_t.symm.trans top_inner) (apart known differ)
      · rw [same]
        exact was
  have calm_root : ∀ {k : Nat}, c.calm args k = true →
      ∃ root now, c.root k = some root ∧ root.alive = true ∧ judged.root k = some now ∧
        now.alive = true ∧ moved k = place k ∧
        ∀ x t, t.top = place k →
          (tag x = some t → marks x = some t ∧ machine.cells x = m.cells x) ∧
            (marks x = some t → tag x = some t) := by
    intro k is_calm
    obtain ⟨root, now, known, alive, found, alive_now, placed, _, _, values⟩ :=
      calm_full is_calm
    exact ⟨root, now, known, alive, found, alive_now, placed, values⟩
  have absent_n : judged.root n = none := by
    refine stays₂.absent n (Nat.lt_succ_of_lt low_n) ?_
    dsimp only [Check.focused]
    rw [if_no (Nat.ne_of_lt low_n), if_yes (has_iff.mpr self_top)]
  have final_live_top : (c.relent r n tb.shape args into judged).Live n :=
    ⟨_, relent_top known_n, alive_n⟩
  have lost_of : ∀ {k : Nat}, ¬c.kept args k = true → c.kept args k = false := by
    intro k still
    cases value : c.kept args k with
    | false => rfl
    | true => exact absurd value still
  have final_live_out : ∀ {j : Nat}, judged.Live j → j ≠ c.next → j ≠ n →
      (c.relent r n tb.shape args into judged).Live j := by
    intro j live other differ
    by_cases still : c.kept args j = true
    · obtain ⟨⟨root, known, alive⟩, _⟩ := calm_iff.mp (kept_iff.mp still).1
      refine ⟨root, ?_, alive⟩
      rw [relent_kept differ still]
      exact known
    · obtain ⟨now, found, alive⟩ := live
      exact ⟨_, relent_lost differ (lost_of still) other found, alive⟩
  -- A root after the call that is not the root of the block is a root of the judged state.
  have spot_out : ∀ {k : Nat} {root : Root},
      (c.relent r n tb.shape args into judged).root k = some root → k ≠ n →
      k ≠ c.next ∧ ∃ now, judged.root k = some now ∧ root.alive = now.alive ∧
        root.shape = now.shape ∧ root.frozen = now.frozen := by
    intro k root known differ
    rcases relent_root known with ⟨same, _⟩ | ⟨_, still, found⟩ |
      ⟨_, _, other, now, found, same_alive, same_shape, _, same_frozen, _⟩
    · exact absurd same differ
    · obtain ⟨old, now, found_old, alive_old, found_now, alive_now, _, shape_now, frozen_now, _⟩ :=
        calm_full (kept_iff.mp still).1
      rw [found] at found_old
      cases found_old
      exact ⟨Nat.ne_of_lt (fits.known_lt found), now, found_now, by rw [alive_old, alive_now],
        shape_now.symm, frozen_now.symm⟩
    · exact ⟨other, now, found, same_alive, same_shape, same_frozen⟩
  -- A root of the judged state that is neither the block nor the root of the value it is
  -- inside is a root after the call, of the same shape and as frozen.
  have final_of : ∀ {j : Nat} {now : Root}, judged.root j = some now → j ≠ c.next → j ≠ n →
      ∃ fin, (c.relent r n tb.shape args into judged).root j = some fin ∧
        fin.alive = now.alive ∧ fin.shape = now.shape ∧ fin.frozen = now.frozen := by
    intro j now found other differ
    by_cases still : c.kept args j = true
    · obtain ⟨root, now', known, alive, found', alive_now, _, shape_now, frozen_now, _⟩ :=
        calm_full (kept_iff.mp still).1
      rw [found] at found'
      cases found'
      refine ⟨root, ?_, by rw [alive, alive_now], shape_now.symm, frozen_now.symm⟩
      rw [relent_kept differ still]
      exact known
    · exact ⟨_, relent_lost differ (lost_of still) other found, rfl, rfl, rfl⟩
  -- A root that may only be read after the call was such a root before it, at its block.
  have frozen_was : ∀ {k : Nat} {root : Root},
      (c.relent r n tb.shape args into judged).root k = some root → root.frozen = true →
      k ≠ n ∧ root.lent = true ∧ ∃ old, c.root k = some old ∧ old.frozen = true ∧
        old.shape = root.shape ∧ unfocusPlace place [n] moved k = place k := by
    intro k root known frozen
    rcases relent_root known with ⟨same, old, found, _, _, _, same_frozen, _⟩ |
      ⟨differ, still, found⟩ |
      ⟨differ, _, other, now, found, _, same_shape, same_lent, same_frozen, _⟩
    · exfalso
      rw [known_n] at found
      cases found
      rw [same_frozen, soft] at frozen
      cases frozen
    · obtain ⟨_, _, _, _, _, _, placed, _⟩ := calm_full (kept_iff.mp still).1
      exact ⟨differ, (fits.views k root found frozen).1, root, found, frozen, rfl, by
        rw [off_top differ, placed]⟩
    · have frozen_now : now.frozen = true := same_frozen.symm.trans frozen
      obtain ⟨inner, known_inner, frozen_inner, shape_inner, placed⟩ :=
        stays₂.views k now found frozen_now
      rcases focused_root known_inner with ⟨new, _⟩ |
        ⟨_, _, old, found_old, _, shape_old, _, frozen_old, _⟩
      · exact absurd new other
      · refine ⟨differ, same_lent.trans (fits₂.views k now found frozen_now).1, old, found_old,
          frozen_old.symm.trans frozen_inner, ?_, ?_⟩
        · rw [same_shape, ← shape_inner, shape_old]
        · rw [off_top differ, placed]
          unfold focusPlace
          rw [if_no other]
  have top_apart : ∀ {k : Nat} {root : Root},
      (c.relent r n tb.shape args into judged).root k = some root → k ≠ n →
      place n ≠ moved k := by
    intro k root known differ same
    obtain ⟨new, now, found, _, _, same_frozen⟩ := spot_out known differ
    cases frozen : now.frozen with
    | true =>
      obtain ⟨_, _, old, found_old, frozen_old, _, at_place⟩ :=
        frozen_was known (same_frozen.trans frozen)
      rcases fits.view_kind found_old frozen_old with framed | ⟨_, ty, known_y, _, deep⟩
      · rw [← at_place, off_top differ, ← same] at framed
        exact (fits.tops _ _ top_tag).2.1 framed
      · rw [← at_place, off_top differ, ← same, top_tag] at known_y
        cases known_y
        exact deep rfl
    | false =>
      have alive_now : now.alive = true := by
        rw [← fits₂.alive k now found, ← same]
        exact top_alive
      have tagged := fits₂.roots k now found alive_now frozen
      rw [← same] at tagged
      have top_is : place n = b := not_top tagged rfl
      exact new (fits₂.one k c.next now held found known_held
        ((same.symm.trans top_is).trans place_held.symm) frozen)
  -- What the caller knew of a part of a value that is calm, it knows after the call.
  have within_back : ∀ {t : Nat} {u : Shape} {y : Blk}, c.calm args t = true →
      Within place tag c m.cells t u y →
      Within (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells t u y := by
    intro t u y is_calm within
    have differ := calm_other is_calm
    obtain ⟨root, now, known_t, _, found_now, _, placed, shape_now, frozen_now, values⟩ :=
      calm_full is_calm
    rcases within with ⟨tg, known, shape, top_t⟩ | ⟨view, found_v, frozen_v, under⟩
    · have marked := ((values y tg top_t).1 known).1
      refine Or.inl ⟨tg, ?_, shape, ?_⟩
      · refine relentTag_other (loud_of marked) marked ?_
        rw [top_t]
        exact apart known_t differ
      · rw [off_top differ, placed]
        exact top_t
    · rw [known_t] at found_v
      cases found_v
      obtain ⟨fin, found_fin, _, shape_fin, frozen_fin⟩ :=
        final_of found_now (Nat.ne_of_lt (fits.known_lt known_t)) differ
      refine Or.inr ⟨fin, found_fin, ?_, ?_⟩
      · rw [frozen_fin, frozen_now]
        exact frozen_v
      · rw [shape_fin, shape_now, off_top differ, placed]
        exact fits.under_kept outer known_t frozen_v under
  -- What the caller knew of a block inside values that are calm, it knows after the call.
  have inside_back : ∀ {names : List Nat} {u : Shape} {y : Blk},
      (∀ t ∈ names, c.calm args t = true) → Inside place tag c m.cells names u y →
      Inside (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells names u y := by
    intro names u y all inside _
    have live_old : ∀ t ∈ names, c.Live t := fun t among => (calm_iff.mp (all t among)).1
    obtain ⟨t, among, within⟩ := inside live_old
    exact ⟨t, among, within_back (all t among) within⟩
  -- A look into the value of the root at a block of a shape that cannot be deeper than the
  -- block that was lent is still good: it is outside the block, or it is the block.
  have inside_kept : ∀ {names : List Nat} {u : Shape} {y : Blk},
      (∀ t ∈ names, t = n ∨ c.calm args t = true) → tb.shape.holds u = false →
      Inside place tag c m.cells names u y →
      Inside (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells names u y := by
    intro names u y all shallow inside _
    have live_old : ∀ t ∈ names, c.Live t := by
      intro t among
      rcases all t among with same | is_calm
      · rw [same]
        exact ⟨top, known_n, alive_n⟩
      · exact (calm_iff.mp is_calm).1
    obtain ⟨t, among, within⟩ := inside live_old
    refine ⟨t, among, ?_⟩
    rcases all t among with same | is_calm
    · rw [same] at within
      obtain ⟨tg, known, shape, top_t⟩ := within.soft known_n soft
      by_cases under : ∃ w, Under m.cells tb.shape b w y
      · obtain ⟨w, under_w⟩ := under
        obtain ⟨ty, known_y, shape_y, _⟩ := below under_w
        rw [known] at known_y
        cases known_y
        rcases under_holds under_w with ⟨same_shape, here⟩ | deeper
        · rw [here, same]
          exact Or.inl ⟨_, relentTag_new (loud_of held_tag) held_tag rfl,
            (same_shape.symm.trans shape_y.symm).trans shape, at_top.symm⟩
        · rw [← shape_y, shape, shallow] at deeper
          cases deeper
      · have rest := rest_of known top_t under
        rw [same]
        refine Or.inl ⟨tg, ?_, shape, ?_⟩
        · rw [relentTag_rest rest]
          exact known
        · rw [at_top]
          exact top_t
    · exact within_back is_calm within
  -- A look at what is owned by another part of the block of the root than the lent block is
  -- outside the lent block.
  have side_out : ∀ {x : Nat} {y : Blk}, parted n (c.note r).way (c.note x).way = true →
      m.reg x = .ptr y → ¬∃ w, Under m.cells tb.shape b w y := by
    intro x y side value_x ⟨w, under⟩
    obtain ⟨i, j, first, second, differ⟩ := parted_some side
    have below_b := fits.notes.ways r n i b top first value_r known_n alive_n
    exact differ (fits.one_way known_n alive_n soft
      (below_b.deeper fits known_n alive_n soft known_b under)
      (fits.notes.ways x n j y top second value_x known_n alive_n))
  have inside_side : ∀ {names : List Nat} {u : Shape} {y : Blk},
      (∀ t ∈ names, t = n ∨ c.calm args t = true) →
      (¬∃ w, Under m.cells tb.shape b w y) → Inside place tag c m.cells names u y →
      Inside (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells names u y := by
    intro names u y all aside inside _
    have live_old : ∀ t ∈ names, c.Live t := by
      intro t among
      rcases all t among with same | is_calm
      · rw [same]
        exact ⟨top, known_n, alive_n⟩
      · exact (calm_iff.mp is_calm).1
    obtain ⟨t, among, within⟩ := inside live_old
    refine ⟨t, among, ?_⟩
    rcases all t among with same | is_calm
    · rw [same] at within
      obtain ⟨tg, known, shape, top_t⟩ := within.soft known_n soft
      have rest := rest_of known top_t aside
      rw [same]
      refine Or.inl ⟨tg, ?_, shape, ?_⟩
      · rw [relentTag_rest rest]
        exact known
      · rw [at_top]
        exact top_t
    · exact within_back is_calm within
  -- A look through fixed parts only into the value of the root or into calm values is still
  -- good, wherever it points: the callee takes nothing out of a fixed part of what it was lent.
  have inside_firm : ∀ {names : List Nat} {u : Shape} {y : Blk},
      (∀ t ∈ names, t = n ∨ c.calm args t = true) →
      (∃ t ∈ names, ∃ root, c.root t = some root ∧ Firm m.cells root.shape (place t) u y) →
      Inside (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells names u y := by
    rintro names u y all ⟨t, among, root_t, found_t, way⟩ _
    refine ⟨t, among, ?_⟩
    rcases all t among with same | is_calm
    · rw [same] at found_t way ⊢
      rw [known_n] at found_t
      cases found_t
      obtain ⟨tg, known, shape, top_t⟩ := fits.firm_tag known_n alive_n soft way
      by_cases under : ∃ w, Under m.cells tb.shape b w y
      · have inner := ((fits.firm_split known_n alive_n soft known_b kept₂ way).2 under).1
        have after_way := kept₂.firm b tb.shape focusGuest_at _ _ inner
        have judged_way : Firm machine.cells held.shape (moved c.next) u y := by
          rw [place_held, shape_held]
          exact after_way
        obtain ⟨ty, known_y, shape_y, top_y⟩ :=
          fits₂.firm_tag known_held alive_held soft_held judged_way
        exact Or.inl ⟨_, relentTag_new (loud_of known_y) known_y (top_y.trans place_held),
          shape_y, at_top.symm⟩
      · have rest := rest_of known top_t under
        refine Or.inl ⟨tg, ?_, shape, ?_⟩
        · rw [relentTag_rest rest]
          exact known
        · rw [at_top]
          exact top_t
    · obtain ⟨root, known_t, alive_t⟩ := (calm_iff.mp is_calm).1
      rw [found_t] at known_t
      cases known_t
      by_cases soft_t : root_t.frozen = false
      · obtain ⟨tg, known, shape, top_t⟩ := fits.firm_tag found_t alive_t soft_t way
        exact within_back is_calm (Or.inl ⟨tg, known, shape, top_t⟩)
      · exact within_back is_calm
          (Or.inr ⟨root_t, found_t, by simpa using soft_t, way.under⟩)
  have live_mixed : ∀ {names : List Nat}, (∀ t ∈ names, t = n ∨ c.calm args t = true) →
      ∀ t ∈ names, c.Live t := by
    intro names all t among
    rcases all t among with same | is_calm
    · rw [same]
      exact ⟨top, known_n, alive_n⟩
    · exact (calm_iff.mp is_calm).1
  -- What the judged call knows of a block inside values, said of the roots of the caller.
  have inside_turn : ∀ {names : List Nat} {u : Shape} {y : Blk},
      ¬names.any [n].contains = true → Inside moved marks judged machine.cells names u y →
      Inside (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells
        (names.flatMap (c.unnamed [n])) u y := by
    intro names u y mixed inside living_final
    have out : ∀ j ∈ names, j ≠ n := fun j among same =>
      mixed (any_has.mpr ⟨j, among, by rw [same]; exact self_top⟩)
    have listed : ∀ j ∈ names, j ≠ c.next → j ∈ names.flatMap (c.unnamed [n]) := by
      intro j among other
      refine List.mem_flatMap.mpr ⟨j, among, ?_⟩
      unfold Check.unnamed
      rw [if_no other]
      exact List.mem_singleton.mpr rfl
    have live_judged : ∀ j ∈ names, judged.Live j := by
      intro j among
      by_cases new : j = c.next
      · rw [new]
        exact ⟨held, known_held, alive_held⟩
      · obtain ⟨root, known, alive⟩ := living_final j (listed j among new)
        obtain ⟨_, now, found, same_alive, _⟩ := spot_out known (out j among)
        exact ⟨now, found, same_alive ▸ alive⟩
    obtain ⟨j, among_j, within⟩ := inside live_judged
    obtain ⟨root_j, found_j, _⟩ := live_judged j among_j
    rcases within with ⟨inner, known_inner, shape_inner, top_inner⟩ |
      ⟨view, found_v, frozen_v, under_v⟩
    · by_cases under : inner.top = b
      · have same := fits₂.one c.next j held root_j known_held found_j
          ((place_held.trans under.symm).trans top_inner) soft_held
        refine ⟨n, ?_, Or.inl ⟨_, relentTag_new (loud_of known_inner) known_inner under,
          shape_inner, at_top.symm⟩⟩
        refine List.mem_flatMap.mpr ⟨j, among_j, ?_⟩
        unfold Check.unnamed
        rw [if_yes same.symm]
        exact self_top
      · have other : j ≠ c.next := fun new => under (by rw [top_inner, new, place_held])
        refine ⟨j, listed j among_j other,
          Or.inl ⟨inner, relentTag_other (loud_of known_inner) known_inner under, shape_inner,
            ?_⟩⟩
        rw [off_top (out j among_j)]
        exact top_inner
    · rw [found_j] at found_v
      cases found_v
      have other : j ≠ c.next := by
        intro new
        rw [new, known_held] at found_j
        have same : held = root_j := Option.some.inj found_j
        rw [← same, soft_held] at frozen_v
        cases frozen_v
      obtain ⟨fin, found_fin, _, shape_fin, frozen_fin⟩ :=
        final_of found_j other (out j among_j)
      refine ⟨j, listed j among_j other, Or.inr ⟨fin, found_fin, frozen_fin.trans frozen_v, ?_⟩⟩
      rw [shape_fin, off_top (out j among_j)]
      exact under_v
  have names_low : ∀ {names : List Nat}, (∀ t ∈ names, t < judged.next) →
      ∀ t ∈ names.flatMap (c.unnamed [n]), t < judged.next := by
    intro names low t among
    obtain ⟨j, among_j, inside⟩ := List.mem_flatMap.mp among
    unfold Check.unnamed at inside
    by_cases new : j = c.next
    · rw [if_yes new] at inside
      rw [List.mem_singleton.mp inside]
      exact Nat.lt_trans low_n high
    · rw [if_no new] at inside
      rw [List.mem_singleton.mp inside]
      exact low j among_j
  -- What the judged state says of a register, said of the state of the caller.
  have retold_agrees : ∀ {said : Seen} {v : Val},
      Agrees moved marks judged machine.cells said v →
      Agrees (unfocusPlace place [n] moved) (relentTag place tag m n tb.shape b tb.level marks)
        (c.relent r n tb.shape args into judged) machine.cells (c.retold [n] tb.shape said)
        v := by
    intro said v agree
    cases said with
    | null => exact agree
    | plain => exact agree
    | gone => trivial
    | root j =>
      dsimp only [Check.retold]
      by_cases new : j = c.next
      · rw [if_yes new]
        obtain ⟨_, value_j⟩ := agree
        rw [new, place_held] at value_j
        refine ⟨fun t among => ?_, b, value_j, fun _ =>
          ⟨n, self_top,
            Or.inl ⟨_, relentTag_new (loud_of held_tag) held_tag rfl, rfl, at_top.symm⟩⟩⟩
        rw [List.mem_singleton.mp among]
        exact Nat.lt_trans low_n high
      · rw [if_no new]
        by_cases is_top : [n].contains j = true
        · rw [if_yes is_top]
          trivial
        · rw [if_no is_top]
          refine ⟨agree.1, ?_⟩
          rw [off_top fun same => is_top (has_iff.mpr (by rw [same]; exact self_top))]
          exact agree.2
    | item names u =>
      dsimp only [Check.retold]
      by_cases mixed : names.any [n].contains = true
      · rw [if_yes mixed]
        trivial
      · rw [if_no mixed]
        obtain ⟨low, y, at_y, inside⟩ := agree
        exact ⟨names_low low, y, at_y, inside_turn mixed inside⟩
    | loose names u =>
      dsimp only [Check.retold]
      by_cases mixed : names.any [n].contains = true
      · rw [if_yes mixed]
        trivial
      · rw [if_no mixed]
        obtain ⟨low, either⟩ := agree
        refine ⟨names_low low, ?_⟩
        rcases either with hollow | ⟨y, at_y, inside⟩
        · exact Or.inl hollow
        · exact Or.inr ⟨y, at_y, inside_turn mixed inside⟩
  refine ⟨?_, ?_⟩
  · constructor
    case unseen =>
      intro k far
      have far' : judged.next ≤ k := far
      have differ : k ≠ n := by omega
      have lost : c.kept args k = false := by
        cases value : c.kept args k with
        | false => rfl
        | true =>
          obtain ⟨⟨root, known, _⟩, _⟩ := calm_iff.mp (kept_iff.mp value).1
          have low := fits.known_lt known
          omega
      exact relent_none differ lost (fits₂.unseen k far')
    case fresh => exact fits₂.fresh
    case far => exact fits₂.far
    case low =>
      intro k root known
      show (unfocusPlace place [n] moved k).1 < machine.next
      by_cases same : k = n
      · rw [same, at_top]
        exact Nat.lt_of_lt_of_le (fits.low n top known_n) kept₂.next
      · rw [off_top same]
        obtain ⟨_, now, found, _⟩ := spot_out known same
        exact fits₂.low k now found
    case twin =>
      intro k j rk rj known_k known_j soft_k soft_j same
      by_cases top_k : k = n
      · by_cases top_j : j = n
        · rw [top_k, top_j]
        · rw [top_k, at_top, off_top top_j] at same
          exact absurd same (top_apart known_j top_j)
      · by_cases top_j : j = n
        · rw [top_j, at_top, off_top top_k] at same
          exact absurd same.symm (top_apart known_k top_k)
        · rw [off_top top_k, off_top top_j] at same
          obtain ⟨_, now_k, found_k, _, _, frozen_k⟩ := spot_out known_k top_k
          obtain ⟨_, now_j, found_j, _⟩ := spot_out known_j top_j
          exact fits₂.one k j now_k now_j found_k found_j same (frozen_k.symm.trans soft_k)
    case regs =>
      intro x
      have turn := retold_agrees (fits₂.regs x)
      show Agrees _ _ _ machine.cells ((c.relent r n tb.shape args into judged).seen x)
        (if x = into then result else m.reg x)
      have value : ∀ v : Val, (if x = into then result else m.reg x) = v →
          Agrees (unfocusPlace place [n] moved)
            (relentTag place tag m n tb.shape b tb.level marks)
            (c.relent r n tb.shape args into judged) machine.cells
            (c.retold [n] tb.shape (judged.seen x)) v := fun v same => same ▸ turn
      dsimp only [Check.relent]
      by_cases here : x = into
      · rw [if_yes here, if_yes here]
        exact value _ (if_yes here)
      · rw [if_no here, if_no here]
        have turned := value _ (if_no here)
        have old := fits.regs x
        cases seen_x : c.seen x with
        | null => exact turned
        | plain => exact turned
        | gone => exact turned
        | root k =>
          rw [seen_x] at old
          dsimp only
          by_cases is_top : k = n
          · rw [if_yes is_top]
            refine ⟨Nat.lt_trans low_n high, ?_⟩
            rw [at_top, ← is_top]
            exact old.2
          · rw [if_no is_top]
            exact turned
        | item names u =>
          rw [seen_x] at old
          dsimp only
          by_cases mixed : names.any [n].contains = true
          · rw [if_yes mixed]
            by_cases safe : (names.all (fun j => j == n || c.calm args j) &&
                (!tb.shape.holds u || c.firm x ||
                  parted n (c.note r).way (c.note x).way)) = true
            · rw [if_yes safe]
              simp only [Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq,
                Bool.not_eq_true'] at safe
              obtain ⟨low, y, at_y, inside⟩ := old
              refine ⟨fun t among => Nat.lt_trans (low t among) high, y, at_y, ?_⟩
              rcases safe.2 with (shallow | firm) | side
              · exact inside_kept safe.1 shallow inside
              · exact inside_firm safe.1
                  (fits.firms x names u y firm (Or.inl seen_x) at_y (live_mixed safe.1))
              · exact inside_side safe.1 (side_out side at_y) inside
            · rw [if_no safe]
              trivial
          · rw [if_no mixed]
            exact turned
        | loose names u =>
          rw [seen_x] at old
          dsimp only
          by_cases mixed : names.any [n].contains = true
          · rw [if_yes mixed]
            by_cases safe : (names.all (fun j => j == n || c.calm args j) &&
                (!tb.shape.holds u || c.firm x ||
                  parted n (c.note r).way (c.note x).way)) = true
            · rw [if_yes safe]
              simp only [Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq,
                Bool.not_eq_true'] at safe
              obtain ⟨low, either⟩ := old
              refine ⟨fun t among => Nat.lt_trans (low t among) high, ?_⟩
              rcases either with hollow | ⟨y, at_y, inside⟩
              · exact Or.inl hollow
              · refine Or.inr ⟨y, at_y, ?_⟩
                rcases safe.2 with (shallow | firm) | side
                · exact inside_kept safe.1 shallow inside
                · exact inside_firm safe.1
                    (fits.firms x names u y firm (Or.inr seen_x) at_y (live_mixed safe.1))
                · exact inside_side safe.1 (side_out side at_y) inside
            · rw [if_no safe]
              trivial
          · rw [if_no mixed]
            exact turned
    case alive =>
      intro k root known
      show machine.alive (unfocusPlace place [n] moved k) = root.alive
      by_cases same : k = n
      · subst same
        rw [relent_top known_n] at known
        cases known
        rw [at_top]
        exact top_alive.trans alive_n.symm
      · rw [off_top same]
        obtain ⟨_, now, found, same_alive, _⟩ := spot_out known same
        rw [same_alive]
        exact fits₂.alive k now found
    case roots =>
      intro k root known alive soft_k
      rcases relent_root known with ⟨same, old, found, _, same_shape, _⟩ |
        ⟨differ, still, found⟩ |
        ⟨differ, _, other, now, found, same_alive, same_shape, _, same_frozen, _⟩
      · subst same
        rw [known_n] at found
        cases found
        rw [at_top, same_shape]
        rcases top_spot with rest | here
        · rw [relentTag_rest rest]
          exact top_tag
        · rw [here] at top_tag
          rw [known_b] at top_tag
          cases top_tag
          have new := relentTag_new (place := place) (tag := tag) (m := m) (n := k)
            (level := 0) (loud_of held_tag) held_tag rfl
          rw [here] at new
          rw [here]
          exact new
      · obtain ⟨old, _, found_old, alive_old, _, _, placed, values⟩ :=
          calm_root (kept_iff.mp still).1
        rw [found] at found_old
        cases found_old
        have old_tag := fits.roots k root found alive_old soft_k
        have marked := ((values _ _ rfl).1 old_tag).1
        rw [off_top differ, placed]
        exact relentTag_other (loud_of marked) marked (apart found differ)
      · have soft_now : now.frozen = false := same_frozen.symm.trans soft_k
        have tagged := fits₂.roots k now found (same_alive ▸ alive) soft_now
        rw [off_top differ, same_shape]
        refine relentTag_other (loud_of tagged) tagged ?_
        intro under
        exact other (fits₂.one k c.next now held found known_held
          (under.trans place_held.symm) soft_now)
    case tops =>
      intro x t known
      show machine.alive x = true ∧ _
      rcases relentTag_cases known with ⟨rest, was⟩ |
        ⟨_, inner, marked, under, shape⟩ | ⟨_, inner, marked, apart_b, shape⟩
      · obtain ⟨t', known', top_x, _⟩ := rest_top rest
        rw [was] at known'
        cases known'
        obtain ⟨_, unframed, level, _⟩ := fits.tops x t was
        exact ⟨(quiet rest).2.1, unframed, level, n, final_live_top, at_top.trans top_x.symm⟩
      · obtain ⟨alive, unframed, level, _⟩ := fits₂.tops x inner marked
        rw [shape]
        refine ⟨alive, fun framed => unframed (Or.inl framed), ?_, n, final_live_top, at_top⟩
        intro deep
        have both : inner.level + tb.level = 0 := deep
        have here : x = b := (level (by omega)).trans under
        have first : b = place n := ((fits.tops b tb known_b).2.2.1 (by omega)).trans top_b
        exact here.trans first
      · obtain ⟨alive, unframed, level, j, live_j, here⟩ := fits₂.tops x inner marked
        rw [shape]
        have other : j ≠ c.next := fun new => apart_b (by rw [← here, new, place_held])
        have differ : j ≠ n := by
          intro same
          obtain ⟨root_j, found_j, _⟩ := live_j
          rw [same, absent_n] at found_j
          cases found_j
        refine ⟨alive, fun framed => unframed (Or.inl framed), level, j,
          final_live_out live_j other differ, ?_⟩
        rw [off_top differ]
        exact here
    case down =>
      intro x t i u known own
      show (machine.cells x i).Nodup ∧ ∀ y ∈ machine.cells x i, _
      rcases relentTag_cases known with ⟨rest, was⟩ |
        ⟨_, inner, marked, under, shape⟩ | ⟨_, inner, marked, apart_b, shape⟩
      · obtain ⟨t', known', top_x, _⟩ := rest_top rest
        rw [was] at known'
        cases known'
        rw [(quiet rest).1]
        obtain ⟨nodup, kids⟩ := fits.down x t i u was own
        refine ⟨nodup, fun y inside => ?_⟩
        have kid := kids y inside
        rcases rest_kid rest was own inside with rest_y | here
        · rw [relentTag_rest rest_y]
          exact kid
        · rw [here] at kid
          rw [known_b] at kid
          cases kid
          rw [here, relentTag_new (loud_of held_tag) held_tag rfl, top_x]
          show some (⟨place n, u, 0 + (t.level + 1)⟩ : Tag) = _
          rw [Nat.zero_add]
      · rw [shape] at own
        obtain ⟨nodup, kids⟩ := fits₂.down x inner i u marked own
        refine ⟨nodup, fun y inside => ?_⟩
        have kid := kids y inside
        rw [relentTag_new (loud_of kid) kid under, shape]
        have level : inner.level + 1 + tb.level = inner.level + tb.level + 1 := by omega
        show some (⟨place n, u, inner.level + 1 + tb.level⟩ : Tag) = _
        rw [level]
      · rw [shape] at own
        obtain ⟨nodup, kids⟩ := fits₂.down x inner i u marked own
        refine ⟨nodup, fun y inside => ?_⟩
        have kid := kids y inside
        rw [shape]
        exact relentTag_other (loud_of kid) kid apart_b
    case sole =>
      intro x x' t t' i i' u u' y known known' own own' inside inside'
      have inside_now : y ∈ machine.cells x i := inside
      have inside_now' : y ∈ machine.cells x' i' := inside'
      -- A part the judged call knows of has the shape the caller holds it for.
      have marked_of : ∀ {z : Blk} {tz : Tag},
          relentTag place tag m n tb.shape b tb.level marks z = some tz →
          ¬restOf place tag m [n] tb.shape b z →
          ∃ inner, marks z = some inner ∧ tz.shape = inner.shape := by
        intro z tz known_z loud
        rcases relentTag_cases known_z with ⟨rest, _⟩ | ⟨_, inner, marked, _, shape⟩ |
          ⟨_, inner, marked, _, shape⟩
        · exact absurd rest loud
        · exact ⟨inner, marked, by rw [shape]⟩
        · exact ⟨inner, marked, by rw [shape]⟩
      -- What an owning part outside the block points at is not what an owning part the
      -- judged call knows of points at.
      have crossed : ∀ {z z' : Blk} {tz tz' : Tag} {j j' : Nat} {w w' : Shape},
          restOf place tag m [n] tb.shape b z → tag z = some tz →
          tz.shape.part j = some (.own w) → y ∈ m.cells z j → marks z' = some tz' →
          tz'.shape.part j' = some (.own w') → y ∈ machine.cells z' j' → False := by
        intro z z' tz tz' j j' w w' rest was part among marked part' among'
        have kid' := (fits₂.down z' tz' j' w' marked part').2 y among'
        rcases rest_kid rest was part among with rest_y | here
        · exact loud_of kid' rest_y
        · rw [here, held_tag] at kid'
          cases kid'
      by_cases rest : restOf place tag m [n] tb.shape b x
      · rw [relentTag_rest rest] at known
        rw [(quiet rest).1] at inside_now
        by_cases rest' : restOf place tag m [n] tb.shape b x'
        · rw [relentTag_rest rest'] at known'
          rw [(quiet rest').1] at inside_now'
          exact fits.sole x x' t t' i i' u u' y known known' own own' inside_now inside_now'
        · obtain ⟨inner', marked', shape'⟩ := marked_of known' rest'
          exact (crossed rest known own inside_now marked' (shape' ▸ own') inside_now').elim
      · obtain ⟨inner, marked, shape⟩ := marked_of known rest
        by_cases rest' : restOf place tag m [n] tb.shape b x'
        · rw [relentTag_rest rest'] at known'
          rw [(quiet rest').1] at inside_now'
          exact (crossed rest' known' own' inside_now' marked (shape ▸ own) inside_now).elim
        · obtain ⟨inner', marked', shape'⟩ := marked_of known' rest'
          exact fits₂.sole x x' inner inner' i i' u u' y marked marked' (shape ▸ own)
            (shape' ▸ own') inside inside'
    case up =>
      intro y t known deep
      rcases relentTag_cases known with ⟨rest, was⟩ |
        ⟨_, inner, marked, under, shape⟩ | ⟨_, inner, marked, apart_b, shape⟩
      · obtain ⟨t', known', top_y, none⟩ := rest_top rest
        rw [was] at known'
        cases known'
        obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ := fits.up y t was deep
        have rest_x : restOf place tag m [n] tb.shape b x := by
          refine rest_of known_x (same_top.trans top_y) ?_
          rintro ⟨w, under_w⟩
          obtain ⟨tx', known_x', shape_x', _⟩ := below under_w
          rw [known_x] at known_x'
          cases known_x'
          exact none ⟨_, .down under_w (shape_x' ▸ part) inside⟩
        refine ⟨x, tx, i, ?_, same_top, above, part, ?_⟩
        · rw [relentTag_rest rest_x]
          exact known_x
        · show y ∈ machine.cells x i
          rw [(quiet rest_x).1]
          exact inside
      · by_cases first : inner.level = 0
        · -- The block itself: the part that owns it is outside the block.
          have here : y = b := ((fits₂.tops y inner marked).2.2.1 first).trans under
          rw [here] at marked
          rw [held_tag] at marked
          cases marked
          have deep_old : tb.level ≠ 0 := by
            rw [shape] at deep
            have both : 0 + tb.level ≠ 0 := deep
            omega
          obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ :=
            fits.up b tb known_b deep_old
          have rest_x : restOf place tag m [n] tb.shape b x := by
            refine rest_of known_x (same_top.trans top_b) ?_
            rintro ⟨w, under_w⟩
            obtain ⟨tx', known_x', _, _, deeper, _⟩ := below under_w
            rw [known_x] at known_x'
            cases known_x'
            omega
          rw [shape, here]
          refine ⟨x, tx, i, ?_, same_top.trans top_b, ?_, part, ?_⟩
          · rw [relentTag_rest rest_x]
            exact known_x
          · show tx.level + 1 = 0 + tb.level
            omega
          · show b ∈ machine.cells x i
            rw [(quiet rest_x).1]
            exact inside
        · obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ :=
            fits₂.up y inner marked first
          rw [shape]
          refine ⟨x, _, i, relentTag_new (loud_of known_x) known_x (same_top.trans under), rfl,
            ?_, part, inside⟩
          show tx.level + tb.level + 1 = inner.level + tb.level
          omega
      · have deep_inner : inner.level ≠ 0 := by
          rw [shape] at deep
          exact deep
        obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ :=
          fits₂.up y inner marked deep_inner
        rw [shape]
        exact ⟨x, tx, i, relentTag_other (loud_of known_x) known_x (by
          rw [same_top]
          exact apart_b), same_top, above, part, inside⟩
    case owned =>
      intro x alive unframed
      by_cases rest : restOf place tag m [n] tb.shape b x
      · obtain ⟨t, known, _⟩ := rest_top rest
        exact ⟨t, by rw [relentTag_rest rest]; exact known⟩
      · have out : ¬focusFrame frame place tag m [n] tb.shape b x := by
          intro framed
          rcases framed with framed | other
          · exact unframed framed
          · exact rest other
        obtain ⟨inner, marked⟩ := fits₂.owned x alive out
        by_cases under : inner.top = b
        · exact ⟨_, relentTag_new rest marked under⟩
        · exact ⟨_, relentTag_other rest marked under⟩
    case srcs =>
      intro k root known j among
      show j < judged.next
      rcases relent_root known with ⟨same, old, found, _, _, _, _, _, _, same_srcs, _⟩ |
        ⟨_, _, found⟩ | ⟨_, _, _, now, found, _, _, _, _, _, _, same_srcs, _⟩
      · rw [same_srcs] at among
        exact Nat.lt_trans (fits.srcs n old found j among) high
      · exact Nat.lt_trans (fits.srcs k root found j among) high
      · rw [same_srcs] at among
        exact names_low (fun i among_i => fits₂.srcs k now found i among_i) j among
    case looks =>
      intro x t i u k root known look found_k here sound y inside
      have inside_now : y ∈ machine.cells x i := inside
      rcases relentTag_cases known with ⟨rest, was⟩ |
        ⟨_, inner, marked, under, shape⟩ | ⟨_, inner, marked, apart_b, shape⟩
      · -- Outside the block: the root is the root whose value was lent in part.
        obtain ⟨t', known', top_x, _⟩ := rest_top rest
        rw [was] at known'
        cases known'
        have same : k = n := by
          apply Classical.byContradiction
          intro differ
          rw [off_top differ] at here
          exact top_apart found_k differ (top_x.symm.trans here.symm)
        subst same
        rw [relent_top known_n] at found_k
        cases found_k
        have both : (top.stale || !top.srcs.all (c.calm args)) = false := sound
        simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at both
        rw [(quiet rest).1] at inside_now
        exact inside_back (fun j among => List.all_eq_true.mp both.2 j among)
          (fits.looks x t i u k top was look known_n top_x.symm both.1 y inside_now)
      · -- Under the block there are no looks.
        rw [shape] at look
        obtain ⟨j, root_j, found_j, _, here_j, below_j⟩ :=
          fits₂.tag_under inner.level marked rfl
        have same := fits₂.one j c.next root_j held found_j known_held
          (here_j.trans (under.trans place_held.symm)) (fits₂.top_soft marked found_j here_j)
        subst same
        rw [known_held] at found_j
        cases found_j
        have has := below_j.has_looks (Shape.part_look_has look)
        rw [shape_held, plain] at has
        cases has
      · rw [shape] at look here
        have differ : k ≠ n := by
          intro same
          rw [same, at_top] at here
          exact apart_b (not_top marked here.symm)
        rw [off_top differ] at here
        rcases relent_root found_k with ⟨same, _⟩ | ⟨_, still, found⟩ |
          ⟨_, _, other, now, found, _, _, _, _, _, _, same_srcs, clean⟩
        · exact absurd same differ
        · obtain ⟨is_calm, root', found', all_calm⟩ := kept_iff.mp still
          rw [found] at found'
          cases found'
          obtain ⟨old, _, found_old, _, _, _, placed, values⟩ := calm_root is_calm
          rw [found] at found_old
          cases found_old
          rw [placed] at here
          have tagged := (values x inner here.symm).2 marked
          rw [((values x inner here.symm).1 tagged).2] at inside_now
          exact inside_back all_calm
            (fits.looks x inner i u k root tagged look found here sound y inside_now)
        · obtain ⟨stale_off, apart_n⟩ := clean sound
          rw [same_srcs]
          exact inside_turn
            (fun mixed => by
              obtain ⟨j, among_j, is_top⟩ := any_has.mp mixed
              rw [List.mem_singleton.mp is_top] at among_j
              exact apart_n among_j)
            (fits₂.looks x inner i u k now marked look found here stale_off y inside)
    case sized =>
      intro x t known
      show t.shape.width ≤ machine.size x
      rcases relentTag_cases known with ⟨rest, was⟩ |
        ⟨_, inner, marked, _, shape⟩ | ⟨_, inner, marked, _, shape⟩
      · rw [kept₂.sizes x (fits.tag_low was)]
        exact fits.sized x t was
      · rw [shape]
        exact fits₂.sized x inner marked
      · rw [shape]
        exact fits₂.sized x inner marked
    case choice =>
      intro x t known
      show t.shape.Chosen (machine.cells x)
      rcases relentTag_cases known with ⟨rest, was⟩ |
        ⟨_, inner, marked, _, shape⟩ | ⟨_, inner, marked, _, shape⟩
      · rw [(quiet rest).1]
        exact fits.choice x t was
      · rw [shape]
        exact fits₂.choice x inner marked
      · rw [shape]
        exact fits₂.choice x inner marked
    case choices =>
      intro k root u y known frozen under
      obtain ⟨_, _, old, found_old, frozen_old, shape_old, at_place⟩ := frozen_was known frozen
      rw [← shape_old, at_place] at under
      exact fits.choices_kept outer found_old frozen_old under
    case empties =>
      intro k root known alive soft_k e among_e
      show machine.cells (unfocusPlace place [n] moved k) e = []
      rcases relent_root known with ⟨_, _, _, _, _, _, _, _, hollow, _⟩ |
        ⟨differ, still, found⟩ |
        ⟨differ, _, _, now, found, same_alive, _, _, same_frozen, _, same_empty, _⟩
      · rw [hollow] at among_e
        cases among_e
      · obtain ⟨old, _, found_old, _, _, _, placed, values⟩ := calm_root (kept_iff.mp still).1
        rw [found] at found_old
        cases found_old
        rw [off_top differ, placed]
        have old_tag := fits.roots k root found alive soft_k
        rw [((values _ _ rfl).1 old_tag).2]
        exact fits.empties k root found alive soft_k e among_e
      · rw [off_top differ]
        exact fits₂.empties k now found (same_alive ▸ alive) (same_frozen.symm.trans soft_k) e
          (same_empty ▸ among_e)
    case outside =>
      intro x framed
      exact fits₂.outside x (Or.inl framed)
    case lents =>
      intro k root known lent soft_k
      rcases relent_root known with ⟨same, old, found, _, _, same_lent, same_frozen, _⟩ |
        ⟨differ, still, found⟩ |
        ⟨differ, _, other, now, found, _, _, same_lent, same_frozen, _⟩
      · rw [same, at_top]
        exact fits.lents n old found (same_lent ▸ lent) (same_frozen.symm.trans soft_k)
      · obtain ⟨_, _, _, _, _, _, placed, _⟩ := calm_root (kept_iff.mp still).1
        rw [off_top differ, placed]
        exact fits.lents k root found lent soft_k
      · have soft_now : now.frozen = false := same_frozen.symm.trans soft_k
        obtain ⟨form, is_guest⟩ := fits₂.lents k now found (same_lent ▸ lent) soft_now
        rw [off_top differ]
        have not_b : moved k ≠ b := fun same =>
          other (fits₂.one k c.next now held found known_held (same.trans place_held.symm)
            soft_now)
        exact ⟨form, focusGuest_out not_b is_guest⟩
    case guests =>
      intro x shape lent
      obtain ⟨k, old, found, there, alive, is_lent, same_shape, is_cold⟩ :=
        fits.guests x shape lent
      by_cases same : k = n
      · subst same
        rw [known_n] at found
        cases found
        exact ⟨k, _, relent_top known_n, at_top.trans there, alive, is_lent, same_shape,
          is_cold⟩
      · have not_b : x ≠ b := by
          rw [← there]
          exact apart found same
        have off : ¬∃ j ∈ [n], x = place j := by
          rintro ⟨j, among, here⟩
          exact same (List.mem_singleton.mp
            (fits.top_one living soft_all found among (there.trans here)))
        have lent_inner : focusGuest guest place [n] tb.shape b x = some shape :=
          (focusGuest_off not_b off).trans lent
        obtain ⟨j, now, found_j, there_j, alive_j, lent_j, shape_j, cold_j⟩ :=
          fits₂.guests x shape lent_inner
        have other : j ≠ c.next := fun new => not_b (by rw [← there_j, new, place_held])
        have differ : j ≠ n := by
          intro top_j
          rw [top_j, absent_n] at found_j
          cases found_j
        by_cases still : c.kept args j = true
        · obtain ⟨root_j, _, known_j, _, _, _, placed, _⟩ := calm_root (kept_iff.mp still).1
          have one := (fits.one k j old root_j found known_j
            (placed.symm.trans (there_j.trans there.symm)).symm is_cold).symm
          subst one
          rw [found] at known_j
          cases known_j
          refine ⟨j, old, ?_, ?_, alive, is_lent, same_shape, is_cold⟩
          · rw [relent_kept differ still]
            exact found
          · rw [off_top differ]
            exact there_j
        · refine ⟨j, _, relent_lost differ (lost_of still) other found_j, ?_, alive_j, lent_j,
            shape_j, cold_j⟩
          rw [off_top differ]
          exact there_j
    case named =>
      intro k root i known role
      rcases relent_root known with ⟨same, old, found, _, same_shape, _, _, same_param, _⟩ |
        ⟨differ, still, found⟩ |
        ⟨differ, _, _, now, found, _, same_shape, _, _, same_param, _⟩
      · rw [same, at_top, same_shape]
        exact fits.named n old i found (same_param ▸ role)
      · obtain ⟨_, _, _, _, _, _, placed, _⟩ := calm_root (kept_iff.mp still).1
        rw [off_top differ, placed]
        exact fits.named k root i found role
      · rw [off_top differ, same_shape]
        exact fits₂.named k now i found (same_param ▸ role)
    case views =>
      intro k root known frozen
      obtain ⟨_, lent, old, found_old, frozen_old, shape_old, at_place⟩ :=
        frozen_was known frozen
      obtain ⟨_, kinds⟩ := fits.view_kept outer found_old frozen_old
      refine ⟨lent, ?_⟩
      rw [← shape_old, at_place]
      exact kinds
    case gazes =>
      intro k root u y i s known frozen sound under look z inside
      have inside_now : z ∈ machine.cells y i := inside
      obtain ⟨differ, _, old, found_old, frozen_old, shape_old, at_place⟩ :=
        frozen_was known frozen
      rcases relent_root known with ⟨same, _⟩ | ⟨_, still, found⟩ |
        ⟨_, _, other, now, found, _, same_shape, _, same_frozen, _, _, same_srcs, clean⟩
      · exact absurd same differ
      · obtain ⟨is_calm, root', found', all_calm⟩ := kept_iff.mp still
        rw [found] at found'
        cases found'
        have under_old : Under machine.cells root.shape (place k) u y := by
          rw [← at_place]
          exact under
        exact inside_back all_calm
          (fits.gaze_kept outer found frozen sound under_old look z inside_now)
      · obtain ⟨stale_off, apart_n⟩ := clean sound
        have under_now : Under machine.cells now.shape (moved k) u y := by
          rw [← same_shape, ← off_top differ]
          exact under
        rw [same_srcs]
        exact inside_turn
          (fun mixed => by
            obtain ⟨j, among_j, is_top⟩ := any_has.mp mixed
            rw [List.mem_singleton.mp is_top] at among_j
            exact apart_n among_j)
          (fits₂.gazes k now u y i s found (same_frozen.symm.trans frozen) stale_off under_now
            look z inside_now)
    case firms =>
      intro x names u y firm seen value living_fin
      have other : x ≠ into := by
        intro here
        simp [Check.relent, here] at firm
      have value_m : m.reg x = .ptr y := by simpa [other] using value
      have unnamed_same : ∀ {olds : List Nat}, c.next ∉ olds →
          olds.flatMap (c.unnamed [n]) = olds := by
        intro olds absent
        induction olds with
        | nil => rfl
        | cons head rest ih =>
          have differ : head ≠ c.next := fun same => absent (by simp [same])
          have rest_out : c.next ∉ rest := fun inside => absent (List.mem_cons_of_mem _ inside)
          simp [Check.unnamed, differ, ih rest_out]
      -- What the judged state holds for firm is firm for the caller.
      have told_way : c.told judged x = true →
          (c.retold [n] tb.shape (judged.seen x) = .item names u ∨
            c.retold [n] tb.shape (judged.seen x) = .loose names u) →
          ∃ t ∈ names, ∃ root, (c.relent r n tb.shape args into judged).root t = some root ∧
            Firm machine.cells root.shape (unfocusPlace place [n] moved t) u y := by
        intro on said
        unfold Check.told at on
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at on
        obtain ⟨firm_j, off_block⟩ := on
        have old : ∃ olds, (judged.seen x = .item olds u ∨ judged.seen x = .loose olds u) ∧
            ¬olds.any [n].contains = true ∧ names = olds := by
          cases was : judged.seen x with
          | null => simp [was, Check.retold] at said
          | plain => simp [was, Check.retold] at said
          | gone => simp [was, Check.retold] at said
          | root j =>
            rw [was] at said off_block
            dsimp only [Check.retold] at said
            have differ : j ≠ c.next := by
              intro same
              simp [Seen.points, same] at off_block
            rw [if_no differ] at said
            by_cases is_top : [n].contains j = true
            · rw [if_yes is_top] at said
              rcases said with wrong | wrong <;> cases wrong
            · rw [if_no is_top] at said
              rcases said with wrong | wrong <;> cases wrong
          | item olds t =>
            rw [was] at said off_block
            dsimp only [Check.retold] at said
            have absent : c.next ∉ olds := by
              intro inside
              simp [Seen.points, inside] at off_block
            by_cases mixed : olds.any [n].contains = true
            · rw [if_yes mixed] at said
              rcases said with wrong | wrong <;> cases wrong
            · rw [if_no mixed, unnamed_same absent] at said
              rcases said with same | wrong
              · cases same
                exact ⟨_, Or.inl rfl, mixed, rfl⟩
              · cases wrong
          | loose olds t =>
            rw [was] at said off_block
            dsimp only [Check.retold] at said
            have absent : c.next ∉ olds := by
              intro inside
              simp [Seen.points, inside] at off_block
            by_cases mixed : olds.any [n].contains = true
            · rw [if_yes mixed] at said
              rcases said with wrong | wrong <;> cases wrong
            · rw [if_no mixed, unnamed_same absent] at said
              rcases said with wrong | same
              · cases wrong
              · cases same
                exact ⟨_, Or.inr rfl, mixed, rfl⟩
        obtain ⟨olds, seen_j, mixed, same_names⟩ := old
        subst same_names
        have out : ∀ j ∈ names, j ≠ n := fun j among same =>
          mixed (any_has.mpr ⟨j, among, by rw [same]; exact self_top⟩)
        have live_judged : ∀ j ∈ names, judged.Live j := by
          intro j among
          obtain ⟨root, known, alive⟩ := living_fin j among
          obtain ⟨_, now, found, same_alive, _⟩ := spot_out known (out j among)
          exact ⟨now, found, same_alive ▸ alive⟩
        obtain ⟨j, among, root_j, found_j, way⟩ :=
          fits₂.firms x names u y firm_j seen_j value live_judged
        obtain ⟨root, known, _⟩ := living_fin j among
        obtain ⟨differ, _⟩ := spot_out known (out j among)
        obtain ⟨fin, found_fin, _, shape_fin, _⟩ := final_of found_j differ (out j among)
        refine ⟨j, among, fin, found_fin, ?_⟩
        rw [shape_fin, off_top (out j among)]
        exact way
      -- A look the caller held for firm into the value of the root or into calm values.
      have kept_way : ∀ {olds : List Nat}, c.firm x = true →
          (c.seen x = .item olds u ∨ c.seen x = .loose olds u) →
          (∀ j ∈ olds, j = n ∨ c.calm args j = true) → names = olds →
          ∃ t ∈ names, ∃ root, (c.relent r n tb.shape args into judged).root t = some root ∧
            Firm machine.cells root.shape (unfocusPlace place [n] moved t) u y := by
        intro olds on was all same_names
        subst same_names
        have live_old : ∀ t ∈ names, c.Live t := by
          intro t among
          rcases all t among with same | is_calm
          · rw [same]
            exact ⟨top, known_n, alive_n⟩
          · exact (calm_iff.mp is_calm).1
        obtain ⟨t, among, root_t, found_t, way⟩ := fits.firms x names u y on was value_m live_old
        rcases all t among with same | is_calm
        · subst same
          rw [known_n] at found_t
          cases found_t
          refine ⟨t, among, _, relent_top known_n, ?_⟩
          rw [at_top]
          exact (fits.firm_split known_n alive_n soft known_b kept₂ way).1
        · have differ := calm_other is_calm
          obtain ⟨root, now, known_t, alive_t, found_now, _, placed, shape_now, _, values⟩ :=
            calm_full is_calm
          rw [found_t] at known_t
          cases known_t
          obtain ⟨fin, found_fin, _, shape_fin, _⟩ :=
            final_of found_now (Nat.ne_of_lt (fits.known_lt found_t)) differ
          refine ⟨t, among, fin, found_fin, ?_⟩
          rw [shape_fin, shape_now, off_top differ, placed]
          refine way.keep ?_
          intro v z i above _ w inside
          by_cases soft_t : root_t.frozen = false
          · obtain ⟨tz, known_z, _, top_z⟩ := fits.firm_tag found_t alive_t soft_t above
            rw [((values z tz top_z).1 known_z).2]
            exact inside
          · have frozen : root_t.frozen = true := by simpa using soft_t
            rcases (fits.views t root_t found_t frozen).2 with framed | pinned
            · rw [frame_cells z (framed _ _ above.under).1]
              exact inside
            · rw [outer.still v z (pinned.under above.under)]
              exact inside
      dsimp only [Check.relent] at firm seen
      rw [if_no other] at firm seen
      cases was : c.seen x with
      | null =>
        rw [was] at firm seen
        exact told_way firm seen
      | plain =>
        rw [was] at firm seen
        exact told_way firm seen
      | gone =>
        rw [was] at firm seen
        exact told_way firm seen
      | root k =>
        rw [was] at firm seen
        dsimp only at firm seen
        by_cases is_top : k = n
        · rw [if_yes is_top] at firm
          cases firm
        · rw [if_no is_top] at firm seen
          exact told_way firm seen
      | item olds t =>
        rw [was] at firm seen
        dsimp only at firm seen
        by_cases mixed : olds.any [n].contains = true
        · rw [if_yes mixed] at firm seen
          by_cases fine : (olds.all (fun j => j == n || c.calm args j) &&
              (!tb.shape.holds t || c.firm x ||
                parted n (c.note r).way (c.note x).way)) = true
          · rw [if_yes fine] at seen
            simp only [Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq] at fine
            rcases seen with same | wrong
            · cases same
              exact kept_way firm (Or.inl was) fine.1 rfl
            · cases wrong
          · rw [if_no fine] at seen
            rcases seen with wrong | wrong <;> cases wrong
        · rw [if_no mixed] at firm seen
          exact told_way firm seen
      | loose olds t =>
        rw [was] at firm seen
        dsimp only at firm seen
        by_cases mixed : olds.any [n].contains = true
        · rw [if_yes mixed] at firm seen
          by_cases fine : (olds.all (fun j => j == n || c.calm args j) &&
              (!tb.shape.holds t || c.firm x ||
                parted n (c.note r).way (c.note x).way)) = true
          · rw [if_yes fine] at seen
            simp only [Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq] at fine
            rcases seen with wrong | same
            · cases wrong
            · cases same
              exact kept_way firm (Or.inr was) fine.1 rfl
          · rw [if_no fine] at seen
            rcases seen with wrong | wrong <;> cases wrong
        · rw [if_no mixed] at firm seen
          exact told_way firm seen
    case notes =>
      have at_n : unfocusPlace place [n] moved n = place n := at_top
      -- What a part of the block of the root owns outside the lent block it still owns.
      have below_n : ∀ {j : Nat} {y : Blk}, Below m.cells top.shape (place n) j y →
          (∀ {z z' : Blk} {i : Nat} {w v t : Shape}, Under m.cells tb.shape b w z →
            w.part i = some (.own v) → z' ∈ m.cells z i → Under m.cells v z' t y → False) →
          Below machine.cells top.shape (place n) j y := by
        intro j y below_y far
        refine below_y.along fun u z i v z' t above part inside later => ?_
        obtain ⟨tz, known_z, shape_z, top_z⟩ :=
          fits.under_root known_n alive_n soft above
        by_cases under : ∃ w, Under m.cells tb.shape b w z
        · obtain ⟨w, under_w⟩ := under
          obtain ⟨tz', known_z', shape_z', _⟩ := below under_w
          rw [known_z] at known_z'
          cases known_z'
          exact (far under_w (shape_z' ▸ shape_z.symm ▸ part) inside later).elim
        · rw [(quiet (rest_of known_z top_z under)).1]
          exact inside
      -- A block of a shape that cannot be deeper than the lent block is not under it.
      have shallow_far : ∀ {x : Nat} {j : Nat} {y : Blk}, c.outside n tb.shape args x = true →
          m.reg x = .ptr y → Below m.cells top.shape (place n) j y →
          ∀ {z z' : Blk} {i : Nat} {w v t : Shape}, Under m.cells tb.shape b w z →
            w.part i = some (.own v) → z' ∈ m.cells z i → Under m.cells v z' t y → False := by
        intro x j y out value_x below_y z z' i w v t under_z part inside later
        obtain ⟨t', under_y⟩ := below_y.under
        have looked : ∃ names u, (∀ t ∈ names, t = n ∨ c.calm args t = true) ∧
            tb.shape.holds u = false ∧ Inside place tag c m.cells names u y := by
          have agree := fits.regs x
          unfold Check.outside at out
          cases seen_x : c.seen x with
          | item names u =>
            rw [seen_x] at agree
            simp only [seen_x, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq,
              Bool.not_eq_true'] at out
            obtain ⟨_, y', at_y, inside_y⟩ := agree
            rw [value_x] at at_y
            cases at_y
            exact ⟨names, u, out.1, out.2, inside_y⟩
          | loose names u =>
            rw [seen_x] at agree
            simp only [seen_x, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq,
              Bool.not_eq_true'] at out
            obtain ⟨_, either⟩ := agree
            rcases either with nothing | ⟨y', at_y, inside_y⟩
            · rw [value_x] at nothing
              cases nothing
            · rw [value_x] at at_y
              cases at_y
              exact ⟨names, u, out.1, out.2, inside_y⟩
          | _ => simp [seen_x] at out
        obtain ⟨names, u, all, shallow, inside_y⟩ := looked
        obtain ⟨t0, _, within⟩ := inside_y (live_mixed all)
        have shape_u := fits.one_shape within known_n alive_n soft under_y
        obtain ⟨ty, known_y, shape_y, _⟩ := fits.under_root known_n alive_n soft under_y
        obtain ⟨tz, known_z, shape_z, _, deep_z, _⟩ := below under_z
        have kid := (fits.down z tz i v known_z (shape_z.symm ▸ part)).2 z' inside
        obtain ⟨ty', known_y', shape_y', _, deep_y, _⟩ := fits.forest.under kid later
        rw [known_y] at known_y'
        cases known_y'
        rcases under_holds (Under.trans (.down under_z part inside) later) with
          ⟨_, here⟩ | deeper
        · rw [here, known_b] at known_y
          cases known_y
          have low : tz.level + 1 ≤ tb.level := deep_y
          omega
        · rw [← shape_y', shape_y, ← shape_u, shallow] at deeper
          cases deeper
      -- The block of the root is outside the lent block when a part of it owns that block.
      have cells_n : within n (c.note r).way = true →
          machine.cells (place n) = m.cells (place n) := by
        intro speaks
        obtain ⟨i, way⟩ := within_some speaks
        have deep := fits.below_deep known_n alive_n soft
          (fits.notes.ways r n i b top way value_r known_n alive_n)
        rcases top_spot with rest | here
        · exact (quiet rest).1
        · exact absurd here.symm deep
      have note_at : ∀ {x : Nat}, x ≠ into →
          (if x = into then result else m.reg x) = m.reg x := fun other => if_no other
      have ways_of : ∀ {x k j : Nat},
          ((c.relent r n tb.shape args into judged).note x).way = some (k, j) → x ≠ into ∧
            ((k = n ∧ (c.note x).way = some (n, j) ∧
              (parted n (c.note r).way (c.note x).way = true ∨
                c.outside n tb.shape args x = true)) ∨
            (k ≠ n ∧ k ≠ c.next ∧ (judged.note x).way = some (k, j))) := by
        intro x k j found
        dsimp only [Check.relent] at found
        by_cases here : x = into
        · rw [if_yes here] at found
          cases found
        · rw [if_no here] at found
          refine ⟨here, ?_⟩
          dsimp only at found
          by_cases fine : (parted n (c.note r).way (c.note x).way ||
              (c.outside n tb.shape args x && within n (c.note x).way)) = true
          · rw [if_yes fine] at found
            simp only [Bool.or_eq_true, Bool.and_eq_true] at fine
            rcases fine with side | ⟨out, speaks⟩
            · obtain ⟨_, j', _, second, _⟩ := parted_some side
              rw [second] at found
              cases found
              exact Or.inl ⟨rfl, second, Or.inl side⟩
            · obtain ⟨j', way⟩ := within_some speaks
              rw [way] at found
              cases found
              exact Or.inl ⟨rfl, way, Or.inr out⟩
          · rw [if_no fine] at found
            obtain ⟨was, off⟩ := Note.way_left found
            simp only [Bool.or_eq_false_iff, beq_eq_false_iff_ne] at off
            exact Or.inr ⟨off.1, off.2, was⟩
      have cames_of : ∀ {x k j : Nat},
          ((c.relent r n tb.shape args into judged).note x).came = some (k, j) → x ≠ into ∧
            ((k = n ∧ (c.note x).came = some (n, j) ∧ within n (c.note r).way = true) ∨
            (k ≠ n ∧ k ≠ c.next ∧ (judged.note x).came = some (k, j))) := by
        intro x k j found
        dsimp only [Check.relent] at found
        by_cases here : x = into
        · rw [if_yes here] at found
          cases found
        · rw [if_no here] at found
          refine ⟨here, ?_⟩
          dsimp only at found
          by_cases fine : (within n (c.note r).way && within n (c.note x).came) = true
          · rw [if_yes fine] at found
            simp only [Bool.and_eq_true] at fine
            obtain ⟨j', came⟩ := within_some fine.2
            rw [came] at found
            cases found
            exact Or.inl ⟨rfl, came, fine.1⟩
          · rw [if_no fine] at found
            obtain ⟨was, off⟩ := Note.came_left found
            simp only [Bool.or_eq_false_iff, beq_eq_false_iff_ne] at off
            exact Or.inr ⟨off.1, off.2, was⟩
      constructor
      case low_way =>
        intro x k j found
        rcases (ways_of found).2 with ⟨same, _⟩ | ⟨_, _, was⟩
        · rw [same]
          exact Nat.lt_trans low_n high
        · exact fits₂.notes.low_way x k j was
      case low_came =>
        intro x k j found
        rcases (cames_of found).2 with ⟨same, _⟩ | ⟨_, _, was⟩
        · rw [same]
          exact Nat.lt_trans low_n high
        · exact fits₂.notes.low_came x k j was
      case ways =>
        intro x k j y root found value known alive
        obtain ⟨other, either⟩ := ways_of found
        rcases either with ⟨same, way, how⟩ | ⟨differ, _, was⟩
        · subst same
          rw [relent_top known_n] at known
          cases known
          have value_m : m.reg x = .ptr y := (note_at other).symm.trans value
          have below_y := fits.notes.ways x k j y top way value_m known_n alive_n
          rw [at_n]
          rcases how with side | out
          · refine below_n below_y fun under_z part inside later => ?_
            exact side_out side value_m ⟨_, Under.trans (.down under_z part inside) later⟩
          · exact below_n below_y (shallow_far out value_m below_y)
        · obtain ⟨_, now, found_now, same_alive, same_shape, _⟩ := spot_out known differ
          rw [off_top differ, same_shape]
          exact fits₂.notes.ways x k j y now was value found_now (same_alive ▸ alive)
      case cames =>
        intro x k j root found some_value known alive
        obtain ⟨other, either⟩ := cames_of found
        show machine.cells (unfocusPlace place [n] moved k) j ≠ []
        rcases either with ⟨same, came, speaks⟩ | ⟨differ, _, was⟩
        · subst same
          have value_m : m.reg x ≠ .null := fun nothing =>
            some_value ((note_at other).trans nothing)
          rw [at_n, cells_n speaks]
          exact fits.notes.cames x k j top came value_m known_n alive_n
        · obtain ⟨_, now, found_now, same_alive, _⟩ := spot_out known differ
          rw [off_top differ]
          exact fits₂.notes.cames x k j now was some_value found_now (same_alive ▸ alive)
      case fulls =>
        intro k root j known alive inside
        show machine.cells (unfocusPlace place [n] moved k) j ≠ []
        by_cases same : k = n
        · subst same
          rw [relent_top known_n] at known
          cases known
          have inside' : j ∈ (if within k (c.note r).way = true then top.full else []) := inside
          by_cases speaks : within k (c.note r).way = true
          · rw [if_yes speaks] at inside'
            rw [at_n, cells_n speaks]
            exact fits.notes.fulls k top j known_n alive_n inside'
          · rw [if_no speaks] at inside'
            cases inside'
        · by_cases still : c.kept args k = true
          · rw [relent_kept same still] at known
            obtain ⟨old, _, found_old, _, _, _, placed, values⟩ :=
              calm_root (kept_iff.mp still).1
            rw [known] at found_old
            cases found_old
            have cells_k : machine.cells (place k) = m.cells (place k) := by
              cases frozen : root.frozen with
              | false =>
                exact ((values _ _ rfl).1 (fits.roots k root known alive frozen)).2
              | true => exact fits.view_cells outer known frozen .self
            rw [off_top same, placed, cells_k]
            exact fits.notes.fulls k root j known alive inside
          · obtain ⟨other, now, found_now, same_alive, _⟩ := spot_out known same
            rw [relent_lost same (lost_of still) other found_now] at known
            have is := Option.some.inj known
            rw [← is] at inside
            rw [off_top same]
            exact fits₂.notes.fulls k now j found_now (same_alive ▸ alive) inside
  · constructor
    case roots =>
      intro k root known alive not_given
      by_cases same : k = n
      · rw [same, known_n] at known
        cases known
        rw [same]
        exact ⟨⟨_, relent_top known_n, alive_n, rfl, rfl⟩, at_top⟩
      · have other : k ≠ c.next := Nat.ne_of_lt (fits.known_lt known)
        have out : k ∉ [n] := fun among => same (List.mem_singleton.mp among)
        obtain ⟨inner, known_inner, same_alive, same_shape, _, same_frozen⟩ :=
          focused_known (r := r) (s := tb.shape) other out known
        obtain ⟨⟨now, found_now, alive_now, shape_now, frozen_now⟩, placed⟩ :=
          stays₂.roots k inner known_inner (same_alive.trans alive)
          fun i a param at_a at_param is =>
            not_given i a param at_a at_param (focused_seen_old is other)
        obtain ⟨fin, found_fin, alive_fin, shape_fin, frozen_fin⟩ :=
          final_of found_now other same
        refine ⟨⟨fin, found_fin, alive_fin.trans alive_now,
          shape_fin.trans (shape_now.trans same_shape),
          frozen_fin.trans (frozen_now.trans same_frozen)⟩, ?_⟩
        rw [off_top same, placed]
        unfold focusPlace
        rw [if_no other]
    case values =>
      intro k root known alive untouched x t top_t
      have is_calm : c.calm args k = true := calm_iff.mpr ⟨⟨root, known, alive⟩, untouched⟩
      have differ := calm_other is_calm
      obtain ⟨_, _, _, _, _, _, _, values⟩ := calm_root is_calm
      constructor
      · intro tagged
        obtain ⟨marked, cells⟩ := (values x t top_t).1 tagged
        refine ⟨relentTag_other (loud_of marked) marked ?_, cells⟩
        rw [top_t]
        exact apart known differ
      · intro held_t
        rcases relentTag_cases held_t with ⟨_, was⟩ | ⟨_, inner, _, _, shape⟩ |
          ⟨_, inner, marked, _, shape⟩
        · exact was
        · rw [shape] at top_t
          have same : place n = place k := top_t
          exact absurd (fits.one n k top root known_n known same soft).symm differ
        · rw [shape]
          rw [shape] at top_t
          exact (values x inner top_t).2 marked
    case absent =>
      intro k low empty
      have differ : k ≠ n := by
        intro same
        rw [same, known_n] at empty
        cases empty
      have lost : c.kept args k = false := by
        cases value : c.kept args k with
        | false => rfl
        | true =>
          obtain ⟨⟨root, known, _⟩, _⟩ := calm_iff.mp (kept_iff.mp value).1
          rw [empty] at known
          cases known
      exact relent_none differ lost
        (stays₂.absent k (Nat.lt_succ_of_lt low) (focused_absent (Nat.ne_of_lt low) empty))
    case views =>
      intro k fin known frozen
      obtain ⟨_, _, old, found_old, frozen_old, shape_old, at_place⟩ := frozen_was known frozen
      exact ⟨old, found_old, frozen_old, shape_old, at_place⟩

end Back

end Tz.Ledger
