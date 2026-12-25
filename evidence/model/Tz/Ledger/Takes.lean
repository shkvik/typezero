import Tz.Ledger.Changes

/-!
An address is taken out of an owning part of a block: what it points at, with all that
owns, is a value of its own from then on. After that the check still describes the machine.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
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

theorem taken_root {c : Check} {r n j : Nat} {keep spares sides : Nat → Bool} {list now : Root}
    {s : Shape} (found : ((c.changed n keep spares sides).taken r n list s).root j = some now) :
    (j = c.next ∧ now = { alive := true, shape := s, srcs := list.srcs
                          stale := list.stale || list.srcs.contains n }) ∨
      (j ≠ c.next ∧ (c.changed n keep spares sides).root j = some now) := by
  dsimp only [Check.taken] at found
  have same : (c.changed n keep spares sides).next = c.next := rfl
  rw [same] at found
  by_cases here : j = c.next
  · rw [if_yes here] at found
    exact Or.inl ⟨here, (Option.some.inj found).symm⟩
  · rw [if_no here] at found
    exact Or.inr ⟨here, found⟩

/-- A register that holds a look into alive values, at a block of a shape that cannot be the
block `x` nor under it, does not point at `x` nor under it. -/
theorem Fits.apart_out (fits : Fits frame guest origin place tag c m) {s : Shape} {x : Blk}
    {tx : Tag} (known_x : tag x = some tx) (shape_x : tx.shape = s) {q : Nat}
    (far : c.apart s q = true) (lively : c.lively q = true) {y : Blk}
    (value : m.reg q = .ptr y) : ¬∃ t, Under m.cells s x t y := by
  have alive_of : ∀ {tops : List Nat},
      (tops.all fun t => ((c.root t).map (·.alive)).getD false) = true →
      ∀ t ∈ tops, c.Live t := by
    intro tops all t among
    have one := List.all_eq_true.mp all t among
    cases found : c.root t with
    | none => simp [found] at one
    | some root => exact ⟨root, found, by simpa [found] using one⟩
  have inside : ∃ tops u, u ≠ s ∧ s.holds u = false ∧ (∀ t ∈ tops, c.Live t) ∧
      Inside place tag c m.cells tops u y := by
    have agrees := fits.regs q
    unfold Check.apart at far
    unfold Check.lively at lively
    cases seen : c.seen q with
    | null => simp [seen] at far
    | plain => simp [seen] at far
    | root n => simp [seen] at far
    | gone => simp [seen] at far
    | item tops u =>
      rw [seen] at agrees far lively
      obtain ⟨_, y', same, inside⟩ := agrees
      rw [value] at same
      cases same
      have both : u ≠ s ∧ s.holds u = false := by simpa using far
      exact ⟨tops, u, both.1, both.2, alive_of lively, inside⟩
    | loose tops u =>
      rw [seen] at agrees far lively
      obtain ⟨_, null | ⟨y', same, inside⟩⟩ := agrees
      · rw [value] at null
        cases null
      · rw [value] at same
        cases same
        have both : u ≠ s ∧ s.holds u = false := by simpa using far
        exact ⟨tops, u, both.1, both.2, alive_of lively, inside⟩
  obtain ⟨tops, u, differ, shallow, living, inside⟩ := inside
  intro ⟨t', under⟩
  obtain ⟨tz, known_y, shape_z, _⟩ := fits.forest.under known_x (shape_x ▸ under)
  have is_u : tz.shape = u := by
    obtain ⟨t, _, within⟩ := inside living
    rcases within with ⟨tg, known, shape_y, _⟩ | ⟨view, found, frozen, above⟩
    · rw [known_y] at known
      cases known
      exact shape_y
    · rcases (fits.views t view found frozen).2 with framed | pinned
      · exact absurd (framed u y above).1 (fits.tops y tz known_y).2.1
      · obtain ⟨ty, _, _, known, shape_y, _⟩ := fits.pin_part pinned above
        rw [known_y] at known
        cases known
        exact shape_y
  rcases under_holds under with ⟨same, _⟩ | deeper
  · exact differ (is_u.symm.trans (shape_z.trans same))
  · rw [← shape_z, is_u, shallow] at deeper
    cases deeper

