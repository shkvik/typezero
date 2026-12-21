import Tz.Ledger.Fits

/-!
What follows at once from the facts between the check and the machine: what a register the
check lets be used points at, and where a part of a value is.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)} {origin : Nat → Option Blk}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

theorem Shape.part_look_has : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.part i = some (.look u) → s.hasLooks = true
  | .leaf, _, _, part => by simp [Shape.part] at part
  | .look _ _, _, _, _ => rfl
  | .own item rest, 0, _, part => by simp [Shape.part] at part
  | .own item rest, i + 1, u, part => by
    have deeper : rest.part i = some (.look u) := by simpa [Shape.part] using part
    simp [Shape.hasLooks, Shape.part_look_has deeper]

theorem Shape.part_own_has : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.part i = some (.own u) → u.hasLooks = true → s.hasLooks = true
  | .leaf, _, _, part, _ => by simp [Shape.part] at part
  | .look _ _, _, _, _, _ => rfl
  | .own item rest, 0, u, part, has => by
    have same : item = u := by simpa [Shape.part] using part
    simp [Shape.hasLooks, same, has]
  | .own item rest, i + 1, u, part, has => by
    have deeper : rest.part i = some (.own u) := by simpa [Shape.part] using part
    simp [Shape.hasLooks, Shape.part_own_has deeper has]

theorem Shape.part_own_owns : ∀ {s : Shape} {i : Nat} {u : Shape},
    s.part i = some (.own u) → s.owns = true
  | .leaf, _, _, part => by simp [Shape.part] at part
  | .own _ _, _, _, _ => rfl
  | .look item rest, 0, _, part => by simp [Shape.part] at part
  | .look item rest, i + 1, u, part => by
    have deeper : rest.part i = some (.own u) := by simpa [Shape.part] using part
    simp [Shape.owns, Shape.part_own_owns deeper]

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
  one := fun _ _ _ _ known => by simp [Check.initial] at known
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
  empties := fun _ _ known => by simp [Check.initial] at known
  outside := fun _ framed => framed.elim
  lents := fun _ _ known => by simp [Check.initial] at known
  guests := fun _ _ _ lent => by simp at lent
  named := fun _ _ _ known => by simp [Check.initial] at known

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

/-- Two known roots with two numbers are two blocks. -/
theorem Fits.other (fits : Fits frame guest origin place tag c m) {j n : Nat} {rj rn : Root}
    (known_j : c.root j = some rj) (known_n : c.root n = some rn) (differ : j ≠ n) :
    place j ≠ place n :=
  fun same => differ (fits.one j n rj rn known_j known_n same)

/-- The root of the value a block is a part of. -/
theorem Fits.top (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) :
    ∃ n root, c.root n = some root ∧ root.alive = true ∧ place n = t.top := by
  obtain ⟨_, _, _, n, ⟨root, found, alive⟩, here⟩ := fits.tops x t known
  exact ⟨n, root, found, alive, here⟩

/-- A root whose block is the top of a value is alive and is the root of that value. -/
theorem Fits.top_is (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) {n : Nat} {root : Root} (found : c.root n = some root)
    (here : place n = t.top) : root.alive = true := by
  obtain ⟨k, other, found_k, alive, there⟩ := fits.top known
  have same := fits.one n k root other found found_k (here.trans there.symm)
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
    have first := fits.roots n root found alive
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

/-- What is under an alive root is a part of its value. -/
theorem Fits.under_root (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) {t : Shape} {y : Blk}
    (under : Under m.cells root.shape (place n) t y) :
    ∃ ty, tag y = some ty ∧ ty.shape = t ∧ ty.top = place n := by
  obtain ⟨ty, known_y, shape, top, _⟩ :=
    fits.forest.under (fits.roots n root known alive) under
  exact ⟨ty, known_y, shape, top⟩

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

