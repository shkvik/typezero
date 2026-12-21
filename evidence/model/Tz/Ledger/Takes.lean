import Tz.Ledger.Changes

/-!
An address is taken out of an owning part of a block: what it points at, with all that
owns, is a value of its own from then on. After that the check still describes the machine.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)} {origin : Nat → Option Blk}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

open Classical in
/-- The parts of values after the block `x` was taken out of a value: what is under `x` is
a part of the value with the top `x`, `shift` less deep. -/
noncomputable def takenTag (tag : Blk → Option Tag) (cells : Blk → Nat → List Blk)
    (s : Shape) (x : Blk) (shift : Nat) (z : Blk) : Option Tag :=
  if ∃ t, Under cells s x t z then (tag z).map fun t => ⟨x, t.shape, t.level - shift⟩
  else tag z

open Classical in
theorem takenTag_some {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk} {s : Shape}
    {x z : Blk} {shift : Nat} {after : Tag}
    (found : takenTag tag cells s x shift z = some after) :
    ((∃ t, Under cells s x t z) ∧
        ∃ was, tag z = some was ∧ after = ⟨x, was.shape, was.level - shift⟩) ∨
      ((¬∃ t, Under cells s x t z) ∧ tag z = some after) := by
  unfold takenTag at found
  by_cases under : ∃ t, Under cells s x t z
  · rw [if_yes under] at found
    cases was : tag z with
    | none => simp [was] at found
    | some old =>
      rw [was] at found
      exact Or.inl ⟨under, old, rfl, (Option.some.inj found).symm⟩
  · rw [if_no under] at found
    exact Or.inr ⟨under, found⟩

open Classical in
theorem takenTag_in {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk} {s : Shape}
    {x z : Blk} {shift : Nat} {was : Tag} (under : ∃ t, Under cells s x t z)
    (found : tag z = some was) :
    takenTag tag cells s x shift z = some ⟨x, was.shape, was.level - shift⟩ := by
  unfold takenTag
  rw [if_yes under, found]
  rfl

open Classical in
theorem takenTag_out {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk} {s : Shape}
    {x z : Blk} {shift : Nat} (apart : ¬∃ t, Under cells s x t z) :
    takenTag tag cells s x shift z = tag z := by
  unfold takenTag
  rw [if_no apart]

theorem taken_root {c : Check} {r n j : Nat} {list now : Root} {s : Shape}
    (found : ((c.changed n).taken r n list s).root j = some now) :
    (j = c.next ∧ now = { alive := true, shape := s, srcs := list.srcs
                          stale := list.stale || list.srcs.contains n }) ∨
      (j ≠ c.next ∧ (c.changed n).root j = some now) := by
  dsimp only [Check.taken] at found
  have same : (c.changed n).next = c.next := rfl
  rw [same] at found
  by_cases here : j = c.next
  · rw [if_yes here] at found
    exact Or.inl ⟨here, (Option.some.inj found).symm⟩
  · rw [if_no here] at found
    exact Or.inr ⟨here, found⟩

