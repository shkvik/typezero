import Tz.Ledger.Fits

/-!
What follows at once from the facts between the check and the machine: what a register the
check lets be used points at, and where a part of a value is.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

theorem Shape.nth_has : ∀ {defs : Shape} {k : Nat}, (defs.nth k).hasLooks = true →
    defs.hasLooks = true
  | .own item rest, 0, has => by
    have here : item.hasLooks = true := by simpa [Shape.nth] using has
    simp [Shape.hasLooks, here]
  | .own item rest, k + 1, has => by
    have deeper : (rest.nth k).hasLooks = true := by simpa [Shape.nth] using has
    simp [Shape.hasLooks, Shape.nth_has deeper]
  | .leaf, _, has => by simp [Shape.nth, Shape.hasLooks] at has
  | .look _ _, _, _ => rfl
  | .fix _ _, _, has => by simp [Shape.nth, Shape.hasLooks] at has
  | .pick _ _, _, has => by simp [Shape.nth, Shape.hasLooks] at has
  | .knot _ _, _, has => by simp [Shape.nth, Shape.hasLooks] at has
  | .var _, _, has => by simp [Shape.nth, Shape.hasLooks] at has

theorem Shape.tied_has (defs : Shape) : ∀ {x : Shape}, (Shape.tied defs x).hasLooks = true →
    x.hasLooks = true ∨ defs.hasLooks = true
  | .leaf, has => by simp [Shape.tied, Shape.hasLooks] at has
  | .own item rest, has => by
    simp only [Shape.tied, Shape.hasLooks, Bool.or_eq_true] at has
    rcases has with first | second
    · rcases Shape.tied_has defs first with here | there
      · exact Or.inl (by simp [Shape.hasLooks, here])
      · exact Or.inr there
    · rcases Shape.tied_has defs second with here | there
      · exact Or.inl (by simp [Shape.hasLooks, here])
      · exact Or.inr there
  | .look _ _, _ => Or.inl rfl
  | .fix item rest, has => by
    simp only [Shape.tied, Shape.hasLooks, Bool.or_eq_true] at has
    rcases has with first | second
    · rcases Shape.tied_has defs first with here | there
      · exact Or.inl (by simp [Shape.hasLooks, here])
      · exact Or.inr there
    · rcases Shape.tied_has defs second with here | there
      · exact Or.inl (by simp [Shape.hasLooks, here])
      · exact Or.inr there
  | .pick item rest, has => by
    simp only [Shape.tied, Shape.hasLooks, Bool.or_eq_true] at has
    rcases has with first | second
    · rcases Shape.tied_has defs first with here | there
      · exact Or.inl (by simp [Shape.hasLooks, here])
      · exact Or.inr there
    · rcases Shape.tied_has defs second with here | there
      · exact Or.inl (by simp [Shape.hasLooks, here])
      · exact Or.inr there
  | .knot _ _, has => Or.inl has
  | .var _, has => Or.inr has

/-- A look in the parts of a block, written out, is a look held in a value of the shape. -/
theorem Shape.flat_has : ∀ {s : Shape}, s.flat.hasLooks = true → s.hasLooks = true
  | .knot defs k, has => by
    rcases Shape.tied_has defs (x := defs.nth k) has with here | there
    · exact Shape.nth_has (defs := defs) here
    · exact there
  | .leaf, has => has
  | .own _ _, has => has
  | .look _ _, has => has
  | .fix _ _, has => has
  | .pick _ _, has => has
  | .var _, has => has

theorem Shape.partIn_look_has : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.partIn i = some (.look u) → s.hasLooks = true
  | .leaf, _, _, part => by simp [Shape.partIn] at part
  | .knot _ _, _, _, part => by simp [Shape.partIn] at part
  | .var _, _, _, part => by simp [Shape.partIn] at part
  | .look _ _, _, _, _ => rfl
  | .own item rest, 0, _, part => by simp [Shape.partIn] at part
  | .own item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.look u) := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, Shape.partIn_look_has deeper]
  | .fix item rest, 0, _, part => by simp [Shape.partIn] at part
  | .pick item rest, 0, _, part => by simp [Shape.partIn] at part
  | .fix item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.look u) := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, Shape.partIn_look_has deeper]
  | .pick item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.look u) := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, Shape.partIn_look_has deeper]

theorem Shape.part_look_has {s : Shape} {i : Nat} {u : Shape}
    (part : s.part i = some (.look u)) : s.hasLooks = true :=
  Shape.flat_has (Shape.partIn_look_has part)

theorem Shape.partIn_own_has : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.partIn i = some (.own u) → u.hasLooks = true → s.hasLooks = true
  | .leaf, _, _, part, _ => by simp [Shape.partIn] at part
  | .knot _ _, _, _, part, _ => by simp [Shape.partIn] at part
  | .var _, _, _, part, _ => by simp [Shape.partIn] at part
  | .look _ _, _, _, _, _ => rfl
  | .own item rest, 0, u, part, has => by
    have same : item = u := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, same, has]
  | .own item rest, i + 1, u, part, has => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, Shape.partIn_own_has deeper has]
  | .fix item rest, 0, u, part, has => by
    have same : item = u := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, same, has]
  | .pick item rest, 0, u, part, has => by
    have same : item = u := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, same, has]
  | .fix item rest, i + 1, u, part, has => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, Shape.partIn_own_has deeper has]
  | .pick item rest, i + 1, u, part, has => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.hasLooks, Shape.partIn_own_has deeper has]

theorem Shape.part_own_has {s : Shape} {i : Nat} {u : Shape}
    (part : s.part i = some (.own u)) (has : u.hasLooks = true) : s.hasLooks = true :=
  Shape.flat_has (Shape.partIn_own_has part has)

theorem Shape.fixedIn_own : ∀ {s : Shape} {i : Nat}, s.fixedIn i = true →
    ∃ u, s.partIn i = some (.own u)
  | .leaf, _, fixed => by simp [Shape.fixedIn] at fixed
  | .knot _ _, _, fixed => by simp [Shape.fixedIn] at fixed
  | .var _, _, fixed => by simp [Shape.fixedIn] at fixed
  | .fix item _, 0, _ => ⟨item, rfl⟩
  | .pick item _, 0, _ => ⟨item, rfl⟩
  | .own _ _, 0, fixed => by simp [Shape.fixedIn] at fixed
  | .look _ _, 0, fixed => by simp [Shape.fixedIn] at fixed
  | .own _ rest, i + 1, fixed => by
    obtain ⟨u, part⟩ :=
      Shape.fixedIn_own (s := rest) (i := i) (by simpa [Shape.fixedIn] using fixed)
    exact ⟨u, by simpa [Shape.partIn] using part⟩
  | .look _ rest, i + 1, fixed => by
    obtain ⟨u, part⟩ :=
      Shape.fixedIn_own (s := rest) (i := i) (by simpa [Shape.fixedIn] using fixed)
    exact ⟨u, by simpa [Shape.partIn] using part⟩
  | .fix _ rest, i + 1, fixed => by
    obtain ⟨u, part⟩ :=
      Shape.fixedIn_own (s := rest) (i := i) (by simpa [Shape.fixedIn] using fixed)
    exact ⟨u, by simpa [Shape.partIn] using part⟩
  | .pick _ rest, i + 1, fixed => by
    obtain ⟨u, part⟩ :=
      Shape.fixedIn_own (s := rest) (i := i) (by simpa [Shape.fixedIn] using fixed)
    exact ⟨u, by simpa [Shape.partIn] using part⟩

theorem Shape.pickedIn_fixedIn : ∀ {s : Shape} {i : Nat}, s.pickedIn i = true →
    s.fixedIn i = true
  | .leaf, _, picked => by simp [Shape.pickedIn] at picked
  | .knot _ _, _, picked => by simp [Shape.pickedIn] at picked
  | .var _, _, picked => by simp [Shape.pickedIn] at picked
  | .pick _ _, 0, _ => rfl
  | .fix _ _, 0, picked => by simp [Shape.pickedIn] at picked
  | .own _ _, 0, picked => by simp [Shape.pickedIn] at picked
  | .look _ _, 0, picked => by simp [Shape.pickedIn] at picked
  | .own _ rest, i + 1, picked =>
    Shape.pickedIn_fixedIn (s := rest) (i := i) (by simpa [Shape.pickedIn] using picked)
  | .look _ rest, i + 1, picked =>
    Shape.pickedIn_fixedIn (s := rest) (i := i) (by simpa [Shape.pickedIn] using picked)
  | .fix _ rest, i + 1, picked =>
    Shape.pickedIn_fixedIn (s := rest) (i := i) (by simpa [Shape.pickedIn] using picked)
  | .pick _ rest, i + 1, picked =>
    Shape.pickedIn_fixedIn (s := rest) (i := i) (by simpa [Shape.pickedIn] using picked)

/-- A part that stands for a class is fixed. -/
theorem Shape.picked_fixed {s : Shape} {i : Nat} (picked : s.picked i = true) :
    s.fixed i = true :=
  Shape.pickedIn_fixedIn picked

/-- A fixed part owns. -/
theorem Shape.fixed_own {s : Shape} {i : Nat} (fixed : s.fixed i = true) :
    ∃ u, s.part i = some (.own u) :=
  Shape.fixedIn_own fixed

theorem Shape.look_loose {s : Shape} {i : Nat} {u : Shape} (part : s.part i = some (.look u)) :
    s.fixed i = false := by
  cases fixed : s.fixed i with
  | false => rfl
  | true =>
    obtain ⟨own, is_own⟩ := Shape.fixed_own fixed
    rw [part] at is_own
    cases is_own

theorem Shape.partIn_own_owns : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.partIn i = some (.own u) → s.ownsIn = true
  | .leaf, _, _, part => by simp [Shape.partIn] at part
  | .knot _ _, _, _, part => by simp [Shape.partIn] at part
  | .var _, _, _, part => by simp [Shape.partIn] at part
  | .own _ _, _, _, _ => rfl
  | .fix _ _, _, _, _ => rfl
  | .pick _ _, _, _, _ => rfl
  | .look item rest, 0, _, part => by simp [Shape.partIn] at part
  | .look item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.ownsIn, Shape.partIn_own_owns deeper]

theorem Shape.part_own_owns {s : Shape} {i : Nat} {u : Shape}
    (part : s.part i = some (.own u)) : s.owns = true :=
  Shape.partIn_own_owns part