/-- What the check lets be read is an alive block that is a part of a value of one of the
roots it names. -/
theorem Fits.node (fits : Fits frame guest origin place tag c m) {r : Nat} {tops : List Nat}
    {s : Shape} (found : c.node r = some (tops, s)) :
    ∃ x tg, m.reg r = .ptr x ∧ m.target r = some x ∧ tag x = some tg ∧ tg.shape = s ∧
      (∃ t ∈ tops, tg.top = place t) ∧ ∀ t ∈ tops, c.Live t := by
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
        refine ⟨place n, _, value, ?_, fits.roots n root known alive, rfl, ⟨n, by simp, rfl⟩, ?_⟩
        · simp [Machine.target, value, fits.alive n root known, alive]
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
      obtain ⟨tg, known, shape_is, top⟩ := inside living
      refine ⟨x, tg, value, ?_, known, shape_is, top, living⟩
      simp [Machine.target, value, (fits.tops x tg known).1]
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

/-- A part of a value is an old block. -/
theorem Fits.tag_low (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) : x.1 < m.next := by
  apply Nat.lt_of_not_le
  intro far
  have dead := fits.fresh x far
  rw [(fits.tops x t known).1] at dead
  cases dead

theorem Inside.mono {place' : Nat → Blk} {tag' : Blk → Option Tag} {c' : Check}
    {tops : List Nat} {shape : Shape} {x : Blk} (inside : Inside place tag c tops shape x)
    (live : ∀ t ∈ tops, c'.Live t → c.Live t)
    (tags : ∀ tg, tag x = some tg → (∃ t ∈ tops, tg.top = place t) →
      ∃ tg', tag' x = some tg' ∧ tg'.shape = tg.shape ∧ ∃ t ∈ tops, tg'.top = place' t) :
    Inside place' tag' c' tops shape x := by
  intro living
  obtain ⟨tg, known, shape_is, top⟩ := inside fun t among => live t among (living t among)
  obtain ⟨tg', known', shape', top'⟩ := tags tg known top
  exact ⟨tg', known', shape'.trans shape_is, top'⟩

theorem Inside.wider {tops bigger : List Nat} {shape : Shape} {x : Blk}
    (inside : Inside place tag c tops shape x) (sub : ∀ t ∈ tops, t ∈ bigger) :
    Inside place tag c bigger shape x := by
  intro living
  obtain ⟨tg, known, shape_is, t, among, top⟩ := inside fun t among => living t (sub t among)
  exact ⟨tg, known, shape_is, t, sub t among, top⟩

theorem Agrees.mono {place' : Nat → Blk} {tag' : Blk → Option Tag} {c' : Check} {s : Seen}
    {v : Val} (agree : Agrees place tag c s v) (next : c.next ≤ c'.next)
    (same : ∀ n, n < c.next → place' n = place n)
    (inside : ∀ tops shape x, (∀ t ∈ tops, t < c.next) → Inside place tag c tops shape x →
      Inside place' tag' c' tops shape x) :
    Agrees place' tag' c' s v := by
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

theorem Agrees.set {s : Seen} {v : Val} (agree : Agrees place tag c s v) (r : Nat) (t : Seen) :
    Agrees place tag (c.set r t) s v := by
  cases s <;> exact agree

/-- Writing a register changes nothing but the register. -/
theorem Fits.set (fits : Fits frame guest origin place tag c m) (r : Nat) {s : Seen} {v : Val}
    (agree : Agrees place tag c s v) :
    Fits frame guest origin place tag (c.set r s) (m.set r v) where
  unseen := fits.unseen
  fresh := fits.fresh
  far := fits.far
  low := fits.low
  one := fits.one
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
  empties := fits.empties
  outside := fits.outside
  lents := fits.lents
  guests := fits.guests
  named := fits.named

/-- What the function may not touch is an old block. -/
theorem Fits.quiet_low (fits : Fits frame guest origin place tag c m) {x : Blk}
    (quiet : frame x ∨ ∃ form, guest x = some form) : x.1 < m.next := by
  rcases quiet with framed | ⟨⟨shape, frozen⟩, lent⟩
  · exact fits.outside x framed
  · obtain ⟨n, root, known, here, _⟩ := fits.guests x shape frozen lent
    rw [← here]
    exact fits.low n root known

/-- What is under a block the function was lent is a part of the value of a lent root. -/
theorem Fits.guest_under (fits : Fits frame guest origin place tag c m) {g : Blk}
    {s : Shape} {frozen : Bool} (lent : guest g = some (s, frozen)) {t : Shape} {y : Blk}
    (under : Under m.cells s g t y) :
    ∃ n root ty, c.root n = some root ∧ place n = g ∧ root.alive = true ∧
      root.lent = true ∧ root.frozen = frozen ∧ tag y = some ty ∧ ty.top = g := by
  obtain ⟨n, root, known, here, alive, is_lent, shape, is_frozen⟩ :=
    fits.guests g s frozen lent
  subst here
  subst shape
  obtain ⟨ty, known_y, _, top⟩ := fits.under_root known alive under
  exact ⟨n, root, ty, known, rfl, alive, is_lent, is_frozen, known_y, top⟩

/-- When the machine changes only the cells of blocks that are parts of the value of a
root the function may change, and frees only parts of values of roots of its own or what a
root it may change owns, what the function may not change is kept. -/
theorem Fits.kept (fits : Fits frame guest origin place tag c m) {after : Machine}
    (next : m.next ≤ after.next)
    (alive : ∀ x, after.alive x ≠ m.alive x → x.1 < m.next →
      ∃ t n root, tag x = some t ∧ c.root n = some root ∧ place n = t.top ∧
        (root.lent = false ∨ (root.frozen = false ∧ t.level ≠ 0)))
    (cells : ∀ x, after.cells x ≠ m.cells x → x.1 < m.next →
      ∃ t n root, tag x = some t ∧ c.root n = some root ∧ place n = t.top ∧
        root.frozen = false)
    (sizes : ∀ x, x.1 < m.next → after.size x = m.size x) :
    Kept frame guest m after where
  next := next
  sizes := sizes
  alive := fun x quiet => by
    apply Classical.byContradiction
    intro differ
    obtain ⟨t, n, root, known, found, here, either⟩ := alive x differ (fits.quiet_low quiet)
    rcases quiet with framed | ⟨⟨shape, frozen⟩, lent⟩
    · exact (fits.tops x t known).2.1 framed
    · obtain ⟨k, other, found_k, there, live, is_lent, _⟩ := fits.guests x shape frozen lent
      have tag_x := fits.roots k other found_k live
      rw [there, known] at tag_x
      cases tag_x
      have same := fits.one n k root other found found_k (here.trans there.symm)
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
  still := fun g s lent t y under => by
    obtain ⟨k, other, ty, found_k, there, live, is_lent, is_frozen, known_y, top⟩ :=
      fits.guest_under lent under
    have low : y.1 < m.next := fits.tag_low known_y
    constructor
    · apply Classical.byContradiction
      intro differ
      obtain ⟨t', n, root, known, found, here, soft⟩ := cells y differ low
      rw [known_y] at known
      cases known
      have same := fits.one n k root other found found_k (here.trans (top.trans there.symm))
      subst same
      rw [found] at found_k
      cases found_k
      rw [soft] at is_frozen
      cases is_frozen
    · apply Classical.byContradiction
      intro differ
      obtain ⟨t', n, root, known, found, here, either⟩ := alive y differ low
      rw [known_y] at known
      cases known
      have same := fits.one n k root other found found_k (here.trans (top.trans there.symm))
      subst same
      rw [found] at found_k
      cases found_k
      rcases either with mine | ⟨soft, _⟩
      · rw [mine] at is_lent
        cases is_lent
      · rw [soft] at is_frozen
        cases is_frozen

end Tz.Ledger
