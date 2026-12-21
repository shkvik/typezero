import Tz.Ledger.Zooms

/-!
The caller after a call that was judged with a block held for a root.

The values the block may be a part of were out of reach in the call, so they are what they
were: the check goes back to what it knew of them. The rest is what the judged call left.
To glue the two, a judged call says more than that its state describes the machine: it says
which roots stay roots at their blocks, and that the value of a root no argument points at
is what it was, part by part (`Stays`).
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

open Check

/-- What a call leaves as it was. `place`, `tag`, `c`, `m` are of before the call, `moved`,
`marks`, `after`, `machine` of after it. -/
structure Stays (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check) (m : Machine)
    (params : List Param) (args : List Nat) (moved : Nat → Blk) (marks : Blk → Option Tag)
    (after : Check) (machine : Machine) : Prop where
  /-- An alive root that is not given away is an alive root at its block. -/
  roots : ∀ k root, c.root k = some root → root.alive = true →
    (∀ (i a : Nat) (param : Param), args[i]? = some a → params[i]? = some param → c.seen a = .root k →
      param.pass ≠ .own) →
    (∃ now, after.root k = some now ∧ now.alive = true) ∧ moved k = place k
  /-- The value of an alive root no argument points at has the parts it had, and they hold
  what they held. -/
  values : ∀ k root, c.root k = some root → root.alive = true →
    (∀ a ∈ args, c.seen a ≠ .root k) → ∀ x t, t.top = place k →
    (tag x = some t → marks x = some t ∧ machine.cells x = m.cells x) ∧
      (marks x = some t → tag x = some t)
  /-- A number that named no root names none. -/
  absent : ∀ k, k < c.next → c.root k = none → after.root k = none

theorem calm_iff {c : Check} {args : List Nat} {k : Nat} :
    c.calm args k = true ↔ c.Live k ∧ ∀ a ∈ args, c.seen a ≠ .root k := by
  unfold Check.calm
  rw [Bool.and_eq_true, live_iff]
  simp

theorem still_iff {c : Check} {tops args : List Nat} {k : Nat} :
    c.still tops args k = true ↔ k ∈ tops ∨ c.calm args k = true := by
  unfold Check.still
  rw [Bool.or_eq_true, has_iff]

theorem restored_iff {c : Check} {tops args : List Nat} {k : Nat} :
    c.restored tops args k = true ↔
      k ∈ tops ∨ (c.calm args k = true ∧
        ∃ root, c.root k = some root ∧ ∀ j ∈ root.srcs, c.still tops args j = true) := by
  unfold Check.restored
  rw [Bool.or_eq_true, Bool.and_eq_true, has_iff]
  cases known : c.root k with
  | none => simp
  | some root => simp

/-- A root of the state of the caller after the call: one that is known as it was, or one
the judged call left. -/
theorem unfocused_root {c judged : Check} {tops args : List Nat} {s : Shape} {into k : Nat}
    {root : Root} (known : (c.unfocused tops s args into judged).root k = some root) :
    (c.restored tops args k = true ∧ ∃ old, c.root k = some old ∧ root.alive = old.alive ∧
        root.shape = old.shape ∧ root.lent = old.lent ∧ root.frozen = old.frozen ∧
        root.param = old.param ∧ root.empty = old.empty ∧ root.srcs = old.srcs ∧
        (root.stale = false →
          old.stale = false ∧ ∀ j ∈ old.srcs, c.still tops args j = true)) ∨
      (c.restored tops args k = false ∧ k ≠ c.next ∧ ∃ now, judged.root k = some now ∧
        root.alive = now.alive ∧ root.shape = now.shape ∧ root.lent = now.lent ∧
        root.frozen = now.frozen ∧ root.param = now.param ∧ root.empty = now.empty ∧
        root.srcs = now.srcs.flatMap (c.unnamed tops) ∧
        (root.stale = false → now.stale = false ∧ ∀ j ∈ now.srcs, j ∉ tops)) := by
  dsimp only [Check.unfocused] at known
  by_cases kept : c.restored tops args k = true
  · rw [if_yes kept] at known
    cases found : c.root k with
    | none =>
      rw [found] at known
      cases known
    | some old =>
      rw [found] at known
      have shape : ({ old with stale := old.stale || !old.srcs.all (c.still tops args) } :
          Root) = root := Option.some.inj known
      subst shape
      refine Or.inl ⟨kept, old, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun clear => ?_⟩
      have both : (old.stale || !old.srcs.all (c.still tops args)) = false := clear
      simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at both
      exact ⟨both.1, fun j among => List.all_eq_true.mp both.2 j among⟩
  · rw [if_no kept] at known
    have lost : c.restored tops args k = false := by
      cases value : c.restored tops args k with
      | false => rfl
      | true => exact absurd value kept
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
            srcs := now.srcs.flatMap (c.unnamed tops)
            stale := now.stale || now.srcs.any tops.contains } : Root) = root :=
          Option.some.inj known
        subst shape
        refine Or.inr ⟨lost, new, now, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun clear => ?_⟩
        have both : (now.stale || now.srcs.any tops.contains) = false := clear
        simp only [Bool.or_eq_false_iff] at both
        refine ⟨both.1, fun j among top => ?_⟩
        have mixed : now.srcs.any tops.contains = true := any_has.mpr ⟨j, among, top⟩
        rw [both.2] at mixed
        cases mixed

theorem unfocused_kept {c judged : Check} {tops args : List Nat} {s : Shape} {into k : Nat}
    {old : Root} (kept : c.restored tops args k = true) (found : c.root k = some old) :
    (c.unfocused tops s args into judged).root k =
      some { old with stale := old.stale || !old.srcs.all (c.still tops args) } := by
  dsimp only [Check.unfocused]
  rw [if_yes kept, found]
  rfl

theorem unfocused_lost {c judged : Check} {tops args : List Nat} {s : Shape} {into k : Nat}
    {now : Root} (lost : c.restored tops args k = false) (other : k ≠ c.next)
    (found : judged.root k = some now) :
    (c.unfocused tops s args into judged).root k =
      some
        { now with
          srcs := now.srcs.flatMap (c.unnamed tops)
          stale := now.stale || now.srcs.any tops.contains } := by
  dsimp only [Check.unfocused]
  rw [if_no (by rw [lost]; exact Bool.false_ne_true), if_no other, found]
  rfl