/-- A value with a look held somewhere under it is of a shape that holds looks. -/
theorem Under.has_looks {cells : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (under : Under cells s b t y) (has : t.hasLooks = true) : s.hasLooks = true := by
  induction under with
  | self => exact has
  | down above part inside ih => exact ih (Shape.part_own_has part has)

/-- Where the cells of the parts of a value were the same before, the parts were the
same. -/
theorem Under.back {cells other : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (under : Under other s b t y)
    (same : ∀ u x, Under cells s b u x → other x = cells x) : Under cells s b t y := by
  induction under with
  | self => exact .self
  | down above part inside ih =>
    refine .down ih part ?_
    rw [← same _ _ ih]
    exact inside

theorem fits_initial (place : Nat → Blk) :
    Fits (fun _ => False) (fun _ => none) (fun _ => none) place (fun _ => none) .initial
      .initial where
  unseen := fun _ _ => rfl
  fresh := fun _ _ => rfl
  far := fun _ _ _ inside => by simp [Machine.initial] at inside
  low := fun _ _ known => by simp [Check.initial] at known
  twin := fun _ _ _ _ known => by simp [Check.initial] at known
  regs := fun _ => rfl
  alive := fun _ _ known => by simp [Check.initial] at known
  roots := fun _ _ known => by simp [Check.initial] at known
  tops := fun _ _ known => by simp at known
  down := fun _ _ _ _ known => by simp at known
  sole := fun _ _ _ _ _ _ _ _ _ known => by simp at known
  up := fun _ _ known => by simp at known
  owned := fun _ alive => by simp [Machine.initial] at alive
  srcs := fun _ _ known => by simp [Check.initial] at known
  looks := fun _ _ _ _ _ _ known => by simp at known
  sized := fun _ _ known => by simp at known
  choice := fun _ _ known => by simp at known
  choices := fun _ _ _ _ known => by simp [Check.initial] at known
  empties := fun _ _ known => by simp [Check.initial] at known
  outside := fun _ framed => framed.elim
  lents := fun _ _ known => by simp [Check.initial] at known
  guests := fun _ _ lent => by simp at lent
  named := fun _ _ _ known => by simp [Check.initial] at known
  views := fun _ _ known => by simp [Check.initial] at known
  gazes := fun _ _ _ _ _ _ known => by simp [Check.initial] at known
  firms := fun _ _ _ _ firm => by simp [Check.initial] at firm
  notes :=
    ⟨fun _ _ _ way => (by cases way), fun _ _ _ came => (by cases came),
      fun _ _ _ _ _ way => (by cases way), fun _ _ _ _ came => (by cases came),
      fun _ _ _ known => (by simp [Check.initial] at known)⟩

theorem live_iff {c : Check} {n : Nat} : c.live n = true ↔ c.Live n := by
  unfold Check.live Check.Live
  cases known : c.root n with
  | none => simp
  | some root => simp

theorem Fits.known_lt (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) : n < c.next := by
  apply Nat.lt_of_not_le
  intro far
  rw [fits.unseen n far] at known
  cases known

/-- What is under an alive root the function may change is a part of its value. -/
theorem Fits.under_root (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) (soft : root.frozen = false)
    {t : Shape} {y : Blk} (under : Under m.cells root.shape (place n) t y) :
    ∃ ty, tag y = some ty ∧ ty.shape = t ∧ ty.top = place n := by
  obtain ⟨ty, known_y, shape, top, _⟩ :=
    fits.forest.under (fits.roots n root known alive soft) under
  exact ⟨ty, known_y, shape, top⟩

/-- A block that sits in a fixed part inside a value the function was lent, told by the root
of that value. -/
theorem Fits.pin_root (fits : Fits frame guest origin place tag c m) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) :
    ∃ n root t x i, c.root n = some root ∧ root.alive = true ∧ root.frozen = false ∧
      root.lent = true ∧ guest (place n) = some root.shape ∧
      Firm m.cells root.shape (place n) t x ∧ t.fixed i = true ∧ t.part i = some (.own s) ∧
      y ∈ m.cells x i := by
  obtain ⟨_, g, form, t, x, i, lent, way, fixed, part, inside⟩ := pinned
  obtain ⟨n, root, found, here, alive, is_lent, shape, soft⟩ := fits.guests g form lent
  rw [← here, ← shape] at way lent
  exact ⟨n, root, t, x, i, found, alive, soft, is_lent, lent, way, fixed, part, inside⟩

/-- A block that sits in a fixed part inside a value the function was lent is a part of that
value, deeper than its top, and the value has an alive root that is lent for a change. -/
theorem Fits.pin_tag (fits : Fits frame guest origin place tag c m) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) :
    ∃ ty n root, tag y = some ty ∧ ty.shape = s ∧ ty.level ≠ 0 ∧ c.root n = some root ∧
      root.alive = true ∧ root.frozen = false ∧ root.lent = true ∧ place n = ty.top ∧
      Firm m.cells root.shape (place n) s y := by
  obtain ⟨_, g, form, t, x, i, lent, way, fixed, part, inside⟩ := pinned
  obtain ⟨n, root, found, here, alive, is_lent, shape, soft⟩ := fits.guests g form lent
  rw [← here, ← shape] at way
  obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.under_root found alive soft way.under
  have kid := (fits.down x tx i s known_x (shape_x ▸ part)).2 y inside
  exact ⟨_, n, root, kid, rfl, Nat.succ_ne_zero _, found, alive, soft, is_lent, top_x.symm,
    .down way fixed part inside⟩

/-- What is under such a block is a part of the same value, deeper than its top, and every
part of it is fixed all the way down. -/
theorem Fits.pin_part (fits : Fits frame guest origin place tag c m) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) {t : Shape} {z : Blk}
    (under : Under m.cells s y t z) :
    ∃ tz k rk, tag z = some tz ∧ tz.shape = t ∧ tz.level ≠ 0 ∧ t.still = true ∧
      c.root k = some rk ∧ rk.alive = true ∧ rk.frozen = false ∧ rk.lent = true ∧
      place k = tz.top := by
  obtain ⟨ty, k, rk, known_y, shape_y, deep, found, alive, soft, lent, here, _⟩ :=
    fits.pin_tag pinned
  subst shape_y
  obtain ⟨tz, known_z, shape_z, top_z, deeper, _⟩ := fits.forest.under known_y under
  refine ⟨tz, k, rk, known_z, shape_z, ?_, (under.firm_of_still pinned.1).2, found, alive, soft,
    lent, here.trans top_z.symm⟩
  intro flat
  exact deep (Nat.le_antisymm (flat ▸ deeper) (Nat.zero_le _))

/-- A block that sits in a fixed part inside a value the function was lent is pointed at by
no cell of an owning part that is not fixed. -/
theorem Fits.pin_fixed (fits : Fits frame guest origin place tag c m) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) {x : Blk} {tx : Tag} {i : Nat} {u : Shape}
    (known : tag x = some tx) (part : tx.shape.part i = some (.own u))
    (inside : y ∈ m.cells x i) : tx.shape.fixed i = true := by
  obtain ⟨_, g, form, t, x0, i0, lent, way, fixed, part0, inside0⟩ := pinned
  obtain ⟨n, root, found, here, alive, _, shape, soft⟩ := fits.guests g form lent
  rw [← here, ← shape] at way
  obtain ⟨tx0, known0, shape0, _⟩ := fits.under_root found alive soft way.under
  obtain ⟨same_x, same_i⟩ :=
    fits.sole _ _ tx0 tx _ _ _ _ _ known0 known (shape0 ▸ part0) part inside0 inside
  subst same_x
  subst same_i
  rw [known0] at known
  cases known
  rw [shape0]
  exact fixed

/-- What is under such a block is such a block, or the block itself. -/
theorem Pinned.under {cells : Blk → Nat → List Blk} {s : Shape} {y : Blk}
    (pinned : Pinned guest cells s y) {t : Shape} {z : Blk} (under : Under cells s y t z) :
    Pinned guest cells t z := by
  obtain ⟨still, g, form, t0, x, i, lent, way, fixed, part, inside⟩ := pinned
  have top : Firm cells form g s y := .down way fixed part inside
  induction under with
  | self => exact ⟨still, g, form, t0, x, i, lent, way, fixed, part, inside⟩
  | @down t1 u1 x1 y1 i1 above part1 inside1 ih =>
    obtain ⟨still1, _⟩ := ih
    obtain ⟨way1, _⟩ := above.firm_of_still still
    obtain ⟨fixed1, u, same, deeper⟩ := Shape.still_part still1 part1
    cases same
    exact ⟨deeper, g, form, t1, x1, i1, lent, top.trans way1, fixed1, part1, inside1⟩