/-- A block is taken out of an owning part of a block inside the value of a root the
function may change. -/
theorem Fits.taken (fits : Fits frame guest origin place tag c m) (r : Nat) {n i : Nat}
    {list : Root} {s : Shape} {b x : Blk} {tb : Tag} (known_n : c.root n = some list)
    (soft : list.frozen = false) (known_b : tag b = some tb)
    (top_b : tb.top = place n) (part : tb.shape.part i = some (.own s))
    (inside_x : x ∈ m.cells b i) :
    Fits frame guest origin (fun k => if k = c.next then x else place k)
      (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n).taken r n list s)
      ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)) ∧
      Kept frame guest m ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)) := by
  obtain ⟨nodup_b, kids_b⟩ := fits.down b tb i s known_b part
  have known_x : tag x = some ⟨place n, s, tb.level + 1⟩ := top_b ▸ kids_b x inside_x
  have forest := fits.forest
  -- What is under the block that is taken.
  have sub_tag : ∀ {z : Blk} {t : Shape}, Under m.cells s x t z →
      ∃ tz, tag z = some tz ∧ tz.shape = t ∧ tz.top = place n ∧ tb.level + 1 ≤ tz.level ∧
        (tz.level = tb.level + 1 → z = x) := by
    intro z t under
    exact forest.under known_x under
  have b_out : ¬∃ t, Under m.cells s x t b := by
    intro ⟨t, under⟩
    obtain ⟨tz, found, _, _, deeper, _⟩ := sub_tag under
    rw [known_b] at found
    cases found
    omega
  have sibling_out : ∀ {y : Blk}, y ∈ m.cells b i → y ≠ x → ¬∃ t, Under m.cells s x t y := by
    intro y inside other ⟨t, under⟩
    obtain ⟨tz, found, _, _, _, here⟩ := sub_tag under
    rw [kids_b y inside] at found
    cases found
    exact other (here rfl)
  have kid_in : ∀ {z y : Blk} {tz : Tag} {j : Nat} {u : Shape}, (∃ t, Under m.cells s x t z) →
      tag z = some tz → tz.shape.part j = some (.own u) → y ∈ m.cells z j →
      ∃ t, Under m.cells s x t y := by
    intro z y tz j u ⟨t, under⟩ found own inside
    obtain ⟨tz', found', shape', _⟩ := sub_tag under
    rw [found] at found'
    cases found'
    exact ⟨u, .down under (shape' ▸ own) inside⟩
  have parent_in : ∀ {z y : Blk} {tz : Tag} {j : Nat} {u : Shape},
      (¬∃ t, Under m.cells s x t z) → tag z = some tz → tz.shape.part j = some (.own u) →
      y ∈ m.cells z j → (∃ t, Under m.cells s x t y) → y = x ∧ z = b ∧ j = i := by
    intro z y tz j u apart found own inside ⟨t, under⟩
    have is_x : y = x := by
      cases under with
      | self => rfl
      | down above part' inside' =>
        exfalso
        obtain ⟨tz', found', shape', _⟩ := sub_tag above
        have both := fits.sole z _ tz tz' j _ u _ y found found' own (shape' ▸ part') inside
          inside'
        exact apart ⟨_, both.1 ▸ above⟩
    have both := fits.sole z b tz tb j i u s y found known_b own part inside (is_x ▸ inside_x)
    exact ⟨is_x, both.1, both.2⟩
  have erased : ∀ {y : Blk}, y ∈ (m.cells b i).erase x ↔ y ∈ m.cells b i ∧ y ≠ x := by
    intro y
    rw [nodup_b.mem_erase_iff]
    exact ⟨fun both => ⟨both.2, both.1⟩, fun both => ⟨both.2, both.1⟩⟩
  have cells_at : ∀ (z : Blk) (j : Nat),
      ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells z j =
        if z = b ∧ j = i then (m.cells b i).erase x else m.cells z j := fun _ _ => rfl
  have less : ∀ {z : Blk} {j : Nat} {y : Blk},
      y ∈ ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells z j →
      y ∈ m.cells z j := by
    intro z j y among
    rw [cells_at] at among
    by_cases here : z = b ∧ j = i
    · rw [if_yes here] at among
      rw [here.1, here.2]
      exact (erased.mp among).1
    · rw [if_no here] at among
      exact among
  have x_alive : m.alive x = true := (fits.tops x _ known_x).1
  have x_not_root : ∀ {j : Nat} {root : Root}, c.root j = some root → x ≠ place j := by
    intro j root found same
    cases live : root.alive with
    | false =>
      have dead := fits.alive j root found
      rw [← same, x_alive, live] at dead
      cases dead
    | true =>
      have top_tag := fits.roots j root found live
      rw [← same, known_x] at top_tag
      have level := congrArg Tag.level (Option.some.inj top_tag)
      simp at level
  have below : ∀ {j : Nat} {root : Root}, c.root j = some root → j ≠ c.next := by
    intro j root found same
    have low := fits.known_lt found
    omega
  have same_place : ∀ {j : Nat}, j ≠ c.next →
      (if j = c.next then x else place j) = place j := fun other => if_no other
  have old_root : ∀ {j : Nat} {now : Root},
      ((c.changed n).taken r n list s).root j = some now → j ≠ c.next →
      ∃ was, c.root j = some was ∧ now.alive = was.alive ∧ now.shape = was.shape ∧
        now.lent = was.lent ∧ now.frozen = was.frozen ∧ now.param = was.param ∧
        now.srcs = was.srcs ∧ (now.stale = false → was.stale = false ∧ n ∉ was.srcs) ∧
        ∀ e ∈ now.empty, j ≠ n ∧ e ∈ was.empty := by
    intro j now found other
    rcases taken_root found with ⟨here, _⟩ | ⟨_, was⟩
    · exact absurd here other
    · exact changed_root was
  have keep_root : ∀ {j : Nat} {was : Root}, c.root j = some was →
      ∃ now, ((c.changed n).taken r n list s).root j = some now ∧ now.alive = was.alive ∧
        now.shape = was.shape ∧ now.lent = was.lent ∧ now.frozen = was.frozen ∧
        now.param = was.param := by
    intro j was found
    obtain ⟨now, found_now, rest⟩ := changed_known (n := n) found
    refine ⟨now, ?_, rest⟩
    dsimp only [Check.taken]
    have same : (c.changed n).next = c.next := rfl
    rw [same, if_no (below found)]
    exact found_now
  have new_root : ((c.changed n).taken r n list s).root c.next =
      some { alive := true, shape := s, srcs := list.srcs
             stale := list.stale || list.srcs.contains n } := by
    dsimp only [Check.taken]
    have same : (c.changed n).next = c.next := rfl
    rw [same, if_yes rfl]
  have live_old : ∀ {j : Nat}, j ≠ c.next → ((c.changed n).taken r n list s).Live j →
      c.Live j := by
    intro j other ⟨now, found, live⟩
    obtain ⟨was, old, same_alive, _⟩ := old_root found other
    exact ⟨was, old, same_alive ▸ live⟩
  have live_new : ∀ {j : Nat}, c.Live j → ((c.changed n).taken r n list s).Live j := by
    intro j ⟨was, found, live⟩
    obtain ⟨now, found_now, same_alive, _⟩ := keep_root found
    exact ⟨now, found_now, same_alive.trans live⟩
  have inside_new : ∀ (tops : List Nat) (u : Shape) (y : Blk), (∀ t ∈ tops, t < c.next) →
      n ∉ tops → Inside place tag c tops u y →
      Inside (fun k => if k = c.next then x else place k)
        (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n).taken r n list s) tops u y := by
    intro tops u y low apart inside living
    obtain ⟨tg, known_y, shape_y, t, among, top⟩ :=
      inside fun t among => live_old (Nat.ne_of_lt (low t among)) (living t among)
    obtain ⟨root_t, found_t, _⟩ := live_old (Nat.ne_of_lt (low t among)) (living t among)
    have out : ¬∃ t', Under m.cells s x t' y := by
      intro ⟨t', under⟩
      obtain ⟨tz, found, _, top_z, _⟩ := sub_tag under
      rw [known_y] at found
      cases found
      have same := fits.one t n root_t list found_t known_n (top.symm.trans top_z)
      exact apart (same ▸ among)
    refine ⟨tg, ?_, shape_y, t, among, ?_⟩
    · rw [takenTag_out out]
      exact known_y
    · try dsimp only
      rw [same_place (Nat.ne_of_lt (low t among))]
      exact top
  have fits_after : Fits frame guest origin (fun k => if k = c.next then x else place k)
      (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n).taken r n list s)
      ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)) := by
    constructor
    case unseen =>
      intro j far
      have beyond : c.next + 1 ≤ j := far
      dsimp only [Check.taken, Check.changed]
      rw [if_no (by omega), fits.unseen j (by omega)]
      rfl
    case fresh => exact fits.fresh
    case far => exact fun z j y among => fits.far z j y (less among)
    case low =>
      intro j now found
      try dsimp only
      rcases taken_root found with ⟨here, _⟩ | ⟨other, _⟩
      · rw [if_yes here]
        exact fits.far b i x inside_x
      · obtain ⟨was, old, _⟩ := old_root found other
        rw [if_no other]
        exact fits.low j was old
    case one =>
      intro j j' ra rb found_a found_b same
      try dsimp only at same
      by_cases new_a : j = c.next
      · by_cases new_b : j' = c.next
        · rw [new_a, new_b]
        · obtain ⟨was, old, _⟩ := old_root found_b new_b
          rw [if_yes new_a, if_no new_b] at same
          exact absurd same (x_not_root old)
      · obtain ⟨was_a, old_a, _⟩ := old_root found_a new_a
        by_cases new_b : j' = c.next
        · rw [if_no new_a, if_yes new_b] at same
          exact absurd same.symm (x_not_root old_a)
        · obtain ⟨was_b, old_b, _⟩ := old_root found_b new_b
          rw [if_no new_a, if_no new_b] at same
          exact fits.one j j' was_a was_b old_a old_b same
    case regs =>
      intro q
      by_cases here : q = r
      · have seen : ((c.changed n).taken r n list s).seen q = .root c.next := by
          dsimp only [Check.taken]
          rw [if_yes here]
          rfl
        have value : ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).reg q = .ptr x := by
          dsimp only [Machine.set, Machine.write]
          rw [if_yes here]
        rw [seen, value]
        exact ⟨Nat.lt_succ_self _, by simp⟩
      · have seen : ((c.changed n).taken r n list s).seen q = (c.changed n).seen q := by
          dsimp only [Check.taken]
          rw [if_no here]
        have value : ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).reg q = m.reg q := by
          dsimp only [Machine.set, Machine.write]
          rw [if_no here]
        rw [seen, value]
        exact (fits.regs q).changed (Nat.le_succ _)
          (fun j low => same_place (Nat.ne_of_lt low)) inside_new
    case alive =>
      intro j now found
      try dsimp only
      rcases taken_root found with ⟨here, is⟩ | ⟨other, _⟩
      · rw [if_yes here, is]
        exact x_alive
      · obtain ⟨was, old, same_alive, _⟩ := old_root found other
        rw [if_no other, same_alive]
        exact fits.alive j was old
    case roots =>
      intro j now found live
      try dsimp only
      rcases taken_root found with ⟨here, is⟩ | ⟨other, _⟩
      · rw [if_yes here, takenTag_in ⟨s, .self⟩ known_x, is]
        simp
      · obtain ⟨was, old, same_alive, same_shape, _⟩ := old_root found other
        have top_tag := fits.roots j was old (same_alive ▸ live)
        have out : ¬∃ t, Under m.cells s x t (place j) := by
          intro ⟨t, under⟩
          obtain ⟨tz, found_z, _, _, deeper, _⟩ := sub_tag under
          rw [top_tag] at found_z
          cases found_z
          exact Nat.not_succ_le_zero _ deeper
        rw [if_no other, takenTag_out out, same_shape]
        exact top_tag
    case tops =>
      intro z t found
      rcases takenTag_some found with ⟨under, was, known_z, is⟩ | ⟨out, known_z⟩
      · obtain ⟨live, unframed, _, _⟩ := fits.tops z was known_z
        obtain ⟨t0, under⟩ := under
        obtain ⟨tz, found_z, _, _, deeper, here⟩ := sub_tag under
        rw [known_z] at found_z
        cases found_z
        refine ⟨live, unframed, ?_, c.next, ⟨_, new_root, rfl⟩, ?_⟩
        · intro zero
          rw [is] at zero ⊢
          try dsimp only at zero ⊢
          exact here (by omega)
        · rw [is]
          simp
      · obtain ⟨live, unframed, at_top, j, living, here⟩ := fits.tops z t known_z
        obtain ⟨root_j, found_j, _⟩ := id living
        refine ⟨live, unframed, at_top, j, live_new living, ?_⟩
        try dsimp only
        rw [same_place (below found_j)]
        exact here
    case down =>
      intro z t j u found own
      rcases takenTag_some found with ⟨under, was, known_z, is⟩ | ⟨out, known_z⟩
      · have shape_same : was.shape.part j = some (.own u) := by
          rw [is] at own
          exact own
        obtain ⟨nodup, kids⟩ := fits.down z was j u known_z shape_same
        have not_b : ¬(z = b ∧ j = i) := fun both => b_out (both.1 ▸ under)
        rw [cells_at, if_no not_b]
        refine ⟨nodup, fun y inside => ?_⟩
        obtain ⟨t0, under0⟩ := under
        obtain ⟨tz, found_z, _, _, deeper, _⟩ := sub_tag under0
        rw [known_z] at found_z
        cases found_z
        rw [takenTag_in (kid_in ⟨t0, under0⟩ known_z shape_same inside) (kids y inside), is]
        have sum : was.level + 1 - (tb.level + 1) = was.level - (tb.level + 1) + 1 := by omega
        simp only [sum]
      · obtain ⟨nodup, kids⟩ := fits.down z t j u known_z own
        rw [cells_at]
        by_cases here : z = b ∧ j = i
        · rw [if_yes here]
          refine ⟨nodup_b.erase x, fun y inside => ?_⟩
          obtain ⟨was_in, other⟩ := erased.mp inside
          rw [takenTag_out (sibling_out was_in other)]
          exact kids y (by rw [here.1, here.2]; exact was_in)
        · rw [if_no here]
          refine ⟨nodup, fun y inside => ?_⟩
          have out_y : ¬∃ t', Under m.cells s x t' y := by
            intro under
            obtain ⟨_, at_b, at_i⟩ := parent_in out known_z own inside under
            exact here ⟨at_b, at_i⟩
          rw [takenTag_out out_y]
          exact kids y inside
    case sole =>
      intro z z' t t' j j' u u' y found found' own own' inside inside'
      have old_of : ∀ {w : Blk} {tw : Tag},
          takenTag tag m.cells s x (tb.level + 1) w = some tw →
          ∃ was, tag w = some was ∧ was.shape = tw.shape := by
        intro w tw found_w
        rcases takenTag_some found_w with ⟨_, was, known_w, is⟩ | ⟨_, known_w⟩
        · exact ⟨was, known_w, by rw [is]⟩
        · exact ⟨tw, known_w, rfl⟩
      obtain ⟨was, known_z, shape⟩ := old_of found
      obtain ⟨was', known_z', shape'⟩ := old_of found'
      exact fits.sole z z' was was' j j' u u' y known_z known_z' (shape ▸ own) (shape' ▸ own')
        (less inside) (less inside')
    case up =>
      intro y t found deep
      rcases takenTag_some found with ⟨under, was, known_y, is⟩ | ⟨out, known_y⟩
      · obtain ⟨t0, under0⟩ := under
        cases under0 with
        | self =>
          exfalso
          rw [known_x] at known_y
          cases known_y
          rw [is] at deep
          simp at deep
        | down above part' inside' =>
          rename_i tz_shape z j
          obtain ⟨tz, found_z, shape_z, _, deeper, _⟩ := sub_tag above
          have kid := (fits.down z tz j _ found_z (shape_z ▸ part')).2 y inside'
          rw [known_y] at kid
          cases kid
          have not_b : ¬(z = b ∧ j = i) := fun both => b_out ⟨_, both.1 ▸ above⟩
          refine ⟨z, _, j, takenTag_in ⟨_, above⟩ found_z, ?_, ?_, ?_, ?_⟩
          · rw [is]
          · rw [is]
            try dsimp only
            omega
          · rw [is]
            exact shape_z ▸ part'
          · rw [cells_at, if_no not_b]
            exact inside'
      · obtain ⟨z, tz, j, known_z, top, level, own, inside⟩ := fits.up y t known_y deep
        have out_z : ¬∃ t', Under m.cells s x t' z :=
          fun under => out (kid_in under known_z own inside)
        refine ⟨z, tz, j, by rw [takenTag_out out_z]; exact known_z, top, level, own, ?_⟩
        rw [cells_at]
        by_cases here : z = b ∧ j = i
        · rw [if_yes here]
          refine erased.mpr ⟨by rw [← here.1, ← here.2]; exact inside, ?_⟩
          intro is_x
          exact out ⟨s, is_x ▸ .self⟩
        · rw [if_no here]
          exact inside
    case owned =>
      intro z live unframed
      obtain ⟨t, known_z⟩ := fits.owned z live unframed
      by_cases under : ∃ t', Under m.cells s x t' z
      · exact ⟨_, takenTag_in under known_z⟩
      · exact ⟨t, by rw [takenTag_out under]; exact known_z⟩
    case srcs =>
      intro j now found q among
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at among
        exact Nat.lt_succ_of_lt (fits.srcs n list known_n q among)
      · obtain ⟨was, old, _, _, _, _, _, same_srcs, _⟩ := old_root found other
        exact Nat.lt_succ_of_lt (fits.srcs j was old q (same_srcs ▸ among))
    case looks =>
      intro z t j u j' now found look found_root here sound y inside
      have not_b : ¬(z = b ∧ j = i) := by
        intro both
        rw [both.1, takenTag_out b_out, known_b] at found
        cases found
        rw [both.2, part] at look
        cases look
      rw [cells_at, if_no not_b] at inside
      try dsimp only at here
      rcases takenTag_some found with ⟨under, was, known_z, is⟩ | ⟨out, known_z⟩
      · have look_was : was.shape.part j = some (.look u) := by
          rw [is] at look
          exact look
        obtain ⟨t0, under0⟩ := under
        obtain ⟨tz, found_z, _, top_z, _⟩ := sub_tag under0
        rw [known_z] at found_z
        cases found_z
        have is_new : j' = c.next := by
          apply Classical.byContradiction
          intro other
          obtain ⟨was_root, old, _⟩ := old_root found_root other
          rw [if_no other, is] at here
          exact x_not_root old here.symm
        rw [is_new, new_root] at found_root
        cases found_root
        have calm : list.stale = false ∧ n ∉ list.srcs := by
          have both : (list.stale || list.srcs.contains n) = false := sound
          simp only [Bool.or_eq_false_iff, List.contains_eq_mem, decide_eq_false_iff_not] at both
          exact both
        exact inside_new list.srcs u y (fits.srcs n list known_n) calm.2
          (fits.looks z was j u n list known_z look_was known_n top_z.symm calm.1 y inside)
      · have old_j : j' ≠ c.next := by
          intro is_new
          rw [if_yes is_new] at here
          obtain ⟨k, root_k, found_k, _, there⟩ := fits.top known_z
          exact x_not_root found_k (here.trans there.symm)
        obtain ⟨was_root, old, _, _, _, _, _, same_srcs, calm, _⟩ := old_root found_root old_j
        rw [if_no old_j] at here
        rw [same_srcs]
        exact inside_new was_root.srcs u y (fits.srcs j' was_root old) (calm sound).2
          (fits.looks z t j u j' was_root known_z look old here (calm sound).1 y inside)
    case sized =>
      intro z t found
      rcases takenTag_some found with ⟨_, was, known_z, is⟩ | ⟨_, known_z⟩
      · rw [is]
        exact fits.sized z was known_z
      · exact fits.sized z t known_z
    case empties =>
      intro j now found live e among
      try dsimp only
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at among
        cases among
      · obtain ⟨was, old, same_alive, _, _, _, _, _, _, empty⟩ := old_root found other
        have was_empty := fits.empties j was old (same_alive ▸ live) e (empty e among).2
        rw [if_no other, cells_at]
        by_cases here : place j = b ∧ e = i
        · rw [if_yes here]
          rw [here.1, here.2] at was_empty
          rw [was_empty]
          rfl
        · rw [if_no here]
          exact was_empty
    case outside => exact fits.outside
    case lents =>
      intro j now found lent
      try dsimp only
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at lent
        cases lent
      · obtain ⟨was, old, _, _, same_lent, _⟩ := old_root found other
        rw [if_no other]
        exact fits.lents j was old (same_lent ▸ lent)
    case guests =>
      intro z shape frozen lent
      obtain ⟨j, was, found, here, live, is_lent, same_shape, same_frozen⟩ :=
        fits.guests z shape frozen lent
      obtain ⟨now, found_now, alive', shape', lent', frozen', _⟩ := keep_root found
      refine ⟨j, now, found_now, ?_, alive'.trans live, lent'.trans is_lent,
        shape'.trans same_shape, frozen'.trans same_frozen⟩
      try dsimp only
      rw [same_place (below found)]
      exact here
    case named =>
      intro j now e found role
      try dsimp only
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at role
        cases role
      · obtain ⟨was, old, _, _, _, _, same_param, _⟩ := old_root found other
        rw [if_no other]
        exact fits.named j was e old (same_param ▸ role)
  refine ⟨fits_after, fits.kept (Nat.le_refl _) (fun z differ _ => absurd rfl differ) ?_
    (fun _ _ => rfl)⟩
  intro z differ _
  have here : z = b := by
    apply Classical.byContradiction
    intro other
    apply differ
    funext j
    rw [cells_at, if_no (fun both => other both.1)]
  exact ⟨tb, n, list, here ▸ known_b, known_n, top_b.symm, soft⟩

end Tz.Ledger
