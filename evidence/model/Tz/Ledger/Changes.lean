import Tz.Ledger.Frees

/-!
A callee changes a list of blocks without parts: it throws some items away and makes new
ones. After that the check still describes the machine.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- The parts of values after a callee changed the list `b`: the new items are parts of its
value, and what it threw away is a part of nothing. -/
def changedTag (tag : Blk → Option Tag) (m : Machine) (b : Blk) (goes : Blk → Bool)
    (count : Nat) (z : Blk) : Option Tag :=
  if z ∈ newKids m.next count then some ⟨b, .leaf, 1⟩
  else if z ∈ (m.cells b 0).filter goes then none
  else tag z

/-- The machine after a callee changed the list `b`. -/
def Machine.changed (m : Machine) (b : Blk) (goes : Blk → Bool) (count : Nat) : Machine :=
  { m with
    alive := fun x =>
      decide (x ∈ newKids m.next count) ||
        (decide (x ∉ (m.cells b 0).filter goes) && m.alive x)
    cells := fun y j =>
      if y = b ∧ j = 0 then
        newKids m.next count ++ (m.cells b 0).filter (fun x => !goes x)
      else if y ∈ newKids m.next count then []
      else m.cells y j
    size := fun y => if y ∈ newKids m.next count then 0 else m.size y
    next := m.next + 1 }

theorem changed_alive_new {m : Machine} {b : Blk} {goes : Blk → Bool} {count : Nat} {z : Blk}
    (new : z ∈ newKids m.next count) : (m.changed b goes count).alive z = true := by
  show (decide (z ∈ newKids m.next count) ||
    (decide (z ∉ (m.cells b 0).filter goes) && m.alive z)) = true
  rw [decide_eq_true new]
  rfl

theorem changed_alive_old {m : Machine} {b : Blk} {goes : Blk → Bool} {count : Nat} {z : Blk}
    (old : z ∉ newKids m.next count) (stays : z ∉ (m.cells b 0).filter goes) :
    (m.changed b goes count).alive z = m.alive z := by
  show (decide (z ∈ newKids m.next count) ||
    (decide (z ∉ (m.cells b 0).filter goes) && m.alive z)) = m.alive z
  rw [decide_eq_false old, decide_eq_true stays]
  simp

theorem changed_alive_gone {m : Machine} {b : Blk} {goes : Blk → Bool} {count : Nat} {z : Blk}
    (old : z ∉ newKids m.next count) (thrown : z ∈ (m.cells b 0).filter goes) :
    (m.changed b goes count).alive z = false := by
  show (decide (z ∈ newKids m.next count) ||
    (decide (z ∉ (m.cells b 0).filter goes) && m.alive z)) = false
  rw [decide_eq_false old, decide_eq_false (fun stays => stays thrown)]
  rfl