theorem unfocused_none {c judged : Check} {tops args : List Nat} {s : Shape} {into k : Nat}
    (lost : c.restored tops args k = false) (gone : judged.root k = none) :
    (c.unfocused tops s args into judged).root k = none := by
  dsimp only [Check.unfocused]
  rw [if_no (by rw [lost]; exact Bool.false_ne_true)]
  by_cases new : k = c.next
  · rw [if_yes new]
  · rw [if_no new, gone]
    rfl

open Classical in
/-- The parts of values after the call: a part of a value of one of `tops` is what it
was, and the rest is what the judged call left. -/
noncomputable def unfocusTag (place : Nat → Blk) (tag : Blk → Option Tag) (tops : List Nat)
    (marks : Blk → Option Tag) (x : Blk) : Option Tag :=
  if ∃ t, tag x = some t ∧ ∃ k ∈ tops, t.top = place k then tag x else marks x

/-- Where the roots are after the call. -/
def unfocusPlace (place : Nat → Blk) (tops : List Nat) (moved : Nat → Blk) (k : Nat) : Blk :=
  if k ∈ tops then place k else moved k

open Classical in
theorem unfocusTag_in {place : Nat → Blk} {tag : Blk → Option Tag} {tops : List Nat}
    {marks : Blk → Option Tag} {x : Blk} {t : Tag} (known : tag x = some t)
    (on : ∃ k ∈ tops, t.top = place k) : unfocusTag place tag tops marks x = some t := by
  unfold unfocusTag
  rw [if_yes ⟨t, known, on⟩]
  exact known

open Classical in
theorem unfocusTag_off {place : Nat → Blk} {tag : Blk → Option Tag} {tops : List Nat}
    {marks : Blk → Option Tag} {x : Blk}
    (off : ¬∃ t, tag x = some t ∧ ∃ k ∈ tops, t.top = place k) :
    unfocusTag place tag tops marks x = marks x := by
  unfold unfocusTag
  rw [if_no off]

section Back

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {tops : List Nat}