/-- What is under a root that may only be read is alive and has room for its parts. -/
theorem Fits.view_all (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (frozen : root.frozen = true) {t : Shape} {y : Blk}
    (under : Under m.cells root.shape (place n) t y) :
    m.alive y = true ∧ t.width ≤ m.size y := by
  rcases (fits.views n root known frozen).2 with framed | pinned
  · exact (framed t y under).2
  · obtain ⟨ty, _, _, known_y, shape_y, _⟩ := fits.pin_part pinned under
    exact ⟨(fits.tops y ty known_y).1, shape_y ▸ fits.sized y ty known_y⟩

/-- A root that may only be read is an alive block. -/
theorem Fits.view_top (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (frozen : root.frozen = true) :
    m.alive (place n) = true :=
  (fits.view_all known frozen .self).1

/-- The block of a root that may only be read is of the frame, or it is a part of a value
the function was lent, deeper than the top of that value. -/
theorem Fits.view_kind (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (frozen : root.frozen = true) :
    frame (place n) ∨
      (Pinned guest m.cells root.shape (place n) ∧
        ∃ ty, tag (place n) = some ty ∧ ty.shape = root.shape ∧ ty.level ≠ 0) := by
  rcases (fits.views n root known frozen).2 with framed | pinned
  · exact Or.inl (framed _ _ .self).1
  · obtain ⟨ty, _, _, known_y, shape_y, deep, _⟩ := fits.pin_tag pinned
    exact Or.inr ⟨pinned, ty, known_y, shape_y, deep⟩

/-- A root of the function's own is no root that may only be read. -/
theorem Fits.soft_of_own (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (own : root.lent = false) : root.frozen = false := by
  cases frozen : root.frozen with
  | false => rfl
  | true =>
    rw [(fits.views n root known frozen).1] at own
    cases own

/-- Two roots are two blocks, when one of them may be changed. -/
theorem Fits.one (fits : Fits frame guest origin place tag c m) (n k : Nat) (rn rk : Root)
    (known_n : c.root n = some rn) (known_k : c.root k = some rk) (same : place n = place k)
    (soft : rn.frozen = false) : n = k := by
  cases frozen : rk.frozen with
  | false => exact fits.twin n k rn rk known_n known_k soft frozen same
  | true =>
    have alive := fits.view_top known_k frozen
    have live : rn.alive = true := by
      rw [← fits.alive n rn known_n, same]
      exact alive
    have tagged := fits.roots n rn known_n live soft
    rw [same] at tagged
    rcases fits.view_kind known_k frozen with framed | ⟨_, ty, known_y, _, deep⟩
    · exact absurd framed (fits.tops _ _ tagged).2.1
    · rw [tagged] at known_y
      cases known_y
      exact absurd rfl deep

/-- Two known roots with two numbers are two blocks, when one of them may be changed. -/
theorem Fits.other (fits : Fits frame guest origin place tag c m) {j n : Nat} {rj rn : Root}
    (known_j : c.root j = some rj) (known_n : c.root n = some rn) (differ : j ≠ n)
    (soft : rj.frozen = false) : place j ≠ place n :=
  fun same => differ (fits.one j n rj rn known_j known_n same soft)

theorem Fits.apart (fits : Fits frame guest origin place tag c m) {j n : Nat} {rj rn : Root}
    (known_j : c.root j = some rj) (known_n : c.root n = some rn) (differ : j ≠ n)
    (soft : rn.frozen = false) : place j ≠ place n :=
  fun same => differ (fits.one n j rn rj known_n known_j same.symm soft).symm

/-- A root the check has no number for is not known. -/
theorem Fits.no_far (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (far : c.next ≤ n) : False := by
  rw [fits.unseen n far] at known
  cases known

/-- A root whose block is the top of a value may be changed: what may only be read is of
the frame, or is deeper than the top of a value. -/
theorem Fits.tagged_soft (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) (flat : t.level = 0) {n : Nat} {root : Root}
    (found : c.root n = some root) (here : place n = x) : root.frozen = false := by
  cases frozen : root.frozen with
  | false => rfl
  | true =>
    rcases fits.view_kind found frozen with framed | ⟨_, ty, known_y, _, deep⟩
    · rw [here] at framed
      exact absurd framed (fits.tops x t known).2.1
    · rw [here, known] at known_y
      cases known_y
      exact absurd flat deep

/-- A root whose block is a part of a value may be changed, or the block is deeper than the
top of a value the function was lent, and every part of it is fixed all the way down. -/
theorem Fits.tagged_kind (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) {n : Nat} {root : Root} (found : c.root n = some root)
    (here : place n = x) :
    root.frozen = false ∨
      (root.frozen = true ∧ t.level ≠ 0 ∧ t.shape = root.shape ∧
        Pinned guest m.cells root.shape x) := by
  cases frozen : root.frozen with
  | false => exact Or.inl rfl
  | true =>
    rcases fits.view_kind found frozen with framed | ⟨pinned, ty, known_y, shape_y, deep⟩
    · rw [here] at framed
      exact absurd framed (fits.tops x t known).2.1
    · rw [here, known] at known_y
      cases known_y
      exact Or.inr ⟨rfl, deep, shape_y, here ▸ pinned⟩

/-- The root of the value a block is a part of. -/
theorem Fits.top (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) :
    ∃ n root, c.root n = some root ∧ root.alive = true ∧ place n = t.top := by
  obtain ⟨_, _, _, n, ⟨root, found, alive⟩, here⟩ := fits.tops x t known
  exact ⟨n, root, found, alive, here⟩

/-- The top of the value a block is a part of is a part of that value. -/
theorem Fits.top_tagged (fits : Fits frame guest origin place tag c m) :
    ∀ (level : Nat) {y : Blk} {t : Tag}, tag y = some t → t.level = level →
      ∃ tt, tag t.top = some tt ∧ tt.level = 0
  | 0, y, t, known, level => by
    obtain ⟨_, _, at_top, _⟩ := fits.tops y t known
    rw [← at_top level]
    exact ⟨t, known, level⟩
  | level + 1, y, t, known, deep => by
    obtain ⟨x, tx, i, known_x, same_top, above, _, _⟩ := fits.up y t known (by omega)
    obtain ⟨tt, found, flat⟩ := fits.top_tagged level known_x (by omega)
    rw [← same_top]
    exact ⟨tt, found, flat⟩

/-- A root whose block is the top of a value may be changed: what may only be read has no
tags. -/
theorem Fits.top_soft (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) {n : Nat} {root : Root} (found : c.root n = some root)
    (here : place n = t.top) : root.frozen = false := by
  obtain ⟨tt, tagged, flat⟩ := fits.top_tagged t.level known rfl
  exact fits.tagged_soft tagged flat found here

/-- A root whose block is the top of a value is alive and is the root of that value. -/
theorem Fits.top_is (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) {n : Nat} {root : Root} (found : c.root n = some root)
    (here : place n = t.top) : root.alive = true := by
  obtain ⟨k, other, found_k, alive, there⟩ := fits.top known
  have same := fits.one n k root other found found_k (here.trans there.symm)
    (fits.top_soft known found here)
  subst same
  rw [found] at found_k
  cases found_k
  exact alive

/-- A part of a value is under the root of the value. -/
theorem Fits.tag_under (fits : Fits frame guest origin place tag c m) :
    ∀ (level : Nat) {y : Blk} {t : Tag}, tag y = some t → t.level = level →
      ∃ n root, c.root n = some root ∧ root.alive = true ∧ place n = t.top ∧
        Under m.cells root.shape (place n) t.shape y
  | 0, y, t, known, level => by
    obtain ⟨_, _, at_top, _⟩ := fits.tops y t known
    obtain ⟨n, root, found, alive, here⟩ := fits.top known
    refine ⟨n, root, found, alive, here, ?_⟩
    have is_top : y = place n := (at_top level).trans here.symm
    have first := fits.roots n root found alive (fits.top_soft known found here)
    rw [← is_top, known] at first
    cases first
    rw [is_top]
    exact .self
  | level + 1, y, t, known, deep => by
    obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ :=
      fits.up y t known (by omega)
    obtain ⟨n, root, found, alive, here, under⟩ :=
      fits.tag_under level known_x (by omega)
    exact ⟨n, root, found, alive, here.trans same_top, .down under part inside⟩

/-- A part of a value is alive and has room for the parts its shape names. -/
theorem Fits.within_alive (fits : Fits frame guest origin place tag c m) {t : Nat} {s : Shape}
    {x : Blk} (within : Within place tag c m.cells t s x) :
    m.alive x = true ∧ s.width ≤ m.size x := by
  rcases within with ⟨tg, known, shape, _⟩ | ⟨root, found, frozen, under⟩
  · refine ⟨(fits.tops x tg known).1, ?_⟩
    rw [← shape]
    exact fits.sized x tg known
  · exact fits.view_all found frozen under

/-- What a cell of an owning part of a part of a value points at is a part of the value. -/
theorem Fits.within_down (fits : Fits frame guest origin place tag c m) {t : Nat} {s : Shape}
    {x : Blk} (within : Within place tag c m.cells t s x) {i : Nat} {u : Shape}
    (part : s.part i = some (.own u)) {y : Blk} (inside : y ∈ m.cells x i) :
    Within place tag c m.cells t u y := by
  rcases within with ⟨tg, known, shape, top⟩ | ⟨root, found, frozen, under⟩
  · have own : tg.shape.part i = some (.own u) := by
      rw [shape]
      exact part
    exact Or.inl ⟨_, (fits.down x tg i u known own).2 y inside, rfl, top⟩
  · exact Or.inr ⟨root, found, frozen, .down under part inside⟩

/-- What a cell of a looking part of a part of a value points at is a part of a value the
root looks into, while the looks of the root can be read. -/
theorem Fits.within_look (fits : Fits frame guest origin place tag c m) {t : Nat} {s : Shape}
    {x : Blk} (within : Within place tag c m.cells t s x) {root : Root}
    (found : c.root t = some root) (sound : root.stale = false) {i : Nat} {u : Shape}
    (part : s.part i = some (.look u)) :
    ∀ z ∈ m.cells x i, Inside place tag c m.cells root.srcs u z := by
  rcases within with ⟨tg, known, shape, top⟩ | ⟨other, found', frozen, under⟩
  · have look : tg.shape.part i = some (.look u) := by
      rw [shape]
      exact part
    exact fits.looks x tg i u t root known look found top.symm sound
  · rw [found] at found'
    cases found'
    exact fits.gazes t root s x i u found frozen sound under part

/-- A part of the value of a root the function may change has a tag. -/
theorem Within.soft {cells : Blk → Nat → List Blk} {t : Nat} {s : Shape} {x : Blk}
    (within : Within place tag c cells t s x) {root : Root} (found : c.root t = some root)
    (soft : root.frozen = false) : ∃ tg, tag x = some tg ∧ tg.shape = s ∧ tg.top = place t := by
  rcases within with tagged | ⟨other, found', frozen, _⟩
  · exact tagged
  · rw [found] at found'
    cases found'
    rw [soft] at frozen
    cases frozen

/-- The value of a root that may only be read and is of the frame is reached the same way
through cells that are the same in the frame. -/
theorem Fits.view_same (_ : Fits frame guest origin place tag c m)
    {cells : Blk → Nat → List Blk} (same : ∀ x, frame x → cells x = m.cells x) {n : Nat}
    {root : Root}
    (framed : ∀ t y, Under m.cells root.shape (place n) t y → frame y) {t : Shape}
    {y : Blk} : Under cells root.shape (place n) t y ↔ Under m.cells root.shape (place n) t y := by
  have inner : ∀ u x, Under m.cells root.shape (place n) u x → cells x = m.cells x :=
    fun u x above => same x (framed u x above)
  exact ⟨fun under => under.back inner, fun under => under.same inner⟩

theorem mine_some {c : Check} {r n : Nat} {root : Root} (found : c.mine r = some (n, root)) :
    c.owner r = some (n, root) ∧ root.lent = false := by
  unfold Check.mine at found
  cases owner : c.owner r with
  | none => simp [owner] at found
  | some pair =>
    obtain ⟨k, one⟩ := pair
    simp only [owner] at found
    cases lent : one.lent with
    | true => simp [lent] at found
    | false =>
      simp only [lent, Bool.false_eq_true, ite_false, Option.some.injEq, Prod.mk.injEq] at found
      obtain ⟨rfl, rfl⟩ := found
      exact ⟨rfl, lent⟩

theorem soft_some {c : Check} {r n : Nat} {root : Root} (found : c.soft r = some (n, root)) :
    c.owner r = some (n, root) ∧ root.frozen = false := by
  unfold Check.soft at found
  cases owner : c.owner r with
  | none => simp [owner] at found
  | some pair =>
    obtain ⟨k, one⟩ := pair
    simp only [owner] at found
    cases frozen : one.frozen with
    | true => simp [frozen] at found
    | false =>
      simp only [frozen, Bool.false_eq_true, ite_false, Option.some.injEq,
        Prod.mk.injEq] at found
      obtain ⟨rfl, rfl⟩ := found
      exact ⟨rfl, frozen⟩

theorem owner_some {c : Check} {r n : Nat} {root : Root} (found : c.owner r = some (n, root)) :
    c.seen r = .root n ∧ c.root n = some root ∧ root.alive = true := by
  unfold Check.owner at found
  cases seen : c.seen r with
  | root k =>
    simp only [seen] at found
    cases known : c.root k with
    | none => simp [known] at found
    | some one =>
      simp only [known] at found
      by_cases alive : one.alive = true
      · simp only [alive, ite_true, Option.some.injEq, Prod.mk.injEq] at found
        obtain ⟨rfl, rfl⟩ := found
        exact ⟨rfl, known, alive⟩
      · simp [alive] at found
  | _ => simp [seen] at found

/-- A register that points at an alive root holds the address of an alive block. -/
theorem Fits.target (fits : Fits frame guest origin place tag c m) {r n : Nat} {root : Root}
    (found : c.owner r = some (n, root)) :
    m.reg r = .ptr (place n) ∧ m.target r = some (place n) := by
  obtain ⟨seen, known, alive⟩ := owner_some found
  have agree := fits.regs r
  rw [seen] at agree
  have value : m.reg r = .ptr (place n) := agree.2
  exact ⟨value, by simp [Machine.target, value, fits.alive n root known, alive]⟩

/-- A part of a value that is of one of several classes holds the fields of one of them,
whether the function may change the value or only read it. -/
theorem Fits.within_chosen (fits : Fits frame guest origin place tag c m) {t : Nat}
    {s : Shape} {x : Blk} (within : Within place tag c m.cells t s x) : s.Chosen (m.cells x) := by
  rcases within with ⟨tg, known, shape, _⟩ | ⟨root, found, frozen, under⟩
  · rw [← shape]
    exact fits.choice x tg known
  · exact fits.choices t root s x found frozen under

/-- A part that stands for a class is one of the parts of the block. -/
theorem Shape.picked_lt {s : Shape} {i : Nat} (picked : s.picked i = true) : i < s.width := by
  obtain ⟨u, own⟩ := Shape.fixed_own (Shape.picked_fixed picked)
  exact Shape.part_lt own

/-- What the check lets be read is an alive block that is a part of a value of one of the
roots it names. -/
theorem Fits.node (fits : Fits frame guest origin place tag c m) {r : Nat} {tops : List Nat}
    {s : Shape} (found : c.node r = some (tops, s)) :
    ∃ x, m.reg r = .ptr x ∧ m.target r = some x ∧
      (∃ t ∈ tops, Within place tag c m.cells t s x) ∧ ∀ t ∈ tops, c.Live t := by
  unfold Check.node at found
  have agree := fits.regs r
  cases seen : c.seen r with
  | root n =>
    rw [seen] at found agree
    dsimp only at found
    cases known : c.root n with
    | none => simp [known] at found
    | some root =>
      rw [known] at found
      dsimp only at found
      by_cases alive : root.alive = true
      · rw [if_yes alive] at found
        cases found
        have value : m.reg r = .ptr (place n) := agree.2
        refine ⟨place n, value, ?_, ⟨n, by simp, ?_⟩, ?_⟩
        · simp [Machine.target, value, fits.alive n root known, alive]
        · cases frozen : root.frozen with
          | false => exact Or.inl ⟨_, fits.roots n root known alive frozen, rfl, rfl⟩
          | true => exact Or.inr ⟨root, known, frozen, .self⟩
        · intro t among
          have here : t = n := by simpa using among
          exact here ▸ ⟨root, known, alive⟩
      · rw [if_no alive] at found
        cases found
  | item names shape =>
    rw [seen] at found agree
    dsimp only at found
    by_cases all : names.all c.live = true
    · rw [if_yes all] at found
      cases found
      have living : ∀ t ∈ tops, c.Live t := fun t among =>
        live_iff.mp (List.all_eq_true.mp all t among)
      obtain ⟨_, x, value, inside⟩ := agree
      obtain ⟨t, among, within⟩ := inside living
      refine ⟨x, value, ?_, ⟨t, among, within⟩, living⟩
      simp [Machine.target, value, (fits.within_alive within).1]
    · rw [if_no all] at found
      cases found
  | null => simp [seen] at found
  | plain => simp [seen] at found
  | loose names shape => simp [seen] at found
  | gone => simp [seen] at found

/-- What the check lets be changed is an alive block that is a part of the value of the
root it names, which is alive and not frozen. -/
theorem inner_some {c : Check} {r n : Nat} {root : Root}
    {s : Shape} (found : c.inner r = some (n, root, s)) :
    c.root n = some root ∧ root.alive = true ∧ root.frozen = false ∧
      c.node r = some ([n], s) := by
  unfold Check.inner at found
  cases seen : c.seen r with
  | root k =>
    rw [seen] at found
    dsimp only at found
    cases known : c.root k with
    | none => simp [known] at found
    | some one =>
      rw [known] at found
      dsimp only at found
      by_cases fine : (one.alive && !one.frozen) = true
      · rw [if_yes fine] at found
        cases found
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at fine
        refine ⟨known, fine.1, fine.2, ?_⟩
        simp [Check.node, seen, known, fine.1]
      · rw [if_no fine] at found
        cases found
  | item names shape =>
    rw [seen] at found
    match names, found with
    | [k], found =>
      dsimp only at found
      cases known : c.root k with
      | none => simp [known] at found
      | some one =>
        rw [known] at found
        dsimp only at found
        by_cases fine : (one.alive && !one.frozen) = true
        · rw [if_yes fine] at found
          cases found
          simp only [Bool.and_eq_true, Bool.not_eq_true'] at fine
          refine ⟨known, fine.1, fine.2, ?_⟩
          simp [Check.node, seen, Check.live, known, fine.1]
        · rw [if_no fine] at found
          cases found
    | [], found => simp at found
    | _ :: _ :: _, found => simp at found
  | null => simp [seen] at found
  | plain => simp [seen] at found
  | loose names shape => simp [seen] at found
  | gone => simp [seen] at found

/-- A part of a value has room for every part its shape names. -/
theorem Fits.room (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    {i : Nat} {p : Part} (known : tag x = some t) (part : t.shape.part i = some p) :
    i < m.size x :=
  Nat.lt_of_lt_of_le (Shape.part_lt part) (fits.sized x t known)

/-- An alive block is an old block. -/
theorem Fits.alive_low (fits : Fits frame guest origin place tag c m) {x : Blk}
    (alive : m.alive x = true) : x.1 < m.next := by
  apply Nat.lt_of_not_le
  intro far
  rw [fits.fresh x far] at alive
  cases alive

/-- A part of a value is an old block. -/
theorem Fits.tag_low (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) : x.1 < m.next := by
  apply Nat.lt_of_not_le
  intro far
  have dead := fits.fresh x far
  rw [(fits.tops x t known).1] at dead
  cases dead

theorem Inside.mono {place' : Nat → Blk} {tag' : Blk → Option Tag} {c' : Check}
    {cells cells' : Blk → Nat → List Blk} {tops : List Nat} {shape : Shape} {x : Blk}
    (inside : Inside place tag c cells tops shape x)
    (live : ∀ t ∈ tops, c'.Live t → c.Live t)
    (each : ∀ t ∈ tops, Within place tag c cells t shape x →
      ∃ t' ∈ tops, Within place' tag' c' cells' t' shape x) :
    Inside place' tag' c' cells' tops shape x := by
  intro living
  obtain ⟨t, among, within⟩ := inside fun t among => live t among (living t among)
  exact each t among within

/-- A part of a value stays one when its tag stays a tag of a value of one of the roots,
and when the roots that may only be read and what is under them stay. -/
theorem Inside.keep {place' : Nat → Blk} {tag' : Blk → Option Tag} {c' : Check}
    {cells cells' : Blk → Nat → List Blk} {tops : List Nat} {shape : Shape} {x : Blk}
    (inside : Inside place tag c cells tops shape x)
    (live : ∀ t ∈ tops, c'.Live t → c.Live t)
    (tags : ∀ tg, tag x = some tg → (∃ t ∈ tops, tg.top = place t) →
      ∃ tg', tag' x = some tg' ∧ tg'.shape = tg.shape ∧ ∃ t ∈ tops, tg'.top = place' t)
    (views : ∀ t ∈ tops, ∀ root, c.root t = some root → root.frozen = true →
      ∃ root', c'.root t = some root' ∧ root'.frozen = true ∧ root'.shape = root.shape ∧
        place' t = place t ∧ ∀ u y, Under cells root.shape (place t) u y →
          Under cells' root.shape (place t) u y) :
    Inside place' tag' c' cells' tops shape x := by
  refine inside.mono live ?_
  intro t among within
  rcases within with ⟨tg, known, shape_is, top⟩ | ⟨root, found, frozen, under⟩
  · obtain ⟨tg', known', shape', t', among', top'⟩ := tags tg known ⟨t, among, top⟩
    exact ⟨t', among', Or.inl ⟨tg', known', shape'.trans shape_is, top'⟩⟩
  · obtain ⟨root', found', frozen', same_shape, same_place, same_cells⟩ :=
      views t among root found frozen
    refine ⟨t, among, Or.inr ⟨root', found', frozen', ?_⟩⟩
    rw [same_shape, same_place]
    exact same_cells _ _ under

theorem Inside.wider {cells : Blk → Nat → List Blk} {tops bigger : List Nat} {shape : Shape}
    {x : Blk} (inside : Inside place tag c cells tops shape x) (sub : ∀ t ∈ tops, t ∈ bigger) :
    Inside place tag c cells bigger shape x := by
  intro living
  obtain ⟨t, among, within⟩ := inside fun t among => living t (sub t among)
  exact ⟨t, sub t among, within⟩

theorem Agrees.mono {place' : Nat → Blk} {tag' : Blk → Option Tag} {c' : Check}
    {cells cells' : Blk → Nat → List Blk} {s : Seen}
    {v : Val} (agree : Agrees place tag c cells s v) (next : c.next ≤ c'.next)
    (same : ∀ n, n < c.next → place' n = place n)
    (inside : ∀ tops shape x, (∀ t ∈ tops, t < c.next) →
      Inside place tag c cells tops shape x → Inside place' tag' c' cells' tops shape x) :
    Agrees place' tag' c' cells' s v := by
  cases s with
  | null => exact agree
  | plain => exact agree
  | gone => trivial
  | root n =>
    refine ⟨Nat.lt_of_lt_of_le agree.1 next, ?_⟩
    rw [same n agree.1]
    exact agree.2
  | item tops shape =>
    obtain ⟨low, x, value, among⟩ := agree
    exact ⟨fun t at_t => Nat.lt_of_lt_of_le (low t at_t) next, x, value,
      inside tops shape x low among⟩
  | loose tops shape =>
    obtain ⟨low, either⟩ := agree
    refine ⟨fun t at_t => Nat.lt_of_lt_of_le (low t at_t) next, ?_⟩
    rcases either with nothing | ⟨x, value, among⟩
    · exact Or.inl nothing
    · exact Or.inr ⟨x, value, inside tops shape x low among⟩

theorem Agrees.set {cells : Blk → Nat → List Blk} {s : Seen} {v : Val}
    (agree : Agrees place tag c cells s v) (r : Nat) (t : Seen) :
    Agrees place tag (c.set r t) cells s v := by
  cases s <;> exact agree

/-- Writing a register changes nothing but the register. -/
theorem Fits.set (fits : Fits frame guest origin place tag c m) (r : Nat) {s : Seen} {v : Val}
    (agree : Agrees place tag c m.cells s v) :
    Fits frame guest origin place tag (c.set r s) (m.set r v) where
  unseen := fits.unseen
  fresh := fits.fresh
  far := fits.far
  low := fits.low
  twin := fits.twin
  regs := fun x => by
    by_cases same : x = r
    · simp only [Check.set, Machine.set, same, ite_true]
      exact agree.set r s
    · simp only [Check.set, Machine.set, same, ite_false]
      exact (fits.regs x).set r s
  alive := fits.alive
  roots := fits.roots
  tops := fits.tops
  down := fits.down
  sole := fits.sole
  up := fits.up
  owned := fits.owned
  srcs := fits.srcs
  looks := fits.looks
  sized := fits.sized
  choice := fits.choice
  choices := fits.choices
  empties := fits.empties
  outside := fits.outside
  lents := fits.lents
  guests := fits.guests
  named := fits.named
  views := fits.views
  gazes := fits.gazes
  firms := fun x tops t y firm seen value live => by
    by_cases same : x = r
    · simp [Check.set, same] at firm
    · simp only [Check.set, same, ite_false] at firm seen
      simp only [Machine.set, same, ite_false] at value
      exact fits.firms x tops t y firm seen value live
  notes := by
    have marks := marks_cleared (c := c) (c' := c.set r s) (m := m) (m' := m.set r v) (r := r)
      (if_yes rfl) fun x other => ⟨if_no other, if_no other⟩
    refine fits.notes.grown (Nat.le_refl _) marks.1 marks.2
      (fun n root _ known alive => ⟨root, known, alive, rfl, rfl, fun _ inside => inside⟩)
      (fun _ _ far known => (fits.no_far known far).elim)
      (fun _ _ _ _ _ _ _ _ _ _ inside => inside)

/-- What it takes for a register to be held for firm. -/
def FirmAt (place : Nat → Blk) (c : Check) (m : Machine) (r : Nat) : Prop :=
  ∀ tops s x, (c.seen r = .item tops s ∨ c.seen r = .loose tops s) → m.reg r = .ptr x →
    (∀ t ∈ tops, c.Live t) →
    ∃ t ∈ tops, ∃ root, c.root t = some root ∧ Firm m.cells root.shape (place t) s x

/-- Noting a register as firm changes nothing, when the register is. -/
theorem Fits.noted (fits : Fits frame guest origin place tag c m) (r : Nat) (bit : Bool)
    (firm : bit = true → FirmAt place c m r) :
    Fits frame guest origin place tag (c.noted r bit) m where
  unseen := fits.unseen
  fresh := fits.fresh
  far := fits.far
  low := fits.low
  twin := fits.twin
  regs := fits.regs
  alive := fits.alive
  roots := fits.roots
  tops := fits.tops
  down := fits.down
  sole := fits.sole
  up := fits.up
  owned := fits.owned
  srcs := fits.srcs
  looks := fits.looks
  sized := fits.sized
  choice := fits.choice
  choices := fits.choices
  empties := fits.empties
  outside := fits.outside
  lents := fits.lents
  guests := fits.guests
  named := fits.named
  views := fits.views
  gazes := fits.gazes
  firms := fun x tops t y firm_x seen value live => by
    by_cases same : x = r
    · subst same
      have on : bit = true := by simpa [Check.noted] using firm_x
      exact firm on tops t y seen value live
    · have was : c.firm x = true := by simpa [Check.noted, same] using firm_x
      exact fits.firms x tops t y was seen value live
  notes := ⟨fits.notes.low_way, fits.notes.low_came, fits.notes.ways, fits.notes.cames,
    fits.notes.fulls⟩

/-- What it takes for a note to be true of the value in a register. -/
structure NoteAt (place : Nat → Blk) (c : Check) (m : Machine) (r : Nat) (note : Note) :
    Prop where
  low_way : ∀ n i, note.way = some (n, i) → n < c.next
  low_came : ∀ n i, note.came = some (n, i) → n < c.next
  way : ∀ n i x root, note.way = some (n, i) → m.reg r = .ptr x → c.root n = some root →
    root.alive = true → Below m.cells root.shape (place n) i x
  came : ∀ n i root, note.came = some (n, i) → m.reg r ≠ .null → c.root n = some root →
    root.alive = true → m.cells (place n) i ≠ []

theorem Fits.note_at (fits : Fits frame guest origin place tag c m) (r : Nat) :
    NoteAt place c m r (c.note r) where
  low_way := fits.notes.low_way r
  low_came := fits.notes.low_came r
  way := fits.notes.ways r
  came := fits.notes.cames r

/-- Noting what is true of the value in a register changes nothing. -/
theorem Fits.remarked (fits : Fits frame guest origin place tag c m) (r : Nat) {note : Note}
    (at_r : NoteAt place c m r note) :
    Fits frame guest origin place tag (c.remarked r note) m where
  unseen := fits.unseen
  fresh := fits.fresh
  far := fits.far
  low := fits.low
  twin := fits.twin
  regs := fits.regs
  alive := fits.alive
  roots := fits.roots
  tops := fits.tops
  down := fits.down
  sole := fits.sole
  up := fits.up
  owned := fits.owned
  srcs := fits.srcs
  looks := fits.looks
  sized := fits.sized
  choice := fits.choice
  choices := fits.choices
  empties := fits.empties
  outside := fits.outside
  lents := fits.lents
  guests := fits.guests
  named := fits.named
  views := fits.views
  gazes := fits.gazes
  firms := fits.firms
  notes := by
    have here : (c.remarked r note).note r = note := if_yes rfl
    have there : ∀ {x : Nat}, x ≠ r → (c.remarked r note).note x = c.note x := if_no
    constructor
    · intro x n i found
      by_cases same : x = r
      · rw [same, here] at found
        exact at_r.low_way n i found
      · rw [there same] at found
        exact fits.notes.low_way x n i found
    · intro x n i found
      by_cases same : x = r
      · rw [same, here] at found
        exact at_r.low_came n i found
      · rw [there same] at found
        exact fits.notes.low_came x n i found
    · intro x n i y root found value known alive
      by_cases same : x = r
      · rw [same] at found value
        rw [here] at found
        exact at_r.way n i y root found value known alive
      · rw [there same] at found
        exact fits.notes.ways x n i y root found value known alive
    · intro x n i root found value known alive
      by_cases same : x = r
      · rw [same] at found value
        rw [here] at found
        exact at_r.came n i root found value known alive
      · rw [there same] at found
        exact fits.notes.cames x n i root found value known alive
    · exact fits.notes.fulls

/-- A part of the value of a root is under the block of the root. -/
theorem Fits.within_reach (fits : Fits frame guest origin place tag c m) {t : Nat} {s : Shape}
    {x : Blk} (within : Within place tag c m.cells t s x) {root : Root}
    (found : c.root t = some root) : Under m.cells root.shape (place t) s x := by
  rcases within with ⟨tg, known, shape, top⟩ | ⟨view, found_v, _, under⟩
  · obtain ⟨n, other, found_n, _, here, under⟩ := fits.tag_under tg.level known rfl
    have same := fits.one n t other root found_n found (here.trans top)
      (fits.top_soft known found_n here)
    subst same
    rw [found_n] at found
    cases found
    rw [← shape]
    exact under
  · rw [found] at found_v
    cases found_v
    exact under

/-- What is under a part of a value is a part of the value. -/
theorem Fits.within_under (fits : Fits frame guest origin place tag c m) {t : Nat} {s : Shape}
    {x : Blk} (within : Within place tag c m.cells t s x) {u : Shape} {z : Blk}
    (under : Under m.cells s x u z) : Within place tag c m.cells t u z := by
  induction under with
  | self => exact within
  | down above part inside ih => exact fits.within_down ih part inside

/-- What is under a root that may only be read and is of the frame is the same in a machine
whose frame is the same. -/
theorem Fits.view_moved (fits : Fits frame guest origin place tag c m) {after : Machine}
    (cells : ∀ x, frame x → after.cells x = m.cells x)
    (alive : ∀ x, frame x → after.alive x = m.alive x)
    (sizes : ∀ x, frame x → after.size x = m.size x) {n : Nat} {root : Root}
    (framed : ∀ t y, Under m.cells root.shape (place n) t y →
      frame y ∧ m.alive y = true ∧ t.width ≤ m.size y) :
    ∀ t y, Under after.cells root.shape (place n) t y →
      Under m.cells root.shape (place n) t y ∧ frame y ∧ after.alive y = true ∧
        t.width ≤ after.size y := by
  intro t y under
  have before := (fits.view_same cells fun u x above => (framed u x above).1).mp under
  obtain ⟨in_frame, live, room⟩ := framed t y before
  refine ⟨before, in_frame, ?_, ?_⟩
  · rw [alive y in_frame]
    exact live
  · rw [sizes y in_frame]
    exact room

/-- What the looks under such a root point at is the same in such a machine. -/
theorem Fits.gaze_moved (fits : Fits frame guest origin place tag c m) {after : Machine}
    (cells : ∀ x, frame x → after.cells x = m.cells x)
    (alive : ∀ x, frame x → after.alive x = m.alive x)
    (sizes : ∀ x, frame x → after.size x = m.size x) {n : Nat} {root : Root}
    (known : c.root n = some root) (frozen : root.frozen = true) (sound : root.stale = false)
    (framed : ∀ t y, Under m.cells root.shape (place n) t y →
      frame y ∧ m.alive y = true ∧ t.width ≤ m.size y)
    {t : Shape} {y : Blk} {i : Nat} {s : Shape}
    (under : Under after.cells root.shape (place n) t y) (part : t.part i = some (.look s)) :
    ∀ z ∈ after.cells y i, Inside place tag c m.cells root.srcs s z := by
  obtain ⟨before, in_frame, _⟩ := fits.view_moved cells alive sizes framed t y under
  rw [cells y in_frame]
  exact fits.gazes n root t y i s known frozen sound before part

/-- A block that sits in a fixed part inside a value the function was lent sits there after
a step that keeps what the function may not change. -/
theorem Pinned.kept {m after : Machine} (kept : Kept frame guest m after) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) : Pinned guest after.cells s y := by
  obtain ⟨still, g, form, t, x, i, lent, way, fixed, part, inside⟩ := pinned
  exact ⟨still, g, form, t, x, i, lent, kept.firm g form lent t x way, fixed, part,
    kept.fixed g form lent t x i way fixed y inside⟩

/-- What is under a root that may only be read is under it after a step that keeps what the
function may not change. -/
theorem Fits.under_kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) {t : Shape} {y : Blk}
    (under : Under m.cells root.shape (place n) t y) :
    Under after.cells root.shape (place n) t y := by
  rcases (fits.views n root known frozen).2 with framed | pinned
  · exact under.same fun u x above => kept.cells x (framed u x above).1
  · obtain ⟨still, g, form, t0, x, i, lent, way, fixed, part, inside⟩ := pinned
    have top : Firm m.cells form g root.shape (place n) := .down way fixed part inside
    exact ((under.firm_of_still still).1.keep fun u w j above fixed_j v among =>
      kept.fixed g form lent u w j (top.trans above) fixed_j v among).under

/-- A root that may only be read is one after a step that keeps what the function may not
change. -/
theorem Fits.view_kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) :
    root.lent = true ∧
      ((∀ t y, Under after.cells root.shape (place n) t y →
          frame y ∧ after.alive y = true ∧ t.width ≤ after.size y) ∨
        Pinned guest after.cells root.shape (place n)) := by
  obtain ⟨lent, kinds⟩ := fits.views n root known frozen
  refine ⟨lent, ?_⟩
  rcases kinds with framed | pinned
  · refine Or.inl fun t y under => ?_
    exact (fits.view_moved kept.cells (fun x in_frame => kept.alive x (Or.inl in_frame))
      (fun x in_frame => kept.sizes x (fits.outside x in_frame)) framed t y under).2
  · exact Or.inr (pinned.kept kept)

/-- What is under a root that may only be read after a step that keeps what the function
may not change was under it before. -/
theorem Fits.under_was (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) {t : Shape} {y : Blk}
    (under : Under after.cells root.shape (place n) t y) :
    Under m.cells root.shape (place n) t y := by
  induction under with
  | self => exact .self
  | down above part inside ih =>
    refine .down ih part ?_
    rcases (fits.views n root known frozen).2 with framed | pinned
    · rw [← kept.cells _ (framed _ _ ih).1]
      exact inside
    · rw [← kept.still _ _ (pinned.under ih)]
      exact inside

/-- A block of one of several classes under a root that may only be read holds the fields
of one of them after such a step. -/
theorem Fits.choices_kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) {t : Shape} {y : Blk}
    (under : Under after.cells root.shape (place n) t y) : t.Chosen (after.cells y) := by
  have before := fits.under_was kept known frozen under
  have same : after.cells y = m.cells y := by
    rcases (fits.views n root known frozen).2 with framed | pinned
    · exact kept.cells y (framed t y before).1
    · exact kept.still t y (pinned.under before)
  rw [same]
  exact fits.choices n root t y known frozen before

/-- What is under a root that may only be read keeps its cells after a step that keeps what
the function may not change. -/
theorem Fits.view_cells (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) {t : Shape} {y : Blk}
    (under : Under m.cells root.shape (place n) t y) : after.cells y = m.cells y := by
  rcases (fits.views n root known frozen).2 with framed | pinned
  · exact kept.cells y (framed t y under).1
  · exact kept.still t y (pinned.under under)

/-- What a part of the block of a root that may only be read owns is owned by it after such
a step. -/
theorem Fits.below_kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n i : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) {x : Blk}
    (below : Below m.cells root.shape (place n) i x) :
    Below after.cells root.shape (place n) i x :=
  below.along fun _ y _ _ _ _ above _ inside _ => by
    rw [fits.view_cells kept known frozen above]
    exact inside

theorem softWay_some {c : Check} {way : Option (Nat × Nat)} {n i : Nat}
    (found : c.softWay way = some (n, i)) :
    way = some (n, i) ∧ ∃ root, c.root n = some root ∧ root.frozen = false := by
  unfold Check.softWay at found
  cases way with
  | none => cases found
  | some pair =>
    obtain ⟨k, j⟩ := pair
    dsimp only at found
    cases known : c.root k with
    | none => simp [known] at found
    | some root =>
      simp only [known] at found
      cases frozen : root.frozen with
      | true => simp [frozen] at found
      | false =>
        simp only [frozen, Bool.false_eq_true, ite_false] at found
        cases found
        exact ⟨rfl, root, known, frozen⟩

/-- A block has one shape in the values the function may change, however it is reached. -/
theorem Fits.one_shape (fits : Fits frame guest origin place tag c m) {t n : Nat}
    {s u : Shape} {x : Blk} {root : Root} (within : Within place tag c m.cells t s x)
    (known : c.root n = some root) (alive : root.alive = true) (soft : root.frozen = false)
    (under : Under m.cells root.shape (place n) u x) : s = u := by
  obtain ⟨tx, known_x, shape_x, _⟩ := fits.under_root known alive soft under
  rcases within with ⟨tg, known', shape, _⟩ | ⟨view, found, frozen, under'⟩
  · rw [known_x] at known'
    cases known'
    exact shape.symm.trans shape_x
  · rcases (fits.views t view found frozen).2 with framed | pinned
    · exact absurd (framed s x under').1 (fits.tops x tx known_x).2.1
    · obtain ⟨ty, _, _, known_y, shape_y, _⟩ := fits.pin_part pinned under'
      rw [known_x] at known_y
      cases known_y
      exact shape_y.symm.trans shape_x

/-- What a part of the block of a root owns is a part of the value, deeper than its top. -/
theorem Fits.below_tag (fits : Fits frame guest origin place tag c m) {n i : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (soft : root.frozen = false) {x : Blk} (below : Below m.cells root.shape (place n) i x) :
    ∃ tx, tag x = some tx ∧ tx.top = place n ∧ tx.level ≠ 0 := by
  obtain ⟨u, z, s, part, inside, under⟩ := below
  have kid := (fits.down _ _ i u (fits.roots n root known alive soft) part).2 z inside
  obtain ⟨tx, known_x, _, top_x, deeper, _⟩ := fits.forest.under kid under
  refine ⟨tx, known_x, top_x, ?_⟩
  have low : 0 + 1 ≤ tx.level := deeper
  omega

theorem Fits.below_deep (fits : Fits frame guest origin place tag c m) {n i : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (soft : root.frozen = false) {x : Blk} (below : Below m.cells root.shape (place n) i x) :
    x ≠ place n := by
  intro same
  obtain ⟨tx, known_x, _, deep⟩ := fits.below_tag known alive soft below
  rw [same, fits.roots n root known alive soft] at known_x
  cases known_x
  exact deep rfl

/-- A block is owned by one part of the block of a root. -/
theorem Fits.one_way (fits : Fits frame guest origin place tag c m) {n i j : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (soft : root.frozen = false) {x : Blk} (first : Below m.cells root.shape (place n) i x)
    (second : Below m.cells root.shape (place n) j x) : i = j := by
  obtain ⟨u, z, s, part, inside, under⟩ := first
  obtain ⟨u', z', s', part', inside', under'⟩ := second
  have top := fits.roots n root known alive soft
  have kid := (fits.down _ _ i u top part).2 z inside
  have kid' := (fits.down _ _ j u' top part').2 z' inside'
  have same : z = z' := fits.forest.under_one kid kid' rfl under under'
  exact (fits.sole _ _ _ _ i j u u' z top top part part' inside (same ▸ inside')).2

/-- What is under a block a part of the block of a root owns is owned by that part. -/
theorem Below.deeper (fits : Fits frame guest origin place tag c m) {n i : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (soft : root.frozen = false) {b x : Blk} {tb : Tag} {t : Shape}
    (below : Below m.cells root.shape (place n) i b) (known_b : tag b = some tb)
    (under : Under m.cells tb.shape b t x) : Below m.cells root.shape (place n) i x := by
  obtain ⟨u, z, s, part, inside, above⟩ := below
  have way : Under m.cells root.shape (place n) s b :=
    Under.trans (.down .self part inside) above
  obtain ⟨tb', known', shape', _⟩ := fits.under_root known alive soft way
  rw [known_b] at known'
  cases known'
  rw [shape'] at under
  exact ⟨u, z, t, part, inside, above.trans under⟩

theorem parted_some {n : Nat} {p q : Option (Nat × Nat)} (apart : parted n p q = true) :
    ∃ i j, p = some (n, i) ∧ q = some (n, j) ∧ i ≠ j := by
  unfold parted at apart
  cases p with
  | none => cases apart
  | some first =>
    cases q with
    | none => cases apart
    | some second =>
      obtain ⟨k, i⟩ := first
      obtain ⟨l, j⟩ := second
      simp only [Bool.and_eq_true, beq_iff_eq, bne_iff_ne] at apart
      obtain ⟨⟨rfl, rfl⟩, differ⟩ := apart
      exact ⟨i, j, rfl, rfl, differ⟩

theorem within_some {n : Nat} {p : Option (Nat × Nat)} (speaks : within n p = true) :
    ∃ i, p = some (n, i) := by
  unfold within at speaks
  cases p with
  | none => cases speaks
  | some pair =>
    obtain ⟨k, i⟩ := pair
    have same : k = n := by simpa using speaks
    exact ⟨i, by rw [same]⟩

/-- A part of a value stays one after a step that keeps what the function may not
change, when the tags stay. -/
theorem Fits.inside_kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after)
    {tops : List Nat} {u : Shape} {y : Blk} (inside : Inside place tag c m.cells tops u y) :
    Inside place tag c after.cells tops u y := by
  refine inside.keep (fun _ _ live => live) (fun tg known top => ⟨tg, known, rfl, top⟩) ?_
  intro t _ root found frozen
  exact ⟨root, found, frozen, rfl, rfl, fun u y under => fits.under_kept kept found frozen under⟩

/-- What the looks under a root that may only be read point at is the same after such a
step. -/
theorem Fits.gaze_kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (kept : Kept frame guest m after) {n : Nat} {root : Root} (known : c.root n = some root)
    (frozen : root.frozen = true) (sound : root.stale = false) {t : Shape} {y : Blk} {i : Nat}
    {s : Shape} (under : Under after.cells root.shape (place n) t y)
    (part : t.part i = some (.look s)) :
    ∀ z ∈ after.cells y i, Inside place tag c m.cells root.srcs s z := by
  rcases (fits.views n root known frozen).2 with framed | pinned
  · exact fits.gaze_moved kept.cells (fun x in_frame => kept.alive x (Or.inl in_frame))
      (fun x in_frame => kept.sizes x (fits.outside x in_frame)) known frozen sound framed
      under part
  · obtain ⟨_, u, same, _⟩ := Shape.still_part (under.firm_of_still pinned.1).2 part
    cases same

/-- What the function may not touch is an old block. -/
theorem Fits.quiet_low (fits : Fits frame guest origin place tag c m) {x : Blk}
    (quiet : frame x ∨ ∃ form, guest x = some form) : x.1 < m.next := by
  rcases quiet with framed | ⟨shape, lent⟩
  · exact fits.outside x framed
  · obtain ⟨n, root, known, here, _⟩ := fits.guests x shape lent
    rw [← here]
    exact fits.low n root known

/-- When the machine changes only the cells of blocks that are parts of values, and frees
only parts of values of roots of its own or what a root it may change owns, what the
function may not change is kept. -/
theorem Fits.kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (next : m.next ≤ after.next)
    (alive : ∀ x, after.alive x ≠ m.alive x → x.1 < m.next →
      ∃ t n root, tag x = some t ∧ c.root n = some root ∧ place n = t.top ∧
        (root.lent = false ∨ (root.frozen = false ∧ t.level ≠ 0)))
    (cells : ∀ x, after.cells x ≠ m.cells x → x.1 < m.next →
      ∃ t n root, tag x = some t ∧ c.root n = some root ∧ place n = t.top ∧
        root.frozen = false ∧
        (t.level = 0 ∨ (∃ i u, t.shape.part i = some u ∧ t.shape.fixed i = false) ∨
          root.lent = false))
    (sizes : ∀ x, x.1 < m.next → after.size x = m.size x)
    (fixed : ∀ n root, c.root n = some root → root.alive = true → root.lent = true →
      root.frozen = false → ∀ s y i, Firm m.cells root.shape (place n) s y →
        s.fixed i = true → ∀ z ∈ m.cells y i, z ∈ after.cells y i) :
    Kept frame guest m after where
  next := next
  sizes := sizes
  fixed := fun x form lent s y i way fixed_i z inside => by
    obtain ⟨n, root, found, here, alive, is_lent, shape, soft⟩ := fits.guests x form lent
    exact fixed n root found alive is_lent soft s y i (by rw [here, shape]; exact way) fixed_i
      z inside
  still := fun s z pinned => by
    apply Classical.byContradiction
    intro differ
    obtain ⟨tz, k, rk, known_z, shape_z, deep, found_k, _, soft_k, lent_k, here_k, _⟩ :=
      fits.pin_tag pinned
    obtain ⟨t, n, root, known, found, here, _, kinds⟩ := cells z differ (fits.tag_low known_z)
    rw [known_z] at known
    cases known
    rcases kinds with flat | ⟨i, u, part, loose⟩ | mine
    · exact deep flat
    · obtain ⟨fixed_i, _⟩ := Shape.still_part (shape_z ▸ pinned.1) part
      rw [fixed_i] at loose
      cases loose
    · have same := fits.one k n rk root found_k found (here_k.trans here.symm) soft_k
      subst same
      rw [found] at found_k
      cases found_k
      rw [mine] at lent_k
      cases lent_k
  alive := fun x quiet => by
    apply Classical.byContradiction
    intro differ
    obtain ⟨t, n, root, known, found, here, either⟩ := alive x differ (fits.quiet_low quiet)
    rcases quiet with framed | ⟨shape, lent⟩
    · exact (fits.tops x t known).2.1 framed
    · obtain ⟨k, other, found_k, there, live, is_lent, _, soft⟩ := fits.guests x shape lent
      have tag_x := fits.roots k other found_k live soft
      rw [there, known] at tag_x
      cases tag_x
      have same := fits.one k n other root found_k found (there.trans here.symm) soft
      subst same
      rw [found] at found_k
      cases found_k
      rcases either with mine | ⟨_, deep⟩
      · rw [mine] at is_lent
        cases is_lent
      · exact deep rfl
  cells := fun x framed => by
    apply Classical.byContradiction
    intro differ
    obtain ⟨t, _, _, known, _⟩ := cells x differ (fits.outside x framed)
    exact (fits.tops x t known).2.1 framed

/-- A way through fixed parts from the block of a root the function may change goes through
parts of the value of the root. -/
theorem Fits.firm_tag (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) (soft : root.frozen = false)
    {s : Shape} {x : Blk} (firm : Firm m.cells root.shape (place n) s x) :
    ∃ tx, tag x = some tx ∧ tx.shape = s ∧ tx.top = place n :=
  fits.under_root known alive soft firm.under

/-- A way through fixed parts from the block of a root that may only be read goes through
blocks of the frame, or through parts of a value the function was lent that are deeper than
its top and fixed all the way down. -/
theorem Fits.firm_kind (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (frozen : root.frozen = true) {s : Shape} {x : Blk}
    (firm : Firm m.cells root.shape (place n) s x) :
    frame x ∨
      ∃ tx k rk, tag x = some tx ∧ tx.shape = s ∧ tx.level ≠ 0 ∧ s.still = true ∧
        c.root k = some rk ∧ rk.alive = true ∧ rk.frozen = false ∧ rk.lent = true ∧
        place k = tx.top := by
  rcases (fits.views n root known frozen).2 with framed | pinned
  · exact Or.inl (framed _ _ firm.under).1
  · exact Or.inr (fits.pin_part pinned firm.under)

/-- A block reached through fixed parts from the block of an alive root is old. -/
theorem Fits.firm_low (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) {s : Shape} {x : Blk}
    (firm : Firm m.cells root.shape (place n) s x) : x.1 < m.next := by
  by_cases soft : root.frozen = false
  · obtain ⟨tx, known_x, _, _⟩ := fits.firm_tag known alive soft firm
    exact fits.tag_low known_x
  · have frozen : root.frozen = true := by simpa using soft
    rcases fits.firm_kind known frozen firm with framed | ⟨tx, _, _, known_x, _⟩
    · exact fits.outside x framed
    · exact fits.tag_low known_x

/-- What is under an alive root is old. -/
theorem Fits.under_low (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) {s : Shape} {x : Blk}
    (under : Under m.cells root.shape (place n) s x) : x.1 < m.next := by
  cases frozen : root.frozen with
  | false =>
    obtain ⟨tx, known_x, _, _⟩ := fits.under_root known alive frozen under
    exact fits.tag_low known_x
  | true => exact fits.alive_low (fits.view_all known frozen under).1

/-- A fixed part on a way through fixed parts keeps its cells when the old blocks keep
theirs. -/
theorem Fits.fixed_same (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true)
    {cells : Blk → Nat → List Blk}
    (same : ∀ y i, y.1 < m.next → cells y i = m.cells y i) {u : Shape} {y : Blk} {j : Nat}
    (above : Firm m.cells root.shape (place n) u y) :
    ∀ z ∈ m.cells y j, z ∈ cells y j := by
  intro z inside
  rw [same y j (fits.firm_low known alive above)]
  exact inside

/-- The way through fixed parts stays when the old blocks keep their cells. -/
theorem Fits.firm_same (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) {s : Shape} {x : Blk}
    (firm : Firm m.cells root.shape (place n) s x) {cells : Blk → Nat → List Blk}
    (same : ∀ y i, y.1 < m.next → cells y i = m.cells y i) :
    Firm cells root.shape (place n) s x :=
  firm.keep fun _ _ _ above _ z inside => fits.fixed_same known alive same above z inside

/-- A fixed part on a way through fixed parts loses nothing when the cells of one part of
one block of a value are rewritten, and the part is not fixed or loses nothing. -/
theorem Fits.fixed_write (fits : Fits frame guest origin place tag c m) {b : Blk} {i : Nat}
    {items : List Blk} {tb : Tag} (known_b : tag b = some tb)
    (safe : tb.shape.fixed i = true → ∀ z ∈ m.cells b i, z ∈ items) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) {u : Shape} {y : Blk} {j : Nat}
    (above : Firm m.cells root.shape (place n) u y) (fixed : u.fixed j = true) :
    ∀ z ∈ m.cells y j, z ∈ (m.write b i items).cells y j := by
  intro z inside
  dsimp only [Machine.write]
  by_cases here : y = b ∧ j = i
  · rw [if_yes here]
    obtain ⟨at_b, at_i⟩ := here
    subst at_b
    subst at_i
    by_cases soft : root.frozen = false
    · obtain ⟨ty, known_y, shape_y, _⟩ := fits.firm_tag known alive soft above
      rw [known_b] at known_y
      cases known_y
      exact safe (shape_y ▸ fixed) z inside
    · have frozen : root.frozen = true := by simpa using soft
      rcases fits.firm_kind known frozen above with framed | ⟨ty, _, _, known_y, shape_y, _⟩
      · exact absurd framed (fits.tops y tb known_b).2.1
      · rw [known_b] at known_y
        cases known_y
        exact safe (shape_y ▸ fixed) z inside
  · rw [if_no here]
    exact inside

/-- The way through fixed parts stays when the cells of one part of one block of a value
are rewritten, and the part is not fixed or loses nothing. -/
theorem Fits.firm_write (fits : Fits frame guest origin place tag c m) {b : Blk} {i : Nat}
    {items : List Blk} {tb : Tag} (known_b : tag b = some tb)
    (safe : tb.shape.fixed i = true → ∀ z ∈ m.cells b i, z ∈ items) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) {s : Shape} {x : Blk}
    (firm : Firm m.cells root.shape (place n) s x) :
    Firm (m.write b i items).cells root.shape (place n) s x :=
  firm.keep fun _ _ _ above fixed z inside =>
    fits.fixed_write known_b safe known alive above fixed z inside

/-- The registers held for firm stay so after an act that keeps what they say, their values
and the ways through fixed parts from their roots. -/
theorem Fits.firms_after (fits : Fits frame guest origin place tag c m) {place' : Nat → Blk}
    {c' : Check} {m' : Machine}
    (keeps : ∀ r tops s, c'.firm r = true →
      (c'.seen r = .item tops s ∨ c'.seen r = .loose tops s) →
      c.firm r = true ∧ c.seen r = c'.seen r ∧ m'.reg r = m.reg r ∧
        ∀ t ∈ tops, ∀ root', c'.root t = some root' → root'.alive = true →
          ∃ root, c.root t = some root ∧ root.alive = true ∧ root.shape = root'.shape ∧
            place' t = place t ∧
            ∀ x, Firm m.cells root.shape (place t) s x → Firm m'.cells root.shape (place t) s x) :
    ∀ r tops s x, c'.firm r = true →
      (c'.seen r = .item tops s ∨ c'.seen r = .loose tops s) → m'.reg r = .ptr x →
      (∀ t ∈ tops, c'.Live t) →
      ∃ t ∈ tops, ∃ root, c'.root t = some root ∧ Firm m'.cells root.shape (place' t) s x := by
  intro r tops s x firm seen value live
  obtain ⟨was, same_seen, same_value, each⟩ := keeps r tops s firm seen
  have live_was : ∀ t ∈ tops, c.Live t := by
    intro t among
    obtain ⟨root', found', alive'⟩ := live t among
    obtain ⟨root, found, alive, _⟩ := each t among root' found' alive'
    exact ⟨root, found, alive⟩
  obtain ⟨t, among, root, found, way⟩ :=
    fits.firms r tops s x was (same_seen ▸ seen) (same_value ▸ value) live_was
  obtain ⟨root', found', alive'⟩ := live t among
  obtain ⟨root2, found2, _, shape, here, ways⟩ := each t among root' found' alive'
  rw [found] at found2
  cases found2
  refine ⟨t, among, root', found', ?_⟩
  rw [← shape, here]
  exact ways x way

/-- A fixed part on a way through fixed parts keeps its cells when the cells of the old
blocks stay, but those of one part of one block of a value, and that part is not fixed. -/
theorem Fits.fixed_moved (fits : Fits frame guest origin place tag c m) {b : Blk} {i : Nat}
    {tb : Tag} (known_b : tag b = some tb) (loose : tb.shape.fixed i = false)
    {cells : Blk → Nat → List Blk}
    (same : ∀ y j, y.1 < m.next → ¬(y = b ∧ j = i) → cells y j = m.cells y j) {n : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true) {u : Shape}
    {y : Blk} {j : Nat} (above : Firm m.cells root.shape (place n) u y)
    (fixed : u.fixed j = true) : ∀ z ∈ m.cells y j, z ∈ cells y j := by
  intro z inside
  by_cases here : y = b ∧ j = i
  · exfalso
    obtain ⟨at_b, at_i⟩ := here
    subst at_b
    subst at_i
    by_cases soft : root.frozen = false
    · obtain ⟨ty, known_y, shape_y, _⟩ := fits.firm_tag known alive soft above
      rw [known_b] at known_y
      cases known_y
      rw [shape_y, fixed] at loose
      cases loose
    · have frozen : root.frozen = true := by simpa using soft
      rcases fits.firm_kind known frozen above with framed | ⟨ty, _, _, known_y, shape_y, _⟩
      · exact (fits.tops y tb known_b).2.1 framed
      · rw [known_b] at known_y
        cases known_y
        rw [shape_y, fixed] at loose
        cases loose
  · rw [same y j (fits.firm_low known alive above) here]
    exact inside

/-- The way through fixed parts stays when the cells of the old blocks stay, but those of
one part of one block of a value, and that part is not fixed. -/
theorem Fits.firm_moved (fits : Fits frame guest origin place tag c m) {b : Blk} {i : Nat}
    {tb : Tag} (known_b : tag b = some tb) (loose : tb.shape.fixed i = false)
    {cells : Blk → Nat → List Blk}
    (same : ∀ y j, y.1 < m.next → ¬(y = b ∧ j = i) → cells y j = m.cells y j) {n : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true) {s : Shape}
    {x : Blk} (firm : Firm m.cells root.shape (place n) s x) :
    Firm cells root.shape (place n) s x :=
  firm.keep fun _ _ _ above fixed z inside =>
    fits.fixed_moved known_b loose same known alive above fixed z inside

/-- A fixed part on a way through fixed parts from one root keeps its cells when only the
cells of one part of a block of another value change. When the root may only be read, its
block may sit inside a value the function was lent: then the part that changes is not
fixed, or the value it is in is the function's own. -/
theorem Fits.fixed_other (fits : Fits frame guest origin place tag c m) {b : Blk} {i : Nat}
    {tb : Tag} (known_b : tag b = some tb) {cells : Blk → Nat → List Blk}
    (same : ∀ y j, y.1 < m.next → ¬(y = b ∧ j = i) → cells y j = m.cells y j) {n : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (apart : tb.top ≠ place n)
    (loose : root.frozen = true → tb.shape.fixed i = false ∨
      ∀ k rk, c.root k = some rk → place k = tb.top → rk.lent = false)
    {u : Shape} {y : Blk} {j : Nat} (above : Firm m.cells root.shape (place n) u y)
    (fixed : u.fixed j = true) : ∀ z ∈ m.cells y j, z ∈ cells y j := by
  intro z inside
  by_cases here : y = b ∧ j = i
  · exfalso
    obtain ⟨at_b, at_i⟩ := here
    subst at_b
    subst at_i
    by_cases soft : root.frozen = false
    · obtain ⟨ty, known_y, _, top_y⟩ := fits.firm_tag known alive soft above
      rw [known_b] at known_y
      cases known_y
      exact apart top_y
    · have frozen : root.frozen = true := by simpa using soft
      rcases fits.firm_kind known frozen above with
        framed | ⟨ty, k, rk, known_y, shape_y, _, _, found_k, _, _, lent_k, here_k⟩
      · exact (fits.tops y tb known_b).2.1 framed
      · rw [known_b] at known_y
        cases known_y
        rcases loose frozen with free | mine
        · rw [shape_y, fixed] at free
          cases free
        · rw [mine k rk found_k here_k] at lent_k
          cases lent_k
  · rw [same y j (fits.firm_low known alive above) here]
    exact inside

/-- The way through fixed parts from one root stays when only the cells of one part of a
block of another value change. -/
theorem Fits.firm_other (fits : Fits frame guest origin place tag c m) {b : Blk} {i : Nat}
    {tb : Tag} (known_b : tag b = some tb) {cells : Blk → Nat → List Blk}
    (same : ∀ y j, y.1 < m.next → ¬(y = b ∧ j = i) → cells y j = m.cells y j) {n : Nat}
    {root : Root} (known : c.root n = some root) (alive : root.alive = true)
    (apart : tb.top ≠ place n)
    (loose : root.frozen = true → tb.shape.fixed i = false ∨
      ∀ k rk, c.root k = some rk → place k = tb.top → rk.lent = false)
    {s : Shape} {x : Blk} (firm : Firm m.cells root.shape (place n) s x) :
    Firm cells root.shape (place n) s x :=
  firm.keep fun _ _ _ above fixed z inside =>
    fits.fixed_other known_b same known alive apart loose above fixed z inside

theorem Shape.partIn_holds : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.partIn i = some (.own u) → s.holds u = true
  | .leaf, _, _, part => by simp [Shape.partIn] at part
  | .knot _ _, _, _, part => by simp [Shape.partIn] at part
  | .var _, _, _, part => by simp [Shape.partIn] at part
  | .own item rest, 0, u, part => by
    have same : item = u := by simpa [Shape.partIn] using part
    simp [Shape.holds, same]
  | .look item rest, 0, u, part => by simp [Shape.partIn] at part
  | .own item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.holds, Shape.partIn_holds deeper]
  | .look item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.holds, Shape.partIn_holds deeper]
  | .fix item rest, 0, u, part => by
    have same : item = u := by simpa [Shape.partIn] using part
    simp [Shape.holds, same]
  | .pick item rest, 0, u, part => by
    have same : item = u := by simpa [Shape.partIn] using part
    simp [Shape.holds, same]
  | .fix item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.holds, Shape.partIn_holds deeper]
  | .pick item rest, i + 1, u, part => by
    have deeper : rest.partIn i = some (.own u) := by simpa [Shape.partIn] using part
    simp [Shape.holds, Shape.partIn_holds deeper]

theorem Shape.part_holds : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.part i = some (.own u) → s.holds u = true
  | .knot _ _, _, _, _ => rfl
  | .leaf, _, _, part => Shape.partIn_holds part
  | .own _ _, _, _, part => Shape.partIn_holds part
  | .look _ _, _, _, part => Shape.partIn_holds part
  | .fix _ _, _, _, part => Shape.partIn_holds part
  | .pick _ _, _, _, part => Shape.partIn_holds part
  | .var _, _, _, part => Shape.partIn_holds part

theorem Shape.holds_part : ∀ {s t : Shape} {i : Nat} {u : Shape}, s.holds t = true →
    t.part i = some (.own u) → s.holds u = true
  | .leaf, _, _, _, inside, _ => by simp [Shape.holds] at inside
  | .var _, _, _, _, inside, _ => by simp [Shape.holds] at inside
  | .knot _ _, _, _, _, _, _ => rfl
  | .own item rest, t, i, u, inside, part => by
    simp only [Shape.holds, Bool.or_eq_true, beq_iff_eq] at inside
    rcases inside with (same | deeper) | later
    · subst same
      simp [Shape.holds, Shape.part_holds part]
    · simp [Shape.holds, Shape.holds_part deeper part]
    · simp [Shape.holds, Shape.holds_part later part]
  | .look item rest, t, i, u, inside, part => by
    have later : rest.holds t = true := by simpa [Shape.holds] using inside
    simp [Shape.holds, Shape.holds_part later part]
  | .fix item rest, t, i, u, inside, part => by
    simp only [Shape.holds, Bool.or_eq_true, beq_iff_eq] at inside
    rcases inside with (same | deeper) | later
    · subst same
      simp [Shape.holds, Shape.part_holds part]
    · simp [Shape.holds, Shape.holds_part deeper part]
    · simp [Shape.holds, Shape.holds_part later part]
  | .pick item rest, t, i, u, inside, part => by
    simp only [Shape.holds, Bool.or_eq_true, beq_iff_eq] at inside
    rcases inside with (same | deeper) | later
    · subst same
      simp [Shape.holds, Shape.part_holds part]
    · simp [Shape.holds, Shape.holds_part deeper part]
    · simp [Shape.holds, Shape.holds_part later part]

/-- What is under a value is the value itself, or is of a shape the shape of the value
holds deeper. -/
theorem under_holds {cells : Blk → Nat → List Blk} {s u : Shape} {b x : Blk}
    (under : Under cells s b u x) : (u = s ∧ x = b) ∨ s.holds u = true := by
  induction under with
  | self => exact Or.inl ⟨rfl, rfl⟩
  | down above part inside ih =>
    rcases ih with ⟨same, _⟩ | deeper
    · subst same
      exact Or.inr (Shape.part_holds part)
    · exact Or.inr (Shape.holds_part deeper part)

end Tz.Ledger