theorem Fits.changed (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) (soft : root.frozen = false)
    (shape : root.shape = .list .leaf) (goes : Blk → Bool) (count : Nat) :
    Fits frame guest origin place (changedTag tag m (place n) goes count) (c.changed n)
      (m.changed (place n) goes count) ∧
      Kept frame guest m (m.changed (place n) goes count) := by
  have tag_b : tag (place n) = some ⟨place n, .list .leaf, 0⟩ := by
    rw [← shape]
    exact fits.roots n root known alive soft
  have part_b : (Shape.list .leaf).part 0 = some (.own .leaf) := rfl
  obtain ⟨nodup, kids⟩ := fits.down (place n) _ 0 .leaf tag_b part_b
  have old : ∀ {z : Blk}, z.1 < m.next → z ∉ newKids m.next count := by
    intro z low inside
    have first := (mem_newKids.mp inside).1
    omega
  have gone_tag : ∀ {z : Blk}, z ∈ (m.cells (place n) 0).filter goes →
      tag z = some ⟨place n, .leaf, 1⟩ :=
    fun inside => kids _ (List.mem_filter.mp inside).1
  have cases_of : ∀ {z : Blk} {t : Tag}, changedTag tag m (place n) goes count z = some t →
      (z ∈ newKids m.next count ∧ t = ⟨place n, .leaf, 1⟩) ∨
        (z ∉ newKids m.next count ∧ z ∉ (m.cells (place n) 0).filter goes ∧ tag z = some t) := by
    intro z t found
    unfold changedTag at found
    by_cases new : z ∈ newKids m.next count
    · rw [if_yes new] at found
      exact Or.inl ⟨new, (Option.some.inj found).symm⟩
    · rw [if_no new] at found
      by_cases thrown : z ∈ (m.cells (place n) 0).filter goes
      · rw [if_yes thrown] at found
        cases found
      · rw [if_no thrown] at found
        exact Or.inr ⟨new, thrown, found⟩
  have same_tag : ∀ {z : Blk} {t : Tag}, tag z = some t → t.top ≠ place n ∨ t.level ≠ 1 →
      changedTag tag m (place n) goes count z = some t := by
    intro z t found apart
    unfold changedTag
    rw [if_no (old (fits.tag_low found))]
    have stays : z ∉ (m.cells (place n) 0).filter goes := by
      intro thrown
      have is := gone_tag thrown
      rw [found] at is
      cases is
      rcases apart with top | level
      · exact top rfl
      · exact level rfl
    rw [if_no stays]
    exact found
  have kid_tag : ∀ {z : Blk}, z ∈ newKids m.next count →
      changedTag tag m (place n) goes count z = some ⟨place n, .leaf, 1⟩ := by
    intro z new
    unfold changedTag
    rw [if_yes new]
  have cells_at : ∀ (z : Blk) (j : Nat), (m.changed (place n) goes count).cells z j =
      if z = place n ∧ j = 0 then
        newKids m.next count ++ (m.cells (place n) 0).filter (fun x => !goes x)
      else if z ∈ newKids m.next count then []
      else m.cells z j := fun _ _ => rfl
  have other_cells : ∀ {z : Blk} (j : Nat), z.1 < m.next → ¬(z = place n ∧ j = 0) →
      (m.changed (place n) goes count).cells z j = m.cells z j := by
    intro z j low differ
    rw [cells_at, if_no differ, if_no (old low)]
  have stays_of : ∀ {y : Blk}, y ∈ m.cells (place n) 0 →
      y ∉ (m.cells (place n) 0).filter goes →
      y ∈ (m.cells (place n) 0).filter (fun x => !goes x) := by
    intro y inside kept
    refine List.mem_filter.mpr ⟨inside, ?_⟩
    cases value : goes y with
    | false => rfl
    | true => exact absurd (List.mem_filter.mpr ⟨inside, value⟩) kept
  have kept : Kept frame guest m (m.changed (place n) goes count) := by
    refine fits.kept (Nat.le_succ _) ?_ ?_ (fun z low => by
      dsimp only [Machine.changed]
      rw [if_no (old low)]) (fun j rj fj aj _ _ u y e above fixed z inside =>
        fits.fixed_moved tag_b rfl (fun z e low differ => other_cells e low differ) fj aj above
          fixed z inside)
    · intro z differ low
      have thrown : z ∈ (m.cells (place n) 0).filter goes := by
        apply Classical.byContradiction
        intro stays
        exact differ (changed_alive_old (old low) stays)
      exact ⟨_, n, root, gone_tag thrown, known, rfl, Or.inr ⟨soft, by simp⟩⟩
    · intro z differ low
      have here : z = place n := by
        apply Classical.byContradiction
        intro other
        apply differ
        funext j
        exact other_cells j low fun both => other both.1
      exact ⟨⟨place n, .list .leaf, 0⟩, n, root, by rw [here]; exact tag_b, known, rfl, soft,
        Or.inl rfl⟩
  have inside_new : ∀ {tops : List Nat} {u : Shape} {y : Blk}, n ∉ tops →
      Inside place tag c m.cells tops u y →
      Inside place (changedTag tag m (place n) goes count) (c.changed n)
        (m.changed (place n) goes count).cells tops u y := by
    intro tops u y apart inside living
    obtain ⟨t, among, within⟩ := inside fun t among => changed_live.mp (living t among)
    obtain ⟨root_t, found_t, _⟩ := changed_live.mp (living t among)
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known_y, shape_y, top⟩ | ⟨view, found, frozen, under⟩
    · refine Or.inl ⟨tg, same_tag known_y (Or.inl ?_), shape_y, top⟩
      rw [top]
      exact fits.apart found_t known (fun same => apart (same ▸ among)) soft
    · obtain ⟨now, found_now, _, same_shape, _, same_frozen, _⟩ :=
        changed_known (n := n) found
      refine Or.inr ⟨now, found_now, same_frozen.trans frozen, ?_⟩
      rw [same_shape]
      exact fits.under_kept kept found frozen under
  have fits_after : Fits frame guest origin place (changedTag tag m (place n) goes count)
      (c.changed n) (m.changed (place n) goes count) := by
    constructor
    case unseen =>
      intro j far
      dsimp only [Check.changed]
      rw [fits.unseen j far]
      rfl
    case fresh =>
      intro z far
      have beyond : m.next + 1 ≤ z.1 := far
      have not_new : z ∉ newKids m.next count := by
        intro inside
        have first := (mem_newKids.mp inside).1
        omega
      have stays : z ∉ (m.cells (place n) 0).filter goes := by
        intro thrown
        have low := fits.far _ _ z (List.mem_filter.mp thrown).1
        omega
      rw [changed_alive_old not_new stays]
      exact fits.fresh z (by omega)
    case far =>
      intro z j y inside
      rw [cells_at] at inside
      have wider : y.1 < m.next + 1 := by
        by_cases here : z = place n ∧ j = 0
        · rw [if_yes here] at inside
          rcases List.mem_append.mp inside with new | stays
          · have first := (mem_newKids.mp new).1
            omega
          · exact Nat.lt_succ_of_lt (fits.far _ _ y (List.mem_filter.mp stays).1)
        · rw [if_no here] at inside
          by_cases new : z ∈ newKids m.next count
          · rw [if_yes new] at inside
            cases inside
          · rw [if_no new] at inside
            exact Nat.lt_succ_of_lt (fits.far z j y inside)
      exact wider
    case low =>
      intro j now found
      obtain ⟨was, old_root, _⟩ := changed_root found
      exact Nat.lt_succ_of_lt (fits.low j was old_root)
    case twin =>
      intro j j' ra rb found_a found_b soft_a soft_b same
      obtain ⟨was_a, old_a, _, _, _, frozen_a, _⟩ := changed_root found_a
      obtain ⟨was_b, old_b, _, _, _, frozen_b, _⟩ := changed_root found_b
      exact fits.twin j j' was_a was_b old_a old_b (frozen_a.symm.trans soft_a)
        (frozen_b.symm.trans soft_b) same
    case regs =>
      intro r
      exact (fits.regs r).changed (Nat.le_refl _) (fun _ _ => rfl)
        fun tops u y _ apart inside =>
          inside_new (apart.elim id fun kept => Bool.noConfusion kept.1) inside
    case alive =>
      intro j now found
      obtain ⟨was, old_root, same_alive, _⟩ := changed_root found
      rw [same_alive, ← fits.alive j was old_root]
      have low := fits.low j was old_root
      by_cases thrown : place j ∈ (m.cells (place n) 0).filter goes
      · rw [changed_alive_gone (old low) thrown]
        cases value : m.alive (place j) with
        | false => rfl
        | true =>
          have live : was.alive = true := (fits.alive j was old_root).symm.trans value
          have is := gone_tag thrown
          rcases fits.tagged_kind is old_root rfl with soft_j | ⟨_, _, _, pinned⟩
          · rw [fits.roots j was old_root live soft_j] at is
            have level := congrArg Tag.level (Option.some.inj is)
            simp at level
          · have fixed := fits.pin_fixed pinned tag_b part_b (List.mem_filter.mp thrown).1
            simp [Shape.list, Shape.fixed, Shape.flat, Shape.fixedIn] at fixed
      · exact changed_alive_old (old low) thrown
    case roots =>
      intro j now found live soft_j
      obtain ⟨was, old_root, same_alive, same_shape, _, same_frozen, _⟩ := changed_root found
      rw [same_shape]
      exact same_tag (fits.roots j was old_root (same_alive ▸ live)
        (same_frozen.symm.trans soft_j)) (Or.inr (by simp))
    case tops =>
      intro z t found
      rcases cases_of found with ⟨new, is⟩ | ⟨not_new, stays, was⟩
      · subst is
        refine ⟨changed_alive_new new, ?_,
          (fun wrong => absurd wrong (Nat.succ_ne_zero 0)), n,
          changed_live.mpr ⟨root, known, alive⟩, rfl⟩
        intro framed
        have low := fits.outside z framed
        have first := (mem_newKids.mp new).1
        omega
      · obtain ⟨live, unframed, at_top, j, living, here⟩ := fits.tops z t was
        exact ⟨(changed_alive_old not_new stays).trans live, unframed, at_top, j,
          changed_live.mpr living, here⟩
    case down =>
      intro z t j u found own
      rcases cases_of found with ⟨new, is⟩ | ⟨not_new, stays, was⟩
      · subst is
        simp [Shape.part, Shape.flat, Shape.partIn] at own
      · by_cases here : z = place n
        · rw [here, tag_b] at was
          cases was
          have first : j = 0 ∧ u = .leaf := by
            cases j with
            | zero =>
              simp only [Shape.list, Shape.part, Shape.flat, Shape.partIn, Option.some.injEq, Part.own.injEq] at own
              exact ⟨rfl, own.symm⟩
            | succ j => simp [Shape.list, Shape.part, Shape.flat, Shape.partIn] at own
          rw [here, first.1, first.2, cells_at, if_yes ⟨rfl, rfl⟩]
          constructor
          · refine List.nodup_append.mpr ⟨nodup_newKids _ _, nodup.filter _, ?_⟩
            intro a new b' stays' same
            have low := fits.far _ _ b' (List.mem_filter.mp stays').1
            have first := (mem_newKids.mp new).1
            rw [same] at first
            omega
          · intro y inside
            rcases List.mem_append.mp inside with new | stays'
            · exact kid_tag new
            · have parts := List.mem_filter.mp stays'
              have kept : y ∉ (m.cells (place n) 0).filter goes := by
                intro thrown
                have value := (List.mem_filter.mp thrown).2
                simp [value] at parts
              unfold changedTag
              rw [if_no (old (fits.far _ _ y parts.1)), if_no kept]
              exact kids y parts.1
        · obtain ⟨nodup_z, kids_z⟩ := fits.down z t j u was own
          rw [other_cells j (fits.tag_low was) (fun both => here both.1)]
          refine ⟨nodup_z, fun y inside => ?_⟩
          have kept : y ∉ (m.cells (place n) 0).filter goes := by
            intro thrown
            have both := fits.sole z (place n) t _ j 0 u .leaf y was tag_b own part_b inside
              (List.mem_filter.mp thrown).1
            exact here both.1
          unfold changedTag
          rw [if_no (old (fits.far z j y inside)), if_no kept]
          exact kids_z y inside
    case sole =>
      intro z z' t t' j j' u u' y found found' own own' inside inside'
      have old_of : ∀ {w : Blk} {tw : Tag} {e : Nat} {v : Shape},
          changedTag tag m (place n) goes count w = some tw → tw.shape.part e = some (.own v) →
          tag w = some tw ∧ w.1 < m.next := by
        intro w tw e v found_w own_w
        rcases cases_of found_w with ⟨_, is⟩ | ⟨_, _, was⟩
        · subst is
          simp [Shape.part, Shape.flat, Shape.partIn] at own_w
        · exact ⟨was, fits.tag_low was⟩
      obtain ⟨was, low⟩ := old_of found own
      obtain ⟨was', low'⟩ := old_of found' own'
      have split : ∀ {w : Blk} {e : Nat}, w.1 < m.next →
          y ∈ (m.changed (place n) goes count).cells w e →
          (w = place n ∧ e = 0 ∧ y ∈ newKids m.next count) ∨ y ∈ m.cells w e := by
        intro w e low_w among
        rw [cells_at] at among
        by_cases here : w = place n ∧ e = 0
        · rw [if_yes here] at among
          rcases List.mem_append.mp among with new | stays
          · exact Or.inl ⟨here.1, here.2, new⟩
          · rw [here.1, here.2]
            exact Or.inr (List.mem_filter.mp stays).1
        · rw [if_no here, if_no (old low_w)] at among
          exact Or.inr among
      rcases split low inside with ⟨at_b, at_0, new⟩ | was_in
      · rcases split low' inside' with ⟨at_b', at_0', _⟩ | was_in'
        · exact ⟨at_b.trans at_b'.symm, at_0.trans at_0'.symm⟩
        · exact absurd new (old (fits.far z' j' y was_in'))
      · rcases split low' inside' with ⟨_, _, new'⟩ | was_in'
        · exact absurd new' (old (fits.far z j y was_in))
        · exact fits.sole z z' t t' j j' u u' y was was' own own' was_in was_in'
    case up =>
      intro y t found deep
      have root_now : changedTag tag m (place n) goes count (place n) =
          some ⟨place n, .list .leaf, 0⟩ := same_tag tag_b (Or.inr (by simp))
      rcases cases_of found with ⟨new, is⟩ | ⟨not_new, stays, was⟩
      · subst is
        refine ⟨place n, _, 0, root_now, rfl, rfl, rfl, ?_⟩
        rw [cells_at, if_yes ⟨rfl, rfl⟩]
        exact List.mem_append.mpr (Or.inl new)
      · obtain ⟨z, tz, j, known_z, top, level, own, inside⟩ := fits.up y t was deep
        by_cases here : z = place n
        · rw [here, tag_b] at known_z
          cases known_z
          have first : j = 0 := by
            cases j with
            | zero => rfl
            | succ j => simp [Shape.list, Shape.part, Shape.flat, Shape.partIn] at own
          rw [here, first] at inside
          refine ⟨place n, _, 0, root_now, top, level, first ▸ own, ?_⟩
          rw [cells_at, if_yes ⟨rfl, rfl⟩]
          exact List.mem_append.mpr (Or.inr (stays_of inside stays))
        · have kept : z ∉ (m.cells (place n) 0).filter goes := by
            intro thrown
            have is := gone_tag thrown
            rw [known_z] at is
            cases is
            simp [Shape.part, Shape.flat, Shape.partIn] at own
          refine ⟨z, tz, j, ?_, top, level, own, ?_⟩
          · unfold changedTag
            rw [if_no (old (fits.tag_low known_z)), if_no kept]
            exact known_z
          · rw [other_cells j (fits.tag_low known_z) (fun both => here both.1)]
            exact inside
    case owned =>
      intro z live unframed
      by_cases new : z ∈ newKids m.next count
      · exact ⟨_, kid_tag new⟩
      · have parts : z ∉ (m.cells (place n) 0).filter goes ∧ m.alive z = true := by
          by_cases thrown : z ∈ (m.cells (place n) 0).filter goes
          · rw [changed_alive_gone new thrown] at live
            cases live
          · exact ⟨thrown, (changed_alive_old new thrown).symm.trans live⟩
        obtain ⟨t, found⟩ := fits.owned z parts.2 unframed
        refine ⟨t, ?_⟩
        unfold changedTag
        rw [if_no new, if_no parts.1]
        exact found
    case srcs =>
      intro j now found s among
      obtain ⟨was, old_root, _, _, _, _, _, same_srcs, _⟩ := changed_root found
      exact fits.srcs j was old_root s (same_srcs ▸ among)
    case looks =>
      intro z t j u j' now found look found_root here sound y inside
      rcases cases_of found with ⟨new, is⟩ | ⟨not_new, stays, was⟩
      · subst is
        simp [Shape.part, Shape.flat, Shape.partIn] at look
      · obtain ⟨was_root, old_root, _, _, _, _, _, same_srcs, calm, _⟩ := changed_root found_root
        have differ : ¬(z = place n ∧ j = 0) := by
          intro both
          rw [both.1, tag_b] at was
          cases was
          rw [both.2] at look
          simp [Shape.list, Shape.part, Shape.flat, Shape.partIn] at look
        rw [other_cells j (fits.tag_low was) differ] at inside
        rw [same_srcs]
        exact inside_new (calm sound).2
          (fits.looks z t j u j' was_root was look old_root here (calm sound).1 y inside)
    case sized =>
      intro z t found
      rcases cases_of found with ⟨new, is⟩ | ⟨not_new, stays, was⟩
      · subst is
        exact Nat.zero_le _
      · have same : (m.changed (place n) goes count).size z = m.size z := by
          dsimp only [Machine.changed]
          rw [if_no not_new]
        rw [same]
        exact fits.sized z t was
    case choice =>
      intro z t found
      rcases cases_of found with ⟨new, is⟩ | ⟨not_new, stays, was⟩
      · subst is
        exact Shape.chosen_plain Shape.leaf_plain _
      · by_cases here : z = place n
        · rw [here, tag_b] at was
          cases was
          exact Shape.chosen_plain Shape.list_plain _
        · have same : (m.changed (place n) goes count).cells z = m.cells z :=
            funext fun j => other_cells j (fits.tag_low was) (fun both => here both.1)
          rw [same]
          exact fits.choice z t was
    case choices =>
      intro j now t y found frozen under
      obtain ⟨was, old_root, _, same_shape, _, same_frozen, _⟩ := changed_root found
      rw [same_shape] at under
      exact fits.choices_kept kept old_root (same_frozen.symm.trans frozen) under
    case empties =>
      intro j now found live soft_j e among
      obtain ⟨was, old_root, same_alive, _, _, same_frozen, _, _, _, empty⟩ := changed_root found
      obtain ⟨other, was_empty⟩ := empty e among
      rw [other_cells e (fits.low j was old_root)
        (fun both => fits.apart old_root known other soft both.1)]
      exact fits.empties j was old_root (same_alive ▸ live) (same_frozen.symm.trans soft_j) e
        was_empty
    case outside =>
      intro z framed
      exact Nat.lt_succ_of_lt (fits.outside z framed)
    case lents =>
      intro j now found lent soft_j
      obtain ⟨was, old_root, _, _, same_lent, same_frozen, _⟩ := changed_root found
      exact fits.lents j was old_root (same_lent ▸ lent) (same_frozen.symm.trans soft_j)
    case guests =>
      intro z form lent
      obtain ⟨j, was, found, here, live, is_lent, same_shape, same_frozen⟩ :=
        fits.guests z form lent
      obtain ⟨now, found_now, alive', shape', lent', frozen', _⟩ := changed_known (n := n) found
      exact ⟨j, now, found_now, here, alive'.trans live, lent'.trans is_lent,
        shape'.trans same_shape, frozen'.trans same_frozen⟩
    case named =>
      intro j now e found role
      obtain ⟨was, old_root, _, same_shape, _, _, same_param, _⟩ := changed_root found
      rw [same_shape]
      exact fits.named j was e old_root (same_param ▸ role)
    case views =>
      intro j now found frozen
      obtain ⟨was, old_root, _, same_shape, same_lent, same_frozen, _⟩ := changed_root found
      obtain ⟨lent, kinds⟩ := fits.view_kept kept old_root (same_frozen.symm.trans frozen)
      refine ⟨same_lent.trans lent, ?_⟩
      rw [same_shape]
      exact kinds
    case gazes =>
      intro j now t y e u found frozen sound under look z among
      obtain ⟨was, old_root, _, same_shape, _, same_frozen, _, same_srcs, calm, _⟩ :=
        changed_root found
      rw [same_shape] at under
      rw [same_srcs]
      exact inside_new (calm sound).2 (fits.gaze_kept kept old_root
        (same_frozen.symm.trans frozen) (calm sound).1 under look z among)
    case firms =>
      refine fits.firms_after ?_
      intro r tops u firm seen
      have same_seen : c.seen r = (c.changed n).seen r := by
        dsimp only [Check.changed] at seen ⊢
        cases was : c.seen r with
        | null => rfl
        | plain => rfl
        | gone => rfl
        | root j => rfl
        | item names t =>
          rw [was] at seen
          by_cases among : n ∈ names
          · simp [among] at seen
          · simp [among]
        | loose names t =>
          rw [was] at seen
          by_cases among : n ∈ names
          · simp [among] at seen
          · simp [among]
      refine ⟨firm, same_seen, rfl, ?_⟩
      intro t _ root' found' alive'
      obtain ⟨was, old_root, same_alive, same_shape, _⟩ := changed_root found'
      refine ⟨was, old_root, same_alive ▸ alive', same_shape.symm, rfl, ?_⟩
      intro y way
      exact fits.firm_moved tag_b rfl (fun z j low differ => other_cells j low differ) old_root
        (same_alive ▸ alive') way
    case notes =>
      -- A root that is still noted is another root: its value keeps its cells.
      have grows : ∀ {j : Nat} {now : Root}, j ≠ n → c.root j = some now → now.alive = true →
          ∀ u y e, Under m.cells now.shape (place j) u y → ∀ z ∈ m.cells y e,
            z ∈ (m.changed (place n) goes count).cells y e := by
        intro j now other found live u y e under z inside
        have differ : y ≠ place n := by
          intro same
          cases frozen : now.frozen with
          | false =>
            obtain ⟨ty, known_y, _, top_y⟩ := fits.under_root found live frozen under
            rw [same, tag_b] at known_y
            cases known_y
            exact other (fits.one n j root now known found top_y soft).symm
          | true =>
            rcases (fits.views j now found frozen).2 with framed | pinned
            · have in_frame := (framed u y under).1
              rw [same] at in_frame
              exact (fits.tops _ _ tag_b).2.1 in_frame
            · obtain ⟨ty, _, _, known_y, _, deep, _⟩ := fits.pin_part pinned under
              rw [same, tag_b] at known_y
              cases known_y
              exact deep rfl
        rw [other_cells e (fits.under_low found live under) fun both => differ both.1]
        exact inside
      have low_n := fits.known_lt known
      refine fits.notes.after (Nat.le_refl _) ?_ ?_ ?_ ?_ ?_ ?_
      · intro r j e found
        exact ⟨(Note.way_left found).1, rfl⟩
      · intro r j e found
        exact ⟨(Note.came_left found).1, rfl⟩
      · intro j now _ found live
        obtain ⟨was, old_root, same_alive, same_shape, _⟩ := changed_root found
        exact ⟨was, old_root, same_alive ▸ live, same_shape.symm, rfl,
          fun e inside => (changed_full found old_root e inside).1⟩
      · intro j now far found
        obtain ⟨was, old_root, _⟩ := changed_root found
        exact (fits.no_far old_root far).elim
      · intro r j e x now found value known_j live _ below
        have other : j ≠ n := by simpa using (Note.way_left found).2
        exact below.along fun u y k _ w _ above _ inside _ =>
          grows other known_j live u y k above w inside
      · intro j now e known_j live still some_cell
        have other : j ≠ n := by
          intro same
          obtain ⟨root', found', either⟩ := still
          rcases either with inside | ⟨r, came⟩
          · have never := (changed_full found' known_j e inside).2 same
            cases never
          · have never := (Note.came_left came).2
            simp [same] at never
        cases items : m.cells (place j) e with
        | nil => exact absurd items some_cell
        | cons z rest =>
          intro none_left
          have inside := grows other known_j live _ _ e .self z (by rw [items]; simp)
          rw [none_left] at inside
          cases inside
  exact ⟨fits_after, kept⟩

end Tz.Ledger