/-- A block is taken out of an owning part of a block inside the value of a root the
function may change. -/
theorem Fits.taken (fits : Fits frame guest origin place tag c m) (r : Nat) {n i : Nat}
    {list : Root} {s : Shape} {b x : Blk} {tb : Tag} (known_n : c.root n = some list)
    (soft : list.frozen = false) (known_b : tag b = some tb)
    (top_b : tb.top = place n) (part : tb.shape.part i = some (.own s))
    (inside_x : x ∈ m.cells b i) (keep spares sides : Nat → Bool)
    (sure : ∀ q, keep q = true →
      (tb.shape.fixed i = false ∧ (c.firm q = true ∨ c.apart s q = true)) ∨
        ∀ y, m.reg q = .ptr y → ¬∃ t, Under m.cells s x t y)
    (spare : ∀ j, spares j = true → ¬(place n = b ∧ j = i))
    (aside : ∀ q, sides q = true → ∀ y, m.reg q = .ptr y → ¬∃ t, Under m.cells s x t y)
    (safe : list.lent = true → tb.shape.fixed i = false)
    (plain : tb.shape.picked i = false) :
    Fits frame guest origin (fun k => if k = c.next then x else place k)
      (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n keep spares sides).taken r n list s)
      ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)) ∧
      Kept frame guest m ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)) := by
  obtain ⟨nodup_b, kids_b⟩ := fits.down b tb i s known_b part
  have known_x : tag x = some ⟨place n, s, tb.level + 1⟩ := top_b ▸ kids_b x inside_x
  have loose_or : tb.shape.fixed i = false ∨
      ∀ k rk, c.root k = some rk → place k = tb.top → rk.lent = false := by
    cases lent_n : list.lent with
    | true => exact Or.inl (safe lent_n)
    | false =>
      refine Or.inr fun k rk found_k here_k => ?_
      have same := fits.one n k list rk known_n found_k (here_k.trans top_b).symm soft
      subst same
      rw [known_n] at found_k
      cases found_k
      exact lent_n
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
      rcases fits.tagged_kind known_x found same.symm with soft_j | ⟨_, _, _, pinned⟩
      · have top_tag := fits.roots j root found live soft_j
        rw [← same, known_x] at top_tag
        have level := congrArg Tag.level (Option.some.inj top_tag)
        simp at level
      · have fixed := fits.pin_fixed pinned known_b part inside_x
        obtain ⟨ty, k, rk, known_y, _, _, found_k, _, _, lent_k, here_k, _⟩ :=
          fits.pin_tag pinned
        rw [known_x] at known_y
        cases known_y
        rcases loose_or with free | mine
        · rw [fixed] at free
          cases free
        · rw [mine k rk found_k (here_k.trans top_b.symm)] at lent_k
          cases lent_k
  have below : ∀ {j : Nat} {root : Root}, c.root j = some root → j ≠ c.next := by
    intro j root found same
    have low := fits.known_lt found
    omega
  have same_place : ∀ {j : Nat}, j ≠ c.next →
      (if j = c.next then x else place j) = place j := fun other => if_no other
  have old_root : ∀ {j : Nat} {now : Root},
      ((c.changed n keep spares sides).taken r n list s).root j = some now → j ≠ c.next →
      ∃ was, c.root j = some was ∧ now.alive = was.alive ∧ now.shape = was.shape ∧
        now.lent = was.lent ∧ now.frozen = was.frozen ∧ now.param = was.param ∧
        now.srcs = was.srcs ∧ (now.stale = false → was.stale = false ∧ n ∉ was.srcs) ∧
        ∀ e ∈ now.empty, j ≠ n ∧ e ∈ was.empty := by
    intro j now found other
    rcases taken_root found with ⟨here, _⟩ | ⟨_, was⟩
    · exact absurd here other
    · exact changed_root was
  have keep_root : ∀ {j : Nat} {was : Root}, c.root j = some was →
      ∃ now, ((c.changed n keep spares sides).taken r n list s).root j = some now ∧ now.alive = was.alive ∧
        now.shape = was.shape ∧ now.lent = was.lent ∧ now.frozen = was.frozen ∧
        now.param = was.param := by
    intro j was found
    obtain ⟨now, found_now, rest⟩ := changed_known (n := n) found
    refine ⟨now, ?_, rest⟩
    dsimp only [Check.taken]
    have same : (c.changed n keep spares sides).next = c.next := rfl
    rw [same, if_no (below found)]
    exact found_now
  have new_root : ((c.changed n keep spares sides).taken r n list s).root c.next =
      some { alive := true, shape := s, srcs := list.srcs
             stale := list.stale || list.srcs.contains n } := by
    dsimp only [Check.taken]
    have same : (c.changed n keep spares sides).next = c.next := rfl
    rw [same, if_yes rfl]
  have live_old : ∀ {j : Nat}, j ≠ c.next → ((c.changed n keep spares sides).taken r n list s).Live j →
      c.Live j := by
    intro j other ⟨now, found, live⟩
    obtain ⟨was, old, same_alive, _⟩ := old_root found other
    exact ⟨was, old, same_alive ▸ live⟩
  have live_new : ∀ {j : Nat}, c.Live j → ((c.changed n keep spares sides).taken r n list s).Live j := by
    intro j ⟨was, found, live⟩
    obtain ⟨now, found_now, same_alive, _⟩ := keep_root found
    exact ⟨now, found_now, same_alive.trans live⟩
  have kept : Kept frame guest m ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)) := by
    refine fits.kept (Nat.le_refl _) (fun z differ _ => absurd rfl differ) ?_ (fun _ _ => rfl)
      (fun j rj fj aj lent_j soft_j u y e above fixed z inside => by
        by_cases here : j = n
        · subst here
          rw [known_n] at fj
          cases fj
          exact fits.fixed_moved known_b (safe lent_j)
            (fun z e _ differ => by rw [cells_at, if_no differ]) known_n aj above fixed z inside
        · have apart : tb.top ≠ place j := by
            rw [top_b]
            exact fits.other known_n fj (fun same => here same.symm) soft
          exact fits.fixed_other known_b
            (fun z e _ differ => by rw [cells_at, if_no differ]) fj aj
            apart (fun frozen => by rw [soft_j] at frozen; cases frozen) above fixed z inside)
    intro z differ _
    have here : z = b := by
      apply Classical.byContradiction
      intro other
      apply differ
      funext j
      rw [cells_at, if_no (fun both => other both.1)]
    refine ⟨tb, n, list, here ▸ known_b, known_n, top_b.symm, soft, ?_⟩
    rcases loose_or with free | mine
    · exact Or.inr (Or.inl ⟨i, _, part, free⟩)
    · exact Or.inr (Or.inr (mine n list known_n top_b.symm))
  have inside_new : ∀ (tops : List Nat) (u : Shape) (y : Blk), (∀ t ∈ tops, t < c.next) →
      n ∉ tops → Inside place tag c m.cells tops u y →
      Inside (fun k => if k = c.next then x else place k)
        (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n keep spares sides).taken r n list s)
        ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells tops u y := by
    intro tops u y low apart inside living
    obtain ⟨t, among, within⟩ :=
      inside fun t among => live_old (Nat.ne_of_lt (low t among)) (living t among)
    obtain ⟨root_t, found_t, _⟩ := live_old (Nat.ne_of_lt (low t among)) (living t among)
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known_y, shape_y, top⟩ | ⟨view, found, frozen, under⟩
    · have out : ¬∃ t', Under m.cells s x t' y := by
        intro ⟨t', under⟩
        obtain ⟨tz, found, _, top_z, _⟩ := sub_tag under
        rw [known_y] at found
        cases found
        have same :=
          (fits.one n t list root_t known_n found_t (top.symm.trans top_z).symm soft).symm
        exact apart (same ▸ among)
      refine Or.inl ⟨tg, ?_, shape_y, ?_⟩
      · rw [takenTag_out out]
        exact known_y
      · try dsimp only
        rw [same_place (Nat.ne_of_lt (low t among))]
        exact top
    · obtain ⟨now, found_now, _, same_shape, _, same_frozen, _⟩ := keep_root found
      refine Or.inr ⟨now, found_now, same_frozen.trans frozen, ?_⟩
      try dsimp only
      rw [same_shape, same_place (Nat.ne_of_lt (low t among))]
      exact fits.under_kept kept found frozen under
  -- A block reached through fixed parts is not under the block that is taken.
  have firm_apart : ∀ {t : Nat} {root_t : Root} {u : Shape} {y : Blk},
      c.root t = some root_t → root_t.alive = true → root_t.frozen = false →
      tb.shape.fixed i = false → Firm m.cells root_t.shape (place t) u y →
      ¬∃ t', Under m.cells s x t' y := by
    intro t root_t u y found_t alive_t soft_t loose way
    by_cases same : t = n
    · subst same
      rw [known_n] at found_t
      cases found_t
      induction way with
      | self =>
        intro ⟨t', under⟩
        obtain ⟨tz, found, _, _, deeper, _⟩ := sub_tag under
        rw [fits.roots t list known_n alive_t soft] at found
        cases found
        exact Nat.not_succ_le_zero _ deeper
      | down above fixed own inside ih =>
        intro ⟨t', under⟩
        obtain ⟨tx', known_x', shape_x', _⟩ := fits.firm_tag known_n alive_t soft above
        cases under with
        | self =>
          have both := fits.sole _ _ tx' tb _ _ _ _ _ known_x' known_b (shape_x' ▸ own) part
            inside inside_x
          obtain ⟨at_b, at_i⟩ := both
          subst at_b
          subst at_i
          rw [known_b] at known_x'
          cases known_x'
          rw [shape_x', fixed] at loose
          cases loose
        | down above' own' inside' =>
          obtain ⟨tz, known_z, shape_z, _⟩ := sub_tag above'
          have both := fits.sole _ _ tx' tz _ _ _ _ _ known_x' known_z (shape_x' ▸ own)
            (shape_z ▸ own') inside inside'
          rw [both.1] at ih
          exact ih ⟨_, above'⟩
    · intro ⟨t', under⟩
      obtain ⟨ty, known_y, _, top_y⟩ := fits.firm_tag found_t alive_t soft_t way
      obtain ⟨tz, found, _, top_z, _⟩ := sub_tag under
      rw [known_y] at found
      cases found
      exact same (fits.one t n root_t list found_t known_n (top_y.symm.trans top_z) soft_t)
  -- A register that holds a look through fixed parts still points into its value.
  have firm_inside : ∀ {q : Nat} {tops : List Nat} {u : Shape} {y : Blk}, c.firm q = true →
      tb.shape.fixed i = false → (c.seen q = .item tops u ∨ c.seen q = .loose tops u) →
      m.reg q = .ptr y → (∀ t ∈ tops, t < c.next) →
      Inside (fun k => if k = c.next then x else place k)
        (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n keep spares sides).taken r n list s)
        ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells tops u y := by
    intro q tops u y firm loose seen value low living
    have living_c : ∀ t ∈ tops, c.Live t := fun t among =>
      live_old (Nat.ne_of_lt (low t among)) (living t among)
    obtain ⟨t, among, root_t, found_t, way⟩ := fits.firms q tops u y firm seen value living_c
    obtain ⟨root_t', found_t', alive_t⟩ := living_c t among
    rw [found_t] at found_t'
    cases found_t'
    refine ⟨t, among, ?_⟩
    by_cases soft_t : root_t.frozen = false
    · obtain ⟨ty, known_y, shape_y, top_y⟩ := fits.firm_tag found_t alive_t soft_t way
      refine Or.inl ⟨ty, ?_, shape_y, ?_⟩
      · rw [takenTag_out (firm_apart found_t alive_t soft_t loose way)]
        exact known_y
      · try dsimp only
        rw [same_place (Nat.ne_of_lt (low t among))]
        exact top_y
    · have frozen : root_t.frozen = true := by simpa using soft_t
      obtain ⟨now, found_now, _, same_shape, _, same_frozen, _⟩ := keep_root found_t
      refine Or.inr ⟨now, found_now, same_frozen.trans frozen, ?_⟩
      try dsimp only
      rw [same_shape, same_place (Nat.ne_of_lt (low t among))]
      exact fits.under_kept kept found_t frozen way.under
  -- A register that holds a look at a block of a shape that cannot be the block taken nor
  -- under it still points into its value.
  have apart_inside : ∀ {q : Nat} {tops : List Nat} {u : Shape} {y : Blk},
      c.apart s q = true → (c.seen q = .item tops u ∨ c.seen q = .loose tops u) →
      (∀ t ∈ tops, t < c.next) → Inside place tag c m.cells tops u y →
      Inside (fun k => if k = c.next then x else place k)
        (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n keep spares sides).taken r n list s)
        ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells tops u y := by
    intro q tops u y far seen low inside living
    have shallow : u ≠ s ∧ s.holds u = false := by
      unfold Check.apart at far
      rcases seen with item | loose
      · rw [item] at far
        simpa using far
      · rw [loose] at far
        simpa using far
    obtain ⟨t, among, within⟩ :=
      inside fun t among => live_old (Nat.ne_of_lt (low t among)) (living t among)
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known_y, shape_y, top⟩ | ⟨view, found, frozen, under⟩
    · have out : ¬∃ t', Under m.cells s x t' y := by
        intro ⟨t', under⟩
        obtain ⟨tz, found, shape_z, _⟩ := sub_tag under
        rw [known_y] at found
        cases found
        rcases under_holds under with ⟨same, _⟩ | deeper
        · exact shallow.1 (shape_y.symm.trans (shape_z.trans same))
        · rw [← shape_z, shape_y, shallow.2] at deeper
          cases deeper
      refine Or.inl ⟨tg, ?_, shape_y, ?_⟩
      · rw [takenTag_out out]
        exact known_y
      · try dsimp only
        rw [same_place (Nat.ne_of_lt (low t among))]
        exact top
    · obtain ⟨now, found_now, _, same_shape, _, same_frozen, _⟩ := keep_root found
      refine Or.inr ⟨now, found_now, same_frozen.trans frozen, ?_⟩
      try dsimp only
      rw [same_shape, same_place (Nat.ne_of_lt (low t among))]
      exact fits.under_kept kept found frozen under
  -- A register that holds a look at a block that is not under the block taken still points
  -- into its value.
  have out_inside : ∀ {tops : List Nat} {u : Shape} {y : Blk},
      (¬∃ t, Under m.cells s x t y) → (∀ t ∈ tops, t < c.next) →
      Inside place tag c m.cells tops u y →
      Inside (fun k => if k = c.next then x else place k)
        (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n keep spares sides).taken r n list s)
        ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells tops u y := by
    intro tops u y out low inside living
    obtain ⟨t, among, within⟩ :=
      inside fun t among => live_old (Nat.ne_of_lt (low t among)) (living t among)
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known_y, shape_y, top⟩ | ⟨view, found, frozen, under⟩
    · refine Or.inl ⟨tg, ?_, shape_y, ?_⟩
      · rw [takenTag_out out]
        exact known_y
      · try dsimp only
        rw [same_place (Nat.ne_of_lt (low t among))]
        exact top
    · obtain ⟨now, found_now, _, same_shape, _, same_frozen, _⟩ := keep_root found
      refine Or.inr ⟨now, found_now, same_frozen.trans frozen, ?_⟩
      try dsimp only
      rw [same_shape, same_place (Nat.ne_of_lt (low t among))]
      exact fits.under_kept kept found frozen under
  -- The way to a block that is not under the block taken stays.
  have out_cells : ∀ {t : Nat} {root_t : Root} {y : Blk}, c.root t = some root_t →
      root_t.alive = true → (¬∃ u, Under m.cells s x u y) →
      ∀ (u : Shape) (z : Blk) (j : Nat) (v : Shape) (w : Blk) (e : Shape),
        Under m.cells root_t.shape (place t) u z →
        u.part j = some (.own v) → w ∈ m.cells z j → Under m.cells v w e y →
        w ∈ ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells z j := by
    intro t root_t y found_t alive_t out u z j v w e above own inside under
    cases frozen : root_t.frozen with
    | true =>
      rw [fits.view_cells kept found_t frozen above]
      exact inside
    | false =>
      rw [cells_at]
      by_cases here : z = b ∧ j = i
      · rw [if_yes here]
        obtain ⟨tz, known_z, shape_z, _⟩ := fits.under_root found_t alive_t frozen above
        obtain ⟨at_b, at_i⟩ := here
        subst at_b
        subst at_i
        rw [known_b] at known_z
        cases known_z
        rw [shape_z, own] at part
        cases part
        refine erased.mpr ⟨inside, fun same => ?_⟩
        rw [same] at under
        exact out ⟨e, under⟩
      · rw [if_no here]
        exact inside
  have fits_after : Fits frame guest origin (fun k => if k = c.next then x else place k)
      (takenTag tag m.cells s x (tb.level + 1)) ((c.changed n keep spares sides).taken r n list s)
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
    case twin =>
      intro j j' ra rb found_a found_b soft_a soft_b same
      try dsimp only at same
      by_cases new_a : j = c.next
      · by_cases new_b : j' = c.next
        · rw [new_a, new_b]
        · obtain ⟨was, old, _⟩ := old_root found_b new_b
          rw [if_yes new_a, if_no new_b] at same
          exact absurd same (x_not_root old)
      · obtain ⟨was_a, old_a, _, _, _, frozen_a, _⟩ := old_root found_a new_a
        by_cases new_b : j' = c.next
        · rw [if_no new_a, if_yes new_b] at same
          exact absurd same.symm (x_not_root old_a)
        · obtain ⟨was_b, old_b, _, _, _, frozen_b, _⟩ := old_root found_b new_b
          rw [if_no new_a, if_no new_b] at same
          exact fits.twin j j' was_a was_b old_a old_b (frozen_a.symm.trans soft_a)
            (frozen_b.symm.trans soft_b) same
    case regs =>
      intro q
      by_cases here : q = r
      · have seen : ((c.changed n keep spares sides).taken r n list s).seen q = .root c.next := by
          dsimp only [Check.taken]
          rw [if_yes here]
          rfl
        have value : ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).reg q = .ptr x := by
          dsimp only [Machine.set, Machine.write]
          rw [if_yes here]
        rw [seen, value]
        exact ⟨Nat.lt_succ_self _, by simp⟩
      · have seen : ((c.changed n keep spares sides).taken r n list s).seen q = (c.changed n keep spares sides).seen q := by
          dsimp only [Check.taken]
          rw [if_no here]
        have value : ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).reg q = m.reg q := by
          dsimp only [Machine.set, Machine.write]
          rw [if_no here]
        rw [seen, value]
        exact (fits.regs q).changed (Nat.le_succ _)
          (fun j low => same_place (Nat.ne_of_lt low))
          fun tops u y low why inside =>
            why.elim (fun apart => inside_new tops u y low apart inside) fun kept =>
              (sure q kept.1).elim
                (fun both => both.2.elim
                  (fun firm => firm_inside firm both.1 kept.2.2 kept.2.1 low)
                  (fun far => apart_inside far kept.2.2 low inside))
                fun out => out_inside (out y kept.2.1) low inside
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
      intro j now found live soft_j
      try dsimp only
      rcases taken_root found with ⟨here, is⟩ | ⟨other, _⟩
      · rw [if_yes here, takenTag_in ⟨s, .self⟩ known_x, is]
        simp
      · obtain ⟨was, old, same_alive, same_shape, _, same_frozen, _⟩ := old_root found other
        have top_tag := fits.roots j was old (same_alive ▸ live)
          (same_frozen.symm.trans soft_j)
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
    case choice =>
      intro z t found
      have was_chosen : ∀ {t0 : Tag}, tag z = some t0 →
          t0.shape.Chosen (((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).cells z) := by
        intro t0 known_z choice
        obtain ⟨j, picked, full⟩ := fits.choice z t0 known_z choice
        refine ⟨j, picked, ?_⟩
        rw [cells_at]
        by_cases here : z = b ∧ j = i
        · exfalso
          rw [here.1, known_b] at known_z
          cases known_z
          rw [here.2, plain] at picked
          cases picked
        · rw [if_no here]
          exact full
      rcases takenTag_some found with ⟨_, was, known_z, is⟩ | ⟨_, known_z⟩
      · rw [is]
        exact was_chosen (t0 := was) known_z
      · exact was_chosen known_z
    case choices =>
      intro j now t y found frozen under
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at frozen
        cases frozen
      · obtain ⟨was, old, _, same_shape, _, same_frozen, _⟩ := old_root found other
        try dsimp only at under
        rw [same_shape, same_place other] at under
        exact fits.choices_kept kept old (same_frozen.symm.trans frozen) under
    case empties =>
      intro j now found live soft_j e among
      try dsimp only
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at among
        cases among
      · obtain ⟨was, old, same_alive, _, _, same_frozen, _, _, _, empty⟩ := old_root found other
        have was_empty := fits.empties j was old (same_alive ▸ live)
          (same_frozen.symm.trans soft_j) e (empty e among).2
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
      intro j now found lent soft_j
      try dsimp only
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at lent
        cases lent
      · obtain ⟨was, old, _, _, same_lent, same_frozen, _⟩ := old_root found other
        rw [if_no other]
        exact fits.lents j was old (same_lent ▸ lent) (same_frozen.symm.trans soft_j)
    case guests =>
      intro z shape lent
      obtain ⟨j, was, found, here, live, is_lent, same_shape, same_frozen⟩ :=
        fits.guests z shape lent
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
      · obtain ⟨was, old, _, same_shape, _, _, same_param, _⟩ := old_root found other
        rw [if_no other, same_shape]
        exact fits.named j was e old (same_param ▸ role)
    case views =>
      intro j now found frozen
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at frozen
        cases frozen
      · obtain ⟨was, old, _, same_shape, same_lent, same_frozen, _⟩ := old_root found other
        obtain ⟨lent, kinds⟩ := fits.view_kept kept old (same_frozen.symm.trans frozen)
        refine ⟨same_lent.trans lent, ?_⟩
        try dsimp only
        rw [same_shape, same_place other]
        exact kinds
    case gazes =>
      intro j now t y e u found frozen sound under look z among
      rcases taken_root found with ⟨_, is⟩ | ⟨other, _⟩
      · rw [is] at frozen
        cases frozen
      · obtain ⟨was, old, _, same_shape, _, same_frozen, _, same_srcs, calm, _⟩ :=
          old_root found other
        try dsimp only at under
        rw [same_shape, same_place other] at under
        rw [same_srcs]
        exact inside_new was.srcs u z (fits.srcs j was old) (calm sound).2
          (fits.gaze_kept kept old (same_frozen.symm.trans frozen) (calm sound).1 under look z
            among)
    case firms =>
      intro q tops u y firm seen value living
      have other : q ≠ r := by
        intro here
        simp [Check.taken, here] at firm
      have was_firm : c.firm q = true := by
        simpa [Check.taken, Check.changed, other] using firm
      have seen_c : ((c.changed n keep spares sides).taken r n list s).seen q = (c.changed n keep spares sides).seen q := by
        dsimp only [Check.taken]
        rw [if_no other]
      have value_c : m.reg q = .ptr y := by
        have same : ((m.write b i ((m.cells b i).erase x)).set r (.ptr x)).reg q = m.reg q := by
          dsimp only [Machine.set, Machine.write]
          rw [if_no other]
        rw [← same]
        exact value
      rw [seen_c] at seen
      have old : (c.seen q = .item tops u ∨ c.seen q = .loose tops u) ∧
          (n ∈ tops → keep q = true) := by
        dsimp only [Check.changed] at seen
        cases was : c.seen q with
        | null => simp [was] at seen
        | plain => simp [was] at seen
        | gone => simp [was] at seen
        | root j => simp [was] at seen
        | item names t =>
          simp only [was] at seen
          by_cases lost : n ∈ names ∧ keep q = false
          · simp only [if_yes lost] at seen
            rcases seen with wrong | wrong <;> cases wrong
          · simp only [if_no lost] at seen
            rcases seen with same | wrong
            · cases same
              refine ⟨Or.inl rfl, fun among => ?_⟩
              cases kept_q : keep q with
              | true => rfl
              | false => exact absurd ⟨among, kept_q⟩ lost
            · cases wrong
        | loose names t =>
          simp only [was] at seen
          by_cases lost : n ∈ names ∧ keep q = false
          · simp only [if_yes lost] at seen
            rcases seen with wrong | wrong <;> cases wrong
          · simp only [if_no lost] at seen
            rcases seen with wrong | same
            · cases wrong
            · cases same
              refine ⟨Or.inr rfl, fun among => ?_⟩
              cases kept_q : keep q with
              | true => rfl
              | false => exact absurd ⟨among, kept_q⟩ lost
      have low : ∀ t ∈ tops, t < c.next := by
        have agree := fits.regs q
        rcases old.1 with item | loose
        · rw [item] at agree
          exact agree.1
        · rw [loose] at agree
          exact agree.1
      have living_c : ∀ t ∈ tops, c.Live t := fun t among =>
        live_old (Nat.ne_of_lt (low t among)) (living t among)
      obtain ⟨t, among, root_t, found_t, way⟩ :=
        fits.firms q tops u y was_firm old.1 value_c living_c
      obtain ⟨root_t', found_t', alive_t⟩ := living_c t among
      rw [found_t] at found_t'
      cases found_t'
      obtain ⟨now, found_now, _, same_shape, _⟩ := keep_root found_t
      refine ⟨t, among, now, found_now, ?_⟩
      try dsimp only
      rw [same_shape, same_place (Nat.ne_of_lt (low t among))]
      by_cases here : t = n
      · subst here
        rcases sure q (old.2 among) with ⟨loose, _⟩ | out
        · exact fits.firm_moved known_b loose
            (fun z j _ differ => by rw [cells_at, if_no differ]) found_t alive_t way
        · exact way.along fun u z j v w above own inside under =>
            out_cells found_t alive_t (out y value_c) u z j v w _ above own inside under
      · have apart : tb.top ≠ place t := by
          rw [top_b]
          exact fits.other known_n found_t (fun same => here same.symm) soft
        exact fits.firm_other known_b
          (fun z j _ differ => by rw [cells_at, if_no differ]) found_t
          alive_t apart (fun _ => loose_or) way
    case notes =>
      have marks := marks_cleared (c := { c with
          note := ((c.changed n keep spares sides).note) }) (m := m)
        (c' := (c.changed n keep spares sides).taken r n list s)
        (m' := (m.write b i ((m.cells b i).erase x)).set r (.ptr x)) (r := r) (if_yes rfl)
        fun x other => ⟨if_no other, if_no other⟩
      -- What is noted of a way after the act was noted before it, and the block is not under
      -- the block taken, or the way is into another value.
      have way_was : ∀ {q j e : Nat},
          (((c.changed n keep spares sides).taken r n list s).note q).way = some (j, e) →
          (c.note q).way = some (j, e) ∧ (sides q = true ∨ j ≠ n) := by
        intro q j e found
        have was := (marks.1 q j e found).1
        dsimp only [Check.changed] at was
        by_cases side : sides q = true
        · rw [if_yes side] at was
          exact ⟨was, Or.inl side⟩
        · rw [if_no side] at was
          have both := Note.way_left was
          exact ⟨both.1, Or.inr (by simpa using both.2)⟩
      have came_was : ∀ {q j e : Nat},
          (((c.changed n keep spares sides).taken r n list s).note q).came = some (j, e) →
          (c.note q).came = some (j, e) ∧ (j = n → spares e = true) := by
        intro q j e found
        have was := (marks.2 q j e found).1
        have both := Note.came_left was
        refine ⟨both.1, fun same => ?_⟩
        have free := both.2
        simpa [same] using free
      refine fits.notes.after (Nat.le_succ _) (fun q j e found => ⟨(way_was found).1,
        (marks.1 q j e found).2⟩) (fun q j e found => ⟨(came_was found).1,
        (marks.2 q j e found).2⟩) ?_ ?_ ?_ ?_
      · intro j now low_j found live
        have other := Nat.ne_of_lt low_j
        obtain ⟨was, old, same_alive, same_shape, _⟩ := old_root found other
        rcases taken_root found with ⟨here, _⟩ | ⟨_, found_c⟩
        · exact absurd here other
        · exact ⟨was, old, same_alive ▸ live, same_shape.symm, same_place other,
            fun e inside => (changed_full found_c old e inside).1⟩
      · intro j now far_j found
        rcases taken_root found with ⟨_, is⟩ | ⟨_, found_c⟩
        · rw [is]
        · obtain ⟨was, old, _⟩ := changed_root found_c
          exact (fits.no_far old far_j).elim
      · intro q j e y root found value known_j live _ way
        rcases (way_was found).2 with side | other
        · exact way.along (out_cells known_j live (aside q side y value))
        · cases frozen : root.frozen with
          | true => exact fits.below_kept kept known_j frozen way
          | false =>
            refine way.along (out_cells known_j live fun ⟨u, under⟩ => ?_)
            obtain ⟨ty, known_y, _, top_y, _⟩ := sub_tag under
            obtain ⟨u', under'⟩ := way.under
            obtain ⟨ty', known_y', _, top_y'⟩ := fits.under_root known_j live frozen under'
            rw [known_y] at known_y'
            cases known_y'
            exact other (fits.one n j list root known_n known_j (top_y.symm.trans top_y')
              soft).symm
      · intro j root e known_j live still some_cell
        cases frozen : root.frozen with
        | true =>
          rw [fits.view_cells kept known_j frozen .self]
          exact some_cell
        | false =>
          have other : ¬(place j = b ∧ e = i) := by
            intro both
            have tagged := fits.roots j root known_j live frozen
            rw [both.1, known_b] at tagged
            cases tagged
            have is_n : n = j :=
              fits.one n j list root known_n known_j (top_b.symm.trans both.1.symm) soft
            subst is_n
            obtain ⟨root', found', either⟩ := still
            rcases either with inside | ⟨q, came⟩
            · rcases taken_root found' with ⟨here, _⟩ | ⟨_, found_c⟩
              · exact below known_j here
              · exact spare e ((changed_full found_c known_j e inside).2 rfl) both
            · exact spare e ((came_was came).2 rfl) both
          rw [cells_at, if_no other]
          exact some_cell
  exact ⟨fits_after, kept⟩

end Tz.Ledger