/-- The state of the caller after the call describes the machine the callee came back
with, when the judged state does. -/
theorem Fits.unfocused (fits : Fits frame guest origin place tag c m) {r : Nat}
    {params : List Param} {args : List Nat} {into : Nat} {b : Blk} {tb : Tag}
    (living : ∀ t ∈ tops, c.Live t) (reads : readOnly params args r = true)
    (known_b : tag b = some tb) (on_b : ∃ k ∈ tops, tb.top = place k) {moved : Nat → Blk}
    {marks : Blk → Option Tag} {judged : Check} {machine : Machine} {result : Val}
    (fits₂ : Fits (focusFrame frame place tag m tops tb.shape b)
      (focusGuest guest place tops tb.shape b) origin moved marks judged
      { machine with reg := fun x => if x = into then result else m.reg x })
    (stays₂ : Stays (focusPlace place c b) (focusTag place tag m tops tb.shape b tb.level)
      (c.focused r tops tb.shape) m params args moved marks judged machine)
    (kept₂ : Kept (focusFrame frame place tag m tops tb.shape b)
      (focusGuest guest place tops tb.shape b) m machine) :
    Fits frame guest origin (unfocusPlace place tops moved) (unfocusTag place tag tops marks)
        (c.unfocused tops tb.shape args into judged)
        { machine with reg := fun x => if x = into then result else m.reg x } ∧
      Stays place tag c m params args (unfocusPlace place tops moved)
        (unfocusTag place tag tops marks) (c.unfocused tops tb.shape args into judged)
        machine := by
  have apart : ∀ {k : Nat} {root : Root}, c.root k = some root → k ∉ tops → place k ≠ b :=
    fun known out => fits.off_part living known_b on_b known out
  obtain ⟨k0, among0, top_b⟩ := on_b
  have below : ∀ {u : Shape} {x : Blk}, Under m.cells tb.shape b u x →
      ∃ t, tag x = some t ∧ t.shape = u ∧ t.top = tb.top ∧ tb.level ≤ t.level ∧
        (t.level = tb.level → x = b) :=
    fun under => fits.forest.under known_b under
  have low_tops : ∀ k ∈ tops, k < c.next := by
    intro k among
    obtain ⟨root, known, _⟩ := living k among
    exact fits.known_lt known
  have calm_of : ∀ {k : Nat}, c.restored tops args k = true → k ∉ tops →
      c.calm args k = true := fun kept out => ((restored_iff.mp kept).resolve_left out).1
  have off_of : ∀ {k : Nat}, c.restored tops args k = false → k ∉ tops := by
    intro k lost top
    have kept : c.restored tops args k = true := restored_iff.mpr (Or.inl top)
    rw [lost] at kept
    cases kept
  -- The block is still a root that is lent to be read.
  have reads_at : ∀ (i a : Nat) (param : Param), args[i]? = some a → params[i]? = some param →
      (c.focused r tops tb.shape).seen a = .root c.next → param.pass ≠ .own := by
    intro i a param at_a at_param is
    have here : a = r := focused_seen_new is fun k seen => by
      have agree := fits.regs a
      rw [seen] at agree
      exact agree.1
    rw [here] at at_a
    rw [readOnly_at reads at_a at_param]
    exact fun wrong => nomatch wrong
  obtain ⟨⟨held, known_held, alive_held⟩, placed⟩ :=
    stays₂.roots c.next _ focused_new rfl reads_at
  have place_held : moved c.next = b := by
    rw [placed]
    unfold focusPlace
    rw [if_yes rfl]
  have shape_held : held.shape = tb.shape := by
    obtain ⟨n, root, known, there, _, _, shape, _⟩ :=
      fits₂.guests b tb.shape true focusGuest_at
    have same := fits₂.one n c.next root held known known_held (there.trans place_held.symm)
    subst same
    rw [known_held] at known
    cases known
    exact shape
  have high : c.next < judged.next := fits₂.known_lt known_held
  have still_b : ∀ u x, Under m.cells tb.shape b u x →
      machine.cells x = m.cells x ∧ machine.alive x = m.alive x :=
    fun u x under => kept₂.still b tb.shape focusGuest_at u x under
  -- A part of a value of one of `tops` holds what it held.
  have quiet : ∀ {x : Blk} {t : Tag}, tag x = some t → (∃ k ∈ tops, t.top = place k) →
      machine.cells x = m.cells x ∧ machine.alive x = true := by
    intro x t known on
    have alive := (fits.tops x t known).1
    by_cases under : ∃ u, Under m.cells tb.shape b u x
    · obtain ⟨u, under_u⟩ := under
      obtain ⟨cells, same_alive⟩ := still_b u x under_u
      exact ⟨cells, same_alive.trans alive⟩
    · have framed : focusFrame frame place tag m tops tb.shape b x :=
        Or.inr ⟨t, known, on, under⟩
      exact ⟨kept₂.cells x framed, (kept₂.alive x (Or.inl framed)).trans alive⟩
  -- Such a part the judged call knows of is under the block.
  have shared : ∀ {x : Blk} {t inner : Tag}, tag x = some t →
      (∃ k ∈ tops, t.top = place k) → marks x = some inner →
      inner.top = b ∧ inner.shape = t.shape := by
    intro x t inner known on known_inner
    have unframed := (fits₂.tops x inner known_inner).2.1
    have under : ∃ u, Under m.cells tb.shape b u x :=
      Classical.byContradiction fun none => unframed (Or.inr ⟨t, known, on, none⟩)
    obtain ⟨u, under_u⟩ := under
    have now : Under machine.cells held.shape (moved c.next) u x := by
      rw [shape_held, place_held]
      exact under_u.same fun w z above => (still_b w z above).1
    obtain ⟨t1, known1, shape1, top1⟩ := fits₂.under_root known_held alive_held now
    rw [known_inner] at known1
    cases known1
    obtain ⟨t', known', shape', _⟩ := below under_u
    rw [known] at known'
    cases known'
    exact ⟨top1.trans place_held, shape1.trans shape'.symm⟩
  -- What the judged call knows of and is no such part is not of a value of `tops`.
  have split : ∀ {x : Blk} {inner : Tag}, marks x = some inner →
      (¬∃ t, tag x = some t ∧ ∃ k ∈ tops, t.top = place k) →
      inner.top ≠ b ∧ ∀ k ∈ tops, inner.top ≠ place k := by
    intro x inner known_inner loud
    have not_b : inner.top ≠ b := by
      intro top
      obtain ⟨n, root, found, alive, here, under⟩ :=
        fits₂.tag_under inner.level known_inner rfl
      have same := fits₂.one n c.next root held found known_held
        (here.trans (top.trans place_held.symm))
      subst same
      rw [known_held] at found
      cases found
      rw [shape_held, place_held] at under
      have before : Under m.cells tb.shape b inner.shape x :=
        under.back fun w z above => (still_b w z above).1
      obtain ⟨t', known', _, top', _⟩ := below before
      exact loud ⟨t', known', k0, among0, top'.trans top_b⟩
    refine ⟨not_b, fun k among top => ?_⟩
    obtain ⟨root_k, found_k, alive_k⟩ := living k among
    have top_tag := fits.roots k root_k found_k alive_k
    obtain ⟨_, _, _, j, ⟨root_j, found_j, alive_j⟩, here_j⟩ := fits₂.tops x inner known_inner
    have tagged := fits₂.roots j root_j found_j alive_j
    rw [here_j, top] at tagged
    have on : ∃ i ∈ tops, (⟨place k, root_k.shape, 0⟩ : Tag).top = place i := ⟨k, among, rfl⟩
    exact not_b (top.trans (shared top_tag on tagged).1)
  -- A calm root that is none of `tops`: the judged call left it and its value alone.
  have calm_root : ∀ {k : Nat}, c.calm args k = true → k ∉ tops →
      ∃ root now, c.root k = some root ∧ root.alive = true ∧ judged.root k = some now ∧
        now.alive = true ∧ moved k = place k ∧
        ∀ x t, t.top = place k →
          (tag x = some t → marks x = some t ∧ machine.cells x = m.cells x) ∧
            (marks x = some t → tag x = some t) := by
    intro k is_calm out
    obtain ⟨⟨root, known, alive⟩, untouched⟩ := calm_iff.mp is_calm
    have other : k ≠ c.next := Nat.ne_of_lt (fits.known_lt known)
    obtain ⟨inner, known_inner, same_alive, _⟩ :=
      focused_known (r := r) (s := tb.shape) other out known
    have alive_inner := same_alive.trans alive
    have untouched_inner : ∀ a ∈ args, (c.focused r tops tb.shape).seen a ≠ .root k :=
      fun a among is => untouched a among (focused_seen_old is other)
    obtain ⟨⟨now, found, alive_now⟩, placed⟩ := stays₂.roots k inner known_inner alive_inner
      fun i a param at_a _ is =>
        absurd (focused_seen_old is other) (untouched a (List.mem_of_getElem? at_a))
    have placed : moved k = place k := by
      rw [placed]
      unfold focusPlace
      rw [if_no other]
    refine ⟨root, now, known, alive, found, alive_now, placed, ?_⟩
    intro x t top
    have off : ¬∃ j ∈ tops, t.top = place j := fun ⟨j, among, same⟩ =>
      out (fits.top_one living known among (top.symm.trans same))
    have both := stays₂.values k inner known_inner alive_inner untouched_inner x t (by
      unfold focusPlace
      rw [if_no other]
      exact top)
    constructor
    · intro tagged
      exact both.1 (focusTag_off tagged off)
    · intro marked
      obtain ⟨t', was, _, either⟩ := focusTag_some (both.2 marked)
      rcases either with ⟨_, _, top_inner, _⟩ | ⟨_, same⟩
      · exact absurd (top.symm.trans top_inner) (apart known out)
      · rw [same]
        exact was
  have absent_top : ∀ {k : Nat}, k ∈ tops → judged.root k = none := by
    intro k top
    refine stays₂.absent k (Nat.lt_succ_of_lt (low_tops k top)) ?_
    dsimp only [Check.focused]
    rw [if_no (Nat.ne_of_lt (low_tops k top)), if_yes (has_iff.mpr top)]
  have final_live_top : ∀ {k : Nat}, k ∈ tops →
      (c.unfocused tops tb.shape args into judged).Live k := by
    intro k top
    obtain ⟨old, found, alive⟩ := living k top
    exact ⟨_, unfocused_kept (restored_iff.mpr (Or.inl top)) found, alive⟩
  have final_live_out : ∀ {j : Nat}, judged.Live j → j ≠ c.next → j ∉ tops →
      (c.unfocused tops tb.shape args into judged).Live j := by
    intro j live other out
    by_cases kept : c.restored tops args j = true
    · obtain ⟨⟨root, known, alive⟩, _⟩ := calm_iff.mp (calm_of kept out)
      exact ⟨_, unfocused_kept kept known, alive⟩
    · have lost : c.restored tops args j = false := by
        cases value : c.restored tops args j with
        | false => rfl
        | true => exact absurd value kept
      obtain ⟨now, found, alive⟩ := live
      exact ⟨_, unfocused_lost lost other found, alive⟩
  -- A root after the call that is none of `tops` is a root of the judged state.
  have spot_out : ∀ {k : Nat} {root : Root},
      (c.unfocused tops tb.shape args into judged).root k = some root → k ∉ tops →
      k ≠ c.next ∧ ∃ now, judged.root k = some now ∧ root.alive = now.alive := by
    intro k root known out
    rcases unfocused_root known with ⟨kept, old, found, same_alive, _⟩ |
      ⟨_, other, now, found, same_alive, _⟩
    · obtain ⟨old', now, found_old, alive_old, found_now, alive_now, _⟩ :=
        calm_root (calm_of kept out) out
      rw [found] at found_old
      cases found_old
      exact ⟨Nat.ne_of_lt (fits.known_lt found), now, found_now,
        by rw [same_alive, alive_old, alive_now]⟩
    · exact ⟨other, now, found, same_alive⟩
  have top_apart : ∀ {n k : Nat} {root : Root}, n ∈ tops →
      (c.unfocused tops tb.shape args into judged).root k = some root → k ∉ tops →
      place n ≠ moved k := by
    intro n k root in_n known out same
    obtain ⟨other, now, found, _⟩ := spot_out known out
    obtain ⟨old, found_n, alive_n⟩ := living n in_n
    have top_tag := fits.roots n old found_n alive_n
    have on : ∃ j ∈ tops, (⟨place n, old.shape, 0⟩ : Tag).top = place j := ⟨n, in_n, rfl⟩
    have alive_now : now.alive = true := by
      rw [← fits₂.alive k now found, ← same]
      exact (quiet top_tag on).2
    have tagged := fits₂.roots k now found alive_now
    rw [← same] at tagged
    have top_is : place n = b := (shared top_tag on tagged).1
    exact other (fits₂.one k c.next now held found known_held
      ((same.symm.trans top_is).trans place_held.symm))
  -- What the caller knew of a block inside values that are still, it knows after the call.
  have inside_back : ∀ {names : List Nat} {u : Shape} {y : Blk},
      (∀ t ∈ names, c.still tops args t = true) → Inside place tag c names u y →
      Inside (unfocusPlace place tops moved) (unfocusTag place tag tops marks)
        (c.unfocused tops tb.shape args into judged) names u y := by
    intro names u y all inside _
    have live_old : ∀ t ∈ names, c.Live t := by
      intro t among
      rcases still_iff.mp (all t among) with top | is_calm
      · exact living t top
      · exact (calm_iff.mp is_calm).1
    obtain ⟨tg, known, shape, t, among, top⟩ := inside live_old
    by_cases in_t : t ∈ tops
    · refine ⟨tg, unfocusTag_in known ⟨t, in_t, top⟩, shape, t, among, ?_⟩
      unfold unfocusPlace
      rw [if_yes in_t]
      exact top
    · have is_calm : c.calm args t = true := (still_iff.mp (all t among)).resolve_left in_t
      obtain ⟨root, now, known_t, _, _, _, placed, values⟩ := calm_root is_calm in_t
      have off : ¬∃ t', tag y = some t' ∧ ∃ k ∈ tops, t'.top = place k := by
        rintro ⟨t', known', k, among_k, same⟩
        rw [known] at known'
        cases known'
        exact in_t (fits.top_one living known_t among_k (top.symm.trans same))
      refine ⟨tg, ?_, shape, t, among, ?_⟩
      · rw [unfocusTag_off off]
        exact ((values y tg top).1 known).1
      · unfold unfocusPlace
        rw [if_no in_t, placed]
        exact top
  -- What the judged call knows of a block inside values, said of the roots of the caller.
  have inside_turn : ∀ {names : List Nat} {u : Shape} {y : Blk},
      ¬names.any tops.contains = true → Inside moved marks judged names u y →
      Inside (unfocusPlace place tops moved) (unfocusTag place tag tops marks)
        (c.unfocused tops tb.shape args into judged) (names.flatMap (c.unnamed tops)) u
        y := by
    intro names u y mixed inside living_final
    have out : ∀ j ∈ names, j ∉ tops := fun j among top =>
      mixed (any_has.mpr ⟨j, among, top⟩)
    have listed : ∀ j ∈ names, j ≠ c.next → j ∈ names.flatMap (c.unnamed tops) := by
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
        obtain ⟨_, now, found, same_alive⟩ := spot_out known (out j among)
        exact ⟨now, found, same_alive ▸ alive⟩
    obtain ⟨inner, known_inner, shape_inner, j, among_j, top_inner⟩ := inside live_judged
    by_cases loud : ∃ t, tag y = some t ∧ ∃ k ∈ tops, t.top = place k
    · obtain ⟨t, known, k, among_k, top⟩ := loud
      obtain ⟨top_is, same_shape⟩ := shared known ⟨k, among_k, top⟩ known_inner
      obtain ⟨root_j, found_j, _⟩ := live_judged j among_j
      have same := fits₂.one j c.next root_j held found_j known_held
        ((top_inner.symm.trans top_is).trans place_held.symm)
      refine ⟨t, unfocusTag_in known ⟨k, among_k, top⟩, same_shape.symm.trans shape_inner, k,
        ?_, ?_⟩
      · refine List.mem_flatMap.mpr ⟨j, among_j, ?_⟩
        unfold Check.unnamed
        rw [if_yes same]
        exact among_k
      · unfold unfocusPlace
        rw [if_yes among_k]
        exact top
    · obtain ⟨not_b, _⟩ := split known_inner loud
      have other : j ≠ c.next := fun new => not_b (by rw [top_inner, new, place_held])
      refine ⟨inner, ?_, shape_inner, j, listed j among_j other, ?_⟩
      · rw [unfocusTag_off loud]
        exact known_inner
      · unfold unfocusPlace
        rw [if_no (out j among_j)]
        exact top_inner
  have names_low : ∀ {names : List Nat}, (∀ t ∈ names, t < judged.next) →
      ∀ t ∈ names.flatMap (c.unnamed tops), t < judged.next := by
    intro names low t among
    obtain ⟨j, among_j, inside⟩ := List.mem_flatMap.mp among
    unfold Check.unnamed at inside
    by_cases new : j = c.next
    · rw [if_yes new] at inside
      exact Nat.lt_trans (low_tops t inside) high
    · rw [if_no new] at inside
      rw [List.mem_singleton.mp inside]
      exact low j among_j
  -- What the judged state says of a register, said of the state of the caller.
  have retold_agrees : ∀ {seen : Seen} {v : Val}, Agrees moved marks judged seen v →
      Agrees (unfocusPlace place tops moved) (unfocusTag place tag tops marks)
        (c.unfocused tops tb.shape args into judged) (c.retold tops tb.shape seen) v := by
    intro seen v agree
    cases seen with
    | null => exact agree
    | plain => exact agree
    | gone => trivial
    | root j =>
      dsimp only [Check.retold]
      by_cases new : j = c.next
      · rw [if_yes new]
        obtain ⟨_, value_j⟩ := agree
        rw [new, place_held] at value_j
        refine ⟨fun t among => Nat.lt_trans (low_tops t among) high, b, value_j, fun _ =>
          ⟨tb, unfocusTag_in known_b ⟨k0, among0, top_b⟩, rfl, k0, among0, ?_⟩⟩
        unfold unfocusPlace
        rw [if_yes among0]
        exact top_b
      · rw [if_no new]
        by_cases top : tops.contains j = true
        · rw [if_yes top]
          trivial
        · rw [if_no top]
          refine ⟨agree.1, ?_⟩
          unfold unfocusPlace
          rw [if_no fun among => top (has_iff.mpr among)]
          exact agree.2
    | item names u =>
      dsimp only [Check.retold]
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed]
        trivial
      · rw [if_no mixed]
        obtain ⟨low, y, at_y, inside⟩ := agree
        exact ⟨names_low low, y, at_y, inside_turn mixed inside⟩
    | loose names u =>
      dsimp only [Check.retold]
      by_cases mixed : names.any tops.contains = true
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
      intro n far
      have far' : judged.next ≤ n := far
      have lost : c.restored tops args n = false := by
        cases value : c.restored tops args n with
        | false => rfl
        | true =>
          rcases restored_iff.mp value with among | ⟨is_calm, _⟩
          · have low := low_tops n among
            omega
          · obtain ⟨⟨root, known, _⟩, _⟩ := calm_iff.mp is_calm
            have low := fits.known_lt known
            omega
      exact unfocused_none lost (fits₂.unseen n far')
    case fresh => exact fits₂.fresh
    case far => exact fits₂.far
    case low =>
      intro n root known
      show (unfocusPlace place tops moved n).1 < machine.next
      unfold unfocusPlace
      by_cases among : n ∈ tops
      · rw [if_yes among]
        obtain ⟨old, found, _⟩ := living n among
        exact Nat.lt_of_lt_of_le (fits.low n old found) kept₂.next
      · rw [if_no among]
        obtain ⟨_, now, found, _⟩ := spot_out known among
        exact fits₂.low n now found
    case one =>
      intro n k rn rk known_n known_k same
      by_cases in_n : n ∈ tops
      · by_cases in_k : k ∈ tops
        · unfold unfocusPlace at same
          rw [if_yes in_n, if_yes in_k] at same
          obtain ⟨old_n, found_n, _⟩ := living n in_n
          obtain ⟨old_k, found_k, _⟩ := living k in_k
          exact fits.one n k old_n old_k found_n found_k same
        · unfold unfocusPlace at same
          rw [if_yes in_n, if_no in_k] at same
          exact absurd same (top_apart in_n known_k in_k)
      · by_cases in_k : k ∈ tops
        · unfold unfocusPlace at same
          rw [if_no in_n, if_yes in_k] at same
          exact absurd same.symm (top_apart in_k known_n in_n)
        · unfold unfocusPlace at same
          rw [if_no in_n, if_no in_k] at same
          obtain ⟨_, now_n, found_n, _⟩ := spot_out known_n in_n
          obtain ⟨_, now_k, found_k, _⟩ := spot_out known_k in_k
          exact fits₂.one n k now_n now_k found_n found_k same
    case regs =>
      intro x
      have turn := retold_agrees (fits₂.regs x)
      show Agrees _ _ _ ((c.unfocused tops tb.shape args into judged).seen x)
        (if x = into then result else m.reg x)
      have value : ∀ v : Val, (if x = into then result else m.reg x) = v →
          Agrees (unfocusPlace place tops moved) (unfocusTag place tag tops marks)
            (c.unfocused tops tb.shape args into judged) (c.retold tops tb.shape (judged.seen x))
            v := fun v same => same ▸ turn
      dsimp only [Check.unfocused]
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
          by_cases top : tops.contains k = true
          · rw [if_yes top]
            have among := has_iff.mp top
            refine ⟨Nat.lt_trans (low_tops k among) high, ?_⟩
            unfold unfocusPlace
            rw [if_yes among]
            exact old.2
          · rw [if_no top]
            exact turned
        | item names u =>
          rw [seen_x] at old
          dsimp only
          by_cases mixed : names.any tops.contains = true
          · rw [if_yes mixed]
            by_cases all : names.all (c.still tops args) = true
            · rw [if_yes all]
              obtain ⟨low, y, at_y, inside⟩ := old
              exact ⟨fun t among => Nat.lt_trans (low t among) high, y, at_y,
                inside_back (List.all_eq_true.mp all) inside⟩
            · rw [if_no all]
              trivial
          · rw [if_no mixed]
            exact turned
        | loose names u =>
          rw [seen_x] at old
          dsimp only
          by_cases mixed : names.any tops.contains = true
          · rw [if_yes mixed]
            by_cases all : names.all (c.still tops args) = true
            · rw [if_yes all]
              obtain ⟨low, either⟩ := old
              refine ⟨fun t among => Nat.lt_trans (low t among) high, ?_⟩
              rcases either with hollow | ⟨y, at_y, inside⟩
              · exact Or.inl hollow
              · exact Or.inr ⟨y, at_y, inside_back (List.all_eq_true.mp all) inside⟩
            · rw [if_no all]
              trivial
          · rw [if_no mixed]
            exact turned
    case alive =>
      intro n root known
      show machine.alive (unfocusPlace place tops moved n) = root.alive
      by_cases among : n ∈ tops
      · unfold unfocusPlace
        rw [if_yes among]
        obtain ⟨old, found, alive_old⟩ := living n among
        have kept : c.restored tops args n = true := restored_iff.mpr (Or.inl among)
        have same := unfocused_kept (s := tb.shape) (into := into) (judged := judged) kept
          found
        rw [known] at same
        cases same
        exact (quiet (fits.roots n old found alive_old) ⟨n, among, rfl⟩).2.trans alive_old.symm
      · unfold unfocusPlace
        rw [if_no among]
        obtain ⟨_, now, found, same_alive⟩ := spot_out known among
        rw [same_alive]
        exact fits₂.alive n now found
    case roots =>
      intro n root known alive
      rcases unfocused_root known with ⟨kept, old, found, same_alive, same_shape, _⟩ |
        ⟨lost, other, now, found, same_alive, same_shape, _⟩
      · have top_tag := fits.roots n old found (same_alive ▸ alive)
        by_cases among : n ∈ tops
        · unfold unfocusPlace
          rw [if_yes among, same_shape]
          exact unfocusTag_in top_tag ⟨n, among, rfl⟩
        · obtain ⟨_, _, _, _, _, _, placed, values⟩ := calm_root (calm_of kept among) among
          unfold unfocusPlace
          rw [if_no among, placed, same_shape, unfocusTag_off]
          · exact ((values _ _ rfl).1 top_tag).1
          · rintro ⟨t, known_t, k, among_k, same⟩
            rw [top_tag] at known_t
            cases known_t
            exact among (fits.top_one living found among_k same)
      · have among := off_of lost
        have tagged := fits₂.roots n now found (same_alive ▸ alive)
        unfold unfocusPlace
        rw [if_no among, same_shape, unfocusTag_off]
        · exact tagged
        · rintro ⟨t, known_t, on⟩
          exact other (fits₂.one n c.next now held found known_held
            ((shared known_t on tagged).1.trans place_held.symm))
    case tops =>
      intro x t known
      show machine.alive x = true ∧ _
      by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
      · obtain ⟨t', known', k, among, top⟩ := loud
        rw [unfocusTag_in known' ⟨k, among, top⟩] at known
        cases known
        obtain ⟨_, unframed, at_top, _⟩ := fits.tops x _ known'
        refine ⟨(quiet known' ⟨k, among, top⟩).2, unframed, at_top, k, final_live_top among, ?_⟩
        unfold unfocusPlace
        rw [if_yes among]
        exact top.symm
      · rw [unfocusTag_off loud] at known
        obtain ⟨alive, unframed, at_top, j, live_j, here⟩ := fits₂.tops x t known
        obtain ⟨not_b, _⟩ := split known loud
        have other : j ≠ c.next := fun new => not_b (by rw [← here, new, place_held])
        have out : j ∉ tops := by
          intro among
          obtain ⟨root_j, found_j, _⟩ := live_j
          rw [absent_top among] at found_j
          cases found_j
        refine ⟨alive, fun framed => unframed (Or.inl framed), at_top, j,
          final_live_out live_j other out, ?_⟩
        unfold unfocusPlace
        rw [if_no out]
        exact here
    case down =>
      intro x t i u known own
      show (machine.cells x i).Nodup ∧ ∀ y ∈ machine.cells x i, _
      by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
      · obtain ⟨t', known', on⟩ := loud
        rw [unfocusTag_in known' on] at known
        cases known
        rw [(quiet known' on).1]
        obtain ⟨nodup, kids⟩ := fits.down x _ i u known' own
        exact ⟨nodup, fun y inside => unfocusTag_in (kids y inside) on⟩
      · rw [unfocusTag_off loud] at known
        obtain ⟨nodup, kids⟩ := fits₂.down x t i u known own
        refine ⟨nodup, fun y inside => ?_⟩
        have kid := kids y inside
        rw [unfocusTag_off]
        · exact kid
        · rintro ⟨ty, known_y, on_y⟩
          exact (split known loud).1 (shared known_y on_y kid).1
    case sole =>
      intro x x' t t' i i' u u' y known known' own own' inside inside'
      have inside_now : y ∈ machine.cells x i := inside
      have inside_now' : y ∈ machine.cells x' i' := inside'
      by_cases loud : ∃ w, tag x = some w ∧ ∃ k ∈ tops, w.top = place k
      · obtain ⟨w, known_w, on⟩ := loud
        rw [unfocusTag_in known_w on] at known
        cases known
        rw [(quiet known_w on).1] at inside_now
        have kid := (fits.down x _ i u known_w own).2 y inside_now
        by_cases loud' : ∃ w', tag x' = some w' ∧ ∃ k ∈ tops, w'.top = place k
        · obtain ⟨w', known_w', on'⟩ := loud'
          rw [unfocusTag_in known_w' on'] at known'
          cases known'
          rw [(quiet known_w' on').1] at inside_now'
          exact fits.sole x x' _ _ i i' u u' y known_w known_w' own own' inside_now
            inside_now'
        · rw [unfocusTag_off loud'] at known'
          have kid' := (fits₂.down x' t' i' u' known' own').2 y inside'
          exact absurd (shared kid on kid').1 (split known' loud').1
      · rw [unfocusTag_off loud] at known
        have kid := (fits₂.down x t i u known own).2 y inside
        by_cases loud' : ∃ w', tag x' = some w' ∧ ∃ k ∈ tops, w'.top = place k
        · obtain ⟨w', known_w', on'⟩ := loud'
          rw [unfocusTag_in known_w' on'] at known'
          cases known'
          rw [(quiet known_w' on').1] at inside_now'
          have kid' := (fits.down x' _ i' u' known_w' own').2 y inside_now'
          exact absurd (shared kid' on' kid).1 (split known loud).1
        · rw [unfocusTag_off loud'] at known'
          exact fits₂.sole x x' t t' i i' u u' y known known' own own' inside inside'
    case up =>
      intro y t known deep
      by_cases loud : ∃ t', tag y = some t' ∧ ∃ k ∈ tops, t'.top = place k
      · obtain ⟨t', known', on⟩ := loud
        rw [unfocusTag_in known' on] at known
        cases known
        obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ := fits.up y _ known' deep
        have on_x : ∃ k ∈ tops, tx.top = place k := by
          rw [same_top]
          exact on
        refine ⟨x, tx, i, unfocusTag_in known_x on_x, same_top, above, part, ?_⟩
        show y ∈ machine.cells x i
        rw [(quiet known_x on_x).1]
        exact inside
      · rw [unfocusTag_off loud] at known
        obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ := fits₂.up y t known deep
        refine ⟨x, tx, i, ?_, same_top, above, part, inside⟩
        rw [unfocusTag_off]
        · exact known_x
        · rintro ⟨w, known_w, on_w⟩
          exact (split known loud).1 (same_top ▸ (shared known_w on_w known_x).1)
    case owned =>
      intro x alive unframed
      by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
      · obtain ⟨t', known', on⟩ := loud
        exact ⟨t', unfocusTag_in known' on⟩
      · have out : ¬focusFrame frame place tag m tops tb.shape b x := by
          intro framed
          rcases framed with framed | ⟨t', known', on, _⟩
          · exact unframed framed
          · exact loud ⟨t', known', on⟩
        obtain ⟨t, known⟩ := fits₂.owned x alive out
        exact ⟨t, by rw [unfocusTag_off loud]; exact known⟩
    case srcs =>
      intro n root known j among
      show j < judged.next
      rcases unfocused_root known with ⟨_, old, found, _, _, _, _, _, _, same_srcs, _⟩ |
        ⟨_, _, now, found, _, _, _, _, _, _, same_srcs, _⟩
      · rw [same_srcs] at among
        exact Nat.lt_trans (fits.srcs n old found j among) high
      · rw [same_srcs] at among
        exact names_low (fun i among_i => fits₂.srcs n now found i among_i) j among
    case looks =>
      intro x t i u n root known look found_n here sound y inside
      have inside_now : y ∈ machine.cells x i := inside
      rcases unfocused_root found_n with
        ⟨kept, old, found, _, _, _, _, _, _, same_srcs, clean⟩ |
        ⟨lost, other, now, found, _, _, _, _, _, _, same_srcs, clean⟩
      · obtain ⟨stale_off, all_still⟩ := clean sound
        rw [same_srcs]
        have was : tag x = some t ∧ machine.cells x = m.cells x ∧ place n = t.top := by
          by_cases among : n ∈ tops
          · unfold unfocusPlace at here
            rw [if_yes among] at here
            by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
            · obtain ⟨t', known', on⟩ := loud
              rw [unfocusTag_in known' on] at known
              cases known
              exact ⟨known', (quiet known' on).1, here⟩
            · rw [unfocusTag_off loud] at known
              exact absurd here.symm ((split known loud).2 n among)
          · unfold unfocusPlace at here
            rw [if_no among] at here
            obtain ⟨_, _, _, _, _, _, placed, values⟩ := calm_root (calm_of kept among) among
            rw [placed] at here
            by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
            · obtain ⟨t', known', k, among_k, top⟩ := loud
              rw [unfocusTag_in known' ⟨k, among_k, top⟩] at known
              cases known
              exact absurd (fits.top_one living found among_k (here.trans top)) among
            · rw [unfocusTag_off loud] at known
              have tagged := (values x t here.symm).2 known
              exact ⟨tagged, ((values x t here.symm).1 tagged).2, here⟩
        obtain ⟨known_old, cells, here_old⟩ := was
        rw [cells] at inside_now
        exact inside_back all_still
          (fits.looks x t i u n old known_old look found here_old stale_off y inside_now)
      · obtain ⟨stale_off, apart_srcs⟩ := clean sound
        have among := off_of lost
        unfold unfocusPlace at here
        rw [if_no among] at here
        rw [same_srcs]
        have known_inner : marks x = some t := by
          by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
          · obtain ⟨t', known', k, among_k, top⟩ := loud
            rw [unfocusTag_in known' ⟨k, among_k, top⟩] at known
            cases known
            exact absurd (here.trans top).symm (top_apart among_k found_n among)
          · rw [unfocusTag_off loud] at known
            exact known
        exact inside_turn
          (fun mixed => by
            obtain ⟨j, among_j, top⟩ := any_has.mp mixed
            exact apart_srcs j among_j top)
          (fits₂.looks x t i u n now known_inner look found here stale_off y inside)
    case sized =>
      intro x t known
      show t.shape.width ≤ machine.size x
      by_cases loud : ∃ t', tag x = some t' ∧ ∃ k ∈ tops, t'.top = place k
      · obtain ⟨t', known', on⟩ := loud
        rw [unfocusTag_in known' on] at known
        cases known
        rw [kept₂.sizes x (fits.tag_low known')]
        exact fits.sized x _ known'
      · rw [unfocusTag_off loud] at known
        exact fits₂.sized x t known
    case empties =>
      intro n root known alive e among_e
      show machine.cells (unfocusPlace place tops moved n) e = []
      rcases unfocused_root known with
        ⟨kept, old, found, same_alive, _, _, _, _, same_empty, _⟩ |
        ⟨lost, _, now, found, same_alive, _, _, _, _, same_empty, _⟩
      · have alive_old : old.alive = true := same_alive ▸ alive
        have top_tag := fits.roots n old found alive_old
        have empty_old := fits.empties n old found alive_old e (same_empty ▸ among_e)
        by_cases among : n ∈ tops
        · unfold unfocusPlace
          rw [if_yes among, (quiet top_tag ⟨n, among, rfl⟩).1]
          exact empty_old
        · obtain ⟨_, _, _, _, _, _, placed, values⟩ := calm_root (calm_of kept among) among
          unfold unfocusPlace
          rw [if_no among, placed, ((values _ _ rfl).1 top_tag).2]
          exact empty_old
      · unfold unfocusPlace
        rw [if_no (off_of lost)]
        exact fits₂.empties n now found (same_alive ▸ alive) e (same_empty ▸ among_e)
    case outside =>
      intro x framed
      exact fits₂.outside x (Or.inl framed)
    case lents =>
      intro n root known lent
      rcases unfocused_root known with ⟨kept, old, found, _, _, same_lent, _⟩ |
        ⟨lost, other, now, found, _, _, same_lent, _⟩
      · obtain ⟨form, is_guest⟩ := fits.lents n old found (same_lent ▸ lent)
        refine ⟨form, ?_⟩
        by_cases among : n ∈ tops
        · unfold unfocusPlace
          rw [if_yes among]
          exact is_guest
        · obtain ⟨_, _, _, _, _, _, placed, _⟩ := calm_root (calm_of kept among) among
          unfold unfocusPlace
          rw [if_no among, placed]
          exact is_guest
      · obtain ⟨form, is_guest⟩ := fits₂.lents n now found (same_lent ▸ lent)
        unfold unfocusPlace
        rw [if_no (off_of lost)]
        have not_b : moved n ≠ b := fun same =>
          other (fits₂.one n c.next now held found known_held (same.trans place_held.symm))
        exact ⟨form, focusGuest_out not_b is_guest⟩
    case guests =>
      intro x shape frozen lent
      obtain ⟨n, old, found, there, alive, is_lent, same_shape, is_frozen⟩ :=
        fits.guests x shape frozen lent
      by_cases kept : c.restored tops args n = true
      · refine ⟨n, _, unfocused_kept kept found, ?_, alive, is_lent, same_shape, is_frozen⟩
        by_cases among : n ∈ tops
        · unfold unfocusPlace
          rw [if_yes among]
          exact there
        · obtain ⟨_, _, _, _, _, _, placed, _⟩ := calm_root (calm_of kept among) among
          unfold unfocusPlace
          rw [if_no among, placed]
          exact there
      · have among : n ∉ tops := fun top => kept (restored_iff.mpr (Or.inl top))
        have not_b : x ≠ b := by
          rw [← there]
          exact apart found among
        have off : ¬∃ k ∈ tops, x = place k := fun ⟨k, among_k, same⟩ =>
          among (fits.top_one living found among_k (there.trans same))
        have lent_inner : focusGuest guest place tops tb.shape b x = some (shape, frozen) :=
          (focusGuest_off not_b off).trans lent
        obtain ⟨j, now, found_j, there_j, alive_j, lent_j, shape_j, frozen_j⟩ :=
          fits₂.guests x shape frozen lent_inner
        have other : j ≠ c.next := fun new => not_b (by rw [← there_j, new, place_held])
        have out_j : j ∉ tops := by
          intro top
          rw [absent_top top] at found_j
          cases found_j
        by_cases kept_j : c.restored tops args j = true
        · obtain ⟨root_j, _, known_j, _, _, _, placed, _⟩ :=
            calm_root (calm_of kept_j out_j) out_j
          have same := fits.one j n root_j old known_j found
            (placed.symm.trans (there_j.trans there.symm))
          rw [same] at kept_j
          exact absurd kept_j kept
        · have lost : c.restored tops args j = false := by
            cases value : c.restored tops args j with
            | false => rfl
            | true => exact absurd value kept_j
          refine ⟨j, _, unfocused_lost lost other found_j, ?_, alive_j, lent_j, shape_j,
            frozen_j⟩
          unfold unfocusPlace
          rw [if_no out_j]
          exact there_j
    case named =>
      intro n root i known role
      rcases unfocused_root known with ⟨kept, old, found, _, _, _, _, same_param, _⟩ |
        ⟨lost, _, now, found, _, _, _, _, same_param, _⟩
      · have named := fits.named n old i found (same_param ▸ role)
        by_cases among : n ∈ tops
        · unfold unfocusPlace
          rw [if_yes among]
          exact named
        · obtain ⟨_, _, _, _, _, _, placed, _⟩ := calm_root (calm_of kept among) among
          unfold unfocusPlace
          rw [if_no among, placed]
          exact named
      · unfold unfocusPlace
        rw [if_no (off_of lost)]
        exact fits₂.named n now i found (same_param ▸ role)
  · constructor
    case roots =>
      intro k root known alive not_given
      by_cases among : k ∈ tops
      · refine ⟨final_live_top among, ?_⟩
        unfold unfocusPlace
        rw [if_yes among]
      · have other : k ≠ c.next := Nat.ne_of_lt (fits.known_lt known)
        obtain ⟨inner, known_inner, same_alive, _⟩ :=
          focused_known (r := r) (s := tb.shape) other among known
        obtain ⟨live_now, placed⟩ := stays₂.roots k inner known_inner (same_alive.trans alive)
          fun i a param at_a at_param is =>
            not_given i a param at_a at_param (focused_seen_old is other)
        refine ⟨final_live_out live_now other among, ?_⟩
        unfold unfocusPlace
        rw [if_no among, placed]
        unfold focusPlace
        rw [if_no other]
    case values =>
      intro k root known alive untouched x t top
      by_cases among : k ∈ tops
      · constructor
        · intro tagged
          have on : ∃ j ∈ tops, t.top = place j := ⟨k, among, top⟩
          exact ⟨unfocusTag_in tagged on, (quiet tagged on).1⟩
        · intro marked
          by_cases loud : ∃ t', tag x = some t' ∧ ∃ j ∈ tops, t'.top = place j
          · obtain ⟨t', known', on⟩ := loud
            rw [unfocusTag_in known' on] at marked
            cases marked
            exact known'
          · rw [unfocusTag_off loud] at marked
            exact absurd top ((split marked loud).2 k among)
      · have is_calm : c.calm args k = true := calm_iff.mpr ⟨⟨root, known, alive⟩, untouched⟩
        obtain ⟨_, _, _, _, _, _, _, values⟩ := calm_root is_calm among
        constructor
        · intro tagged
          have loud : ¬∃ t', tag x = some t' ∧ ∃ j ∈ tops, t'.top = place j := by
            rintro ⟨t', known', j, among_j, same⟩
            rw [tagged] at known'
            cases known'
            exact among (fits.top_one living known among_j (top.symm.trans same))
          rw [unfocusTag_off loud]
          exact (values x t top).1 tagged
        · intro marked
          by_cases loud : ∃ t', tag x = some t' ∧ ∃ j ∈ tops, t'.top = place j
          · obtain ⟨t', known', on⟩ := loud
            rw [unfocusTag_in known' on] at marked
            cases marked
            exact known'
          · rw [unfocusTag_off loud] at marked
            exact (values x t top).2 marked
    case absent =>
      intro k low empty
      have lost : c.restored tops args k = false := by
        cases value : c.restored tops args k with
        | false => rfl
        | true =>
          rcases restored_iff.mp value with among | ⟨_, root, known, _⟩
          · obtain ⟨root, known, _⟩ := living k among
            rw [empty] at known
            cases known
          · rw [empty] at known
            cases known
      exact unfocused_none lost
        (stays₂.absent k (Nat.lt_succ_of_lt low)
          (focused_absent (Nat.ne_of_lt low) empty))

end Back

end Tz.Ledger
