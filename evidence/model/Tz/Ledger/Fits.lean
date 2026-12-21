import Tz.Ledger.Check

/-!
What it means that the check describes the machine: the facts that hold between the two
after every act the check lets pass.
-/

namespace Tz.Ledger

theorem if_yes {α : Type} {p : Prop} [Decidable p] {a b : α} (yes : p) :
    (if p then a else b) = a := by
  simp [yes]

theorem if_no {α : Type} {p : Prop} [Decidable p] {a b : α} (no : ¬p) :
    (if p then a else b) = b := by
  simp [no]

theorem mem_newKids {n count : Nat} {x : Blk} :
    x ∈ newKids n count ↔ x.1 = n ∧ 0 < x.2 ∧ x.2 ≤ count := by
  induction count with
  | zero =>
    simp only [newKids, List.not_mem_nil, false_iff]
    intro ⟨_, low, high⟩
    omega
  | succ k ih =>
    simp only [newKids, List.mem_cons, ih]
    constructor
    · intro either
      cases either with
      | inl same => subst same; exact ⟨rfl, Nat.succ_pos k, Nat.le_refl _⟩
      | inr old => exact ⟨old.1, old.2.1, Nat.le_succ_of_le old.2.2⟩
    · intro ⟨first, low, high⟩
      by_cases last : x.2 = k + 1
      · exact Or.inl (Prod.ext first last)
      · exact Or.inr ⟨first, low, by omega⟩

theorem nodup_newKids (n : Nat) : ∀ count, (newKids n count).Nodup
  | 0 => List.nodup_nil
  | count + 1 => by
    simp only [newKids, List.nodup_cons]
    refine ⟨?_, nodup_newKids n count⟩
    intro inside
    exact Nat.not_succ_le_self count (mem_newKids.mp inside).2.2

def Check.Live (c : Check) (n : Nat) : Prop :=
  ∃ root, c.root n = some root ∧ root.alive = true

/-- What the proof knows of a block that is a part of a value: of which root, of what shape
and how deep. The machine does not hold this. -/
structure Tag where
  top : Blk
  shape : Shape
  level : Nat

/-- The block `y` of the shape `t` is a part of the value whose block is `b` and whose
shape is `s`: `b` itself, or what a cell of an owning part of such a block points at. -/
inductive Under (cells : Blk → Nat → List Blk) (s : Shape) (b : Blk) : Shape → Blk → Prop
  | self : Under cells s b s b
  | down {t u : Shape} {x y : Blk} {i : Nat} : Under cells s b t x →
      t.part i = some (.own u) → y ∈ cells x i → Under cells s b u y

/-- The block is of this shape and is a part of the value of one of the roots, as long as
all of them are alive. -/
def Inside (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check) (tops : List Nat)
    (shape : Shape) (x : Blk) : Prop :=
  (∀ t ∈ tops, c.Live t) →
    ∃ tg, tag x = some tg ∧ tg.shape = shape ∧ ∃ t ∈ tops, tg.top = place t

/-- What the check says of a register is true of the value in it. `place` says which block
of the machine a root of the check is, `tag` what part of which value a block is. -/
def Agrees (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check) : Seen → Val → Prop
  | .null, v => v = .null
  | .plain, v => v = .plain
  | .root n, v => n < c.next ∧ v = .ptr (place n)
  | .item tops s, v => (∀ t ∈ tops, t < c.next) ∧ ∃ x, v = .ptr x ∧ Inside place tag c tops s x
  | .loose tops s, v =>
    (∀ t ∈ tops, t < c.next) ∧ (v = .null ∨ ∃ x, v = .ptr x ∧ Inside place tag c tops s x)
  | .gone, _ => True

/-- The check describes the machine, when its roots are the blocks `place` names and the
blocks are the parts of values `tag` says.

`frame` are the blocks of somebody else, which the function never touches. `guest` are the
blocks the function was lent: of each it says what shape its value has and whether it may
only be read. `origin` says which block the value of each parameter is. -/
structure Fits (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool))
    (origin : Nat → Option Blk) (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
    (m : Machine) : Prop where
  unseen : ∀ n, c.next ≤ n → c.root n = none
  fresh : ∀ x : Blk, m.next ≤ x.1 → m.alive x = false
  far : ∀ x i y, y ∈ m.cells x i → y.1 < m.next
  low : ∀ n root, c.root n = some root → (place n).1 < m.next
  /-- Two roots are two blocks. -/
  one : ∀ n k rn rk, c.root n = some rn → c.root k = some rk → place n = place k → n = k
  regs : ∀ r, Agrees place tag c (c.seen r) (m.reg r)
  alive : ∀ n root, c.root n = some root → m.alive (place n) = root.alive
  /-- An alive root is the top of its value. -/
  roots : ∀ n root, c.root n = some root → root.alive = true →
    tag (place n) = some ⟨place n, root.shape, 0⟩
  /-- A part of a value is alive, is not of the frame, and its value has an alive root. -/
  tops : ∀ x t, tag x = some t → m.alive x = true ∧ ¬frame x ∧ (t.level = 0 → x = t.top) ∧
    ∃ n, c.Live n ∧ place n = t.top
  /-- What a cell of an owning part points at is a part of the same value, one deeper, and
  no two cells of the part point at one block. -/
  down : ∀ x t i s, tag x = some t → t.shape.part i = some (.own s) →
    (m.cells x i).Nodup ∧ ∀ y ∈ m.cells x i, tag y = some ⟨t.top, s, t.level + 1⟩
  /-- Only one owning part of one block points at a block. -/
  sole : ∀ x x' t t' i i' s s' y, tag x = some t → tag x' = some t' →
    t.shape.part i = some (.own s) → t'.shape.part i' = some (.own s') →
    y ∈ m.cells x i → y ∈ m.cells x' i' → x = x' ∧ i = i'
  /-- A part of a value that is not its top is pointed at by an owning part one higher. -/
  up : ∀ y t, tag y = some t → t.level ≠ 0 →
    ∃ x tx i, tag x = some tx ∧ tx.top = t.top ∧ tx.level + 1 = t.level ∧
      tx.shape.part i = some (.own t.shape) ∧ y ∈ m.cells x i
  /-- Every alive block that is not of the frame is a part of a value. -/
  owned : ∀ x, m.alive x = true → ¬frame x → ∃ t, tag x = some t
  srcs : ∀ n root, c.root n = some root → ∀ s ∈ root.srcs, s < c.next
  /-- What a cell of a looking part points at is a part of a value the root looks into. It
  is so while those roots are alive and were not changed. -/
  looks : ∀ x t i s n root, tag x = some t → t.shape.part i = some (.look s) →
    c.root n = some root → place n = t.top → root.stale = false →
    ∀ y ∈ m.cells x i, Inside place tag c root.srcs s y
  /-- A part of a value has room for the parts its shape names. -/
  sized : ∀ x t, tag x = some t → t.shape.width ≤ m.size x
  /-- A part the check holds for empty has no cells. -/
  empties : ∀ n root, c.root n = some root → root.alive = true →
    ∀ i ∈ root.empty, m.cells (place n) i = []
  /-- The frame is old. -/
  outside : ∀ x, frame x → x.1 < m.next
  /-- A root that is lent is one of the blocks the function was lent. -/
  lents : ∀ n root, c.root n = some root → root.lent = true →
    ∃ form, guest (place n) = some form
  /-- What the function was lent is an alive root for as long as the function runs. -/
  guests : ∀ x shape frozen, guest x = some (shape, frozen) →
    ∃ n root, c.root n = some root ∧ place n = x ∧ root.alive = true ∧ root.lent = true ∧
      root.shape = shape ∧ root.frozen = frozen
  /-- A root that is the value of a parameter is the block that was passed for it. -/
  named : ∀ n root i, c.root n = some root → root.param = some i →
    origin i = some (place n)

/-- What the function may not change stays as it was: the frame, the aliveness of what it
was lent, and the whole value of what it may only read. -/
structure Kept (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool))
    (m after : Machine) : Prop where
  next : m.next ≤ after.next
  alive : ∀ x, (frame x ∨ ∃ form, guest x = some form) → after.alive x = m.alive x
  cells : ∀ x, frame x → after.cells x = m.cells x
  /-- No old block gets another size. -/
  sizes : ∀ x, x.1 < m.next → after.size x = m.size x
  still : ∀ g s, guest g = some (s, true) → ∀ t y, Under m.cells s g t y →
    after.cells y = m.cells y ∧ after.alive y = m.alive y

/-- Where the cells of the parts of a value are the same, the parts are the same. -/
theorem Under.same {cells other : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (under : Under cells s b t y)
    (same : ∀ u x, Under cells s b u x → other x = cells x) : Under other s b t y := by
  induction under with
  | self => exact .self
  | down above part inside ih =>
    refine .down ih part ?_
    rw [same _ _ above]
    exact inside

theorem Kept.same (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool)) (m : Machine) :
    Kept frame guest m m :=
  ⟨Nat.le_refl _, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
    fun _ _ _ _ _ _ => ⟨rfl, rfl⟩⟩

theorem Kept.then {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
    {m middle after : Machine} (first : Kept frame guest m middle)
    (second : Kept frame guest middle after) : Kept frame guest m after where
  next := Nat.le_trans first.next second.next
  alive := fun x quiet => (second.alive x quiet).trans (first.alive x quiet)
  cells := fun x quiet => (second.cells x quiet).trans (first.cells x quiet)
  sizes := fun x low =>
    (second.sizes x (Nat.lt_of_lt_of_le low first.next)).trans (first.sizes x low)
  still := fun g s lent t y under => by
    have moved : Under middle.cells s g t y :=
      under.same fun u x above => (first.still g s lent u x above).1
    have one := first.still g s lent t y under
    have two := second.still g s lent t y moved
    exact ⟨two.1.trans one.1, two.2.trans one.2⟩

/-- A value seen from one of its parts: what is under the part is under the value. -/
theorem Under.trans {cells : Blk → Nat → List Blk} {s t u : Shape} {b x y : Blk}
    (first : Under cells s b t x) (second : Under cells t x u y) : Under cells s b u y := by
  induction second with
  | self => exact first
  | down _ part inside ih => exact .down ih part inside

/-- What is under a value is the value itself or is under what one of its owning parts
points at. -/
theorem under_iff {cells : Blk → Nat → List Blk} {s t : Shape} {b y : Blk} :
    Under cells s b t y ↔ (t = s ∧ y = b) ∨
      ∃ i u k, s.part i = some (.own u) ∧ k ∈ cells b i ∧ Under cells u k t y := by
  constructor
  · intro under
    induction under with
    | self => exact Or.inl ⟨rfl, rfl⟩
    | down above part inside ih =>
      rcases ih with ⟨same, here⟩ | ⟨i, u, k, first, among, below⟩
      · subst same
        subst here
        exact Or.inr ⟨_, _, _, part, inside, .self⟩
      · exact Or.inr ⟨i, u, k, first, among, .down below part inside⟩
  · intro either
    rcases either with ⟨same, here⟩ | ⟨i, u, k, first, among, below⟩
    · subst same
      subst here
      exact .self
    · exact Under.trans (.down .self first among) below

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)} {origin : Nat → Option Blk}

theorem Shape.part_lt : ∀ {s : Shape} {i : Nat} {p : Part}, s.part i = some p →
    i < s.width
  | .leaf, _, _, part => by simp [Shape.part] at part
  | .own _ rest, 0, _, _ => Nat.succ_pos _
  | .look _ rest, 0, _, _ => Nat.succ_pos _
  | .own _ rest, i + 1, p, part => by
    have deeper : rest.part i = some p := by simpa [Shape.part] using part
    exact Nat.succ_lt_succ (Shape.part_lt deeper)
  | .look _ rest, i + 1, p, part => by
    have deeper : rest.part i = some p := by simpa [Shape.part] using part
    exact Nat.succ_lt_succ (Shape.part_lt deeper)

/-- The part of the facts that speaks of the cells alone. -/
structure Forest (tag : Blk → Option Tag) (cells : Blk → Nat → List Blk)
    (size : Blk → Nat) : Prop where
  sized : ∀ x t, tag x = some t → t.shape.width ≤ size x
  down : ∀ x t i s, tag x = some t → t.shape.part i = some (.own s) →
    (cells x i).Nodup ∧ ∀ y ∈ cells x i, tag y = some ⟨t.top, s, t.level + 1⟩
  sole : ∀ x x' t t' i i' s s' y, tag x = some t → tag x' = some t' →
    t.shape.part i = some (.own s) → t'.shape.part i' = some (.own s') →
    y ∈ cells x i → y ∈ cells x' i' → x = x' ∧ i = i'

theorem Fits.forest {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    (fits : Fits frame guest origin place tag c m) : Forest tag m.cells m.size :=
  ⟨fits.sized, fits.down, fits.sole⟩

/-- What is under a part of a value is a part of the same value, of the shape the walk
says, and deeper unless it is the part itself. -/
theorem Forest.under {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) {g y : Blk} {tg : Tag} {t : Shape} (known : tag g = some tg)
    (under : Under cells tg.shape g t y) :
    ∃ ty, tag y = some ty ∧ ty.shape = t ∧ ty.top = tg.top ∧ tg.level ≤ ty.level ∧
      (ty.level = tg.level → y = g) := by
  induction under with
  | self => exact ⟨tg, known, rfl, rfl, Nat.le_refl _, fun _ => rfl⟩
  | down above part inside ih =>
    obtain ⟨tx, known_x, shape_x, top_x, deeper, _⟩ := ih
    have kid := (forest.down _ tx _ _ known_x (shape_x ▸ part)).2 _ inside
    refine ⟨_, kid, rfl, top_x, Nat.le_succ_of_le deeper, ?_⟩
    intro level
    have : tx.level + 1 = tg.level := level
    omega

/-- Two parts of a value at one depth with a common part under them are one part. -/
theorem Forest.under_one {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) {a b z : Blk} {ta tb : Tag} {t : Shape}
    (known_a : tag a = some ta) (known_b : tag b = some tb) (level : ta.level = tb.level)
    (first : Under cells ta.shape a t z) :
    ∀ {t' : Shape}, Under cells tb.shape b t' z → a = b := by
  induction first with
  | self =>
    intro t' second
    obtain ⟨tz, known_z, _, _, _, here⟩ := forest.under known_b second
    rw [known_a] at known_z
    cases known_z
    exact here level
  | down above part inside ih =>
    intro t' second
    obtain ⟨tx, known_x, shape_x, _, deeper, _⟩ := forest.under known_a above
    have kid := (forest.down _ tx _ _ known_x (shape_x ▸ part)).2 _ inside
    cases second with
    | self =>
      rw [known_b] at kid
      cases kid
      dsimp only at level
      omega
    | down above' part' inside' =>
      obtain ⟨tx', known_x', shape_x', _⟩ := forest.under known_b above'
      have same := (forest.sole _ _ tx tx' _ _ _ _ _ known_x known_x' (shape_x ▸ part)
        (shape_x' ▸ part') inside inside').1
      subst same
      exact ih above'

/-- What the owning parts of a block own, from the part `i` on, when `s` is the shape of
those parts. -/
def Sub (cells : Blk → Nat → List Blk) (s : Shape) (i : Nat) (b z : Blk) : Prop :=
  ∃ j u k t, s.part j = some (.own u) ∧ k ∈ cells b (i + j) ∧ Under cells u k t z

theorem sub_leaf {cells : Blk → Nat → List Blk} {i : Nat} {b z : Blk} :
    ¬Sub cells .leaf i b z := by
  intro ⟨j, u, k, t, part, _⟩
  simp [Shape.part] at part

theorem sub_own {cells : Blk → Nat → List Blk} {item rest : Shape} {i : Nat} {b z : Blk} :
    Sub cells (.own item rest) i b z ↔
      (∃ k ∈ cells b i, ∃ t, Under cells item k t z) ∨ Sub cells rest (i + 1) b z := by
  constructor
  · intro ⟨j, u, k, t, part, among, under⟩
    cases j with
    | zero =>
      simp only [Shape.part, Option.some.injEq, Part.own.injEq] at part
      subst part
      exact Or.inl ⟨k, by simpa using among, t, under⟩
    | succ j =>
      refine Or.inr ⟨j, u, k, t, by simpa [Shape.part] using part, ?_, under⟩
      have same : i + (j + 1) = i + 1 + j := by omega
      rw [← same]
      exact among
  · intro either
    rcases either with ⟨k, among, t, under⟩ | ⟨j, u, k, t, part, among, under⟩
    · exact ⟨0, item, k, t, rfl, by simpa using among, under⟩
    · refine ⟨j + 1, u, k, t, by simpa [Shape.part] using part, ?_, under⟩
      have same : i + (j + 1) = i + 1 + j := by omega
      rw [same]
      exact among

theorem sub_look {cells : Blk → Nat → List Blk} {item rest : Shape} {i : Nat} {b z : Blk} :
    Sub cells (.look item rest) i b z ↔ Sub cells rest (i + 1) b z := by
  constructor
  · intro ⟨j, u, k, t, part, among, under⟩
    cases j with
    | zero => simp [Shape.part] at part
    | succ j =>
      refine ⟨j, u, k, t, by simpa [Shape.part] using part, ?_, under⟩
      have same : i + (j + 1) = i + 1 + j := by omega
      rw [← same]
      exact among
  · intro ⟨j, u, k, t, part, among, under⟩
    refine ⟨j + 1, u, k, t, by simpa [Shape.part] using part, ?_, under⟩
    have same : i + (j + 1) = i + 1 + j := by omega
    rw [same]
    exact among

/-- What is under a block is the block or what its owning parts own. -/
theorem under_some {cells : Blk → Nat → List Blk} {u : Shape} {k z : Blk} :
    (∃ t, Under cells u k t z) ↔ z = k ∨ Sub cells u 0 k z := by
  constructor
  · intro ⟨t, under⟩
    rcases under_iff.mp under with ⟨_, here⟩ | ⟨i, v, kid, part, among, below⟩
    · exact Or.inl here
    · exact Or.inr ⟨i, v, kid, t, part, by simpa using among, below⟩
  · intro either
    rcases either with here | ⟨i, v, kid, t, part, among, below⟩
    · subst here
      exact ⟨u, .self⟩
    · exact ⟨t, under_iff.mpr (Or.inr ⟨i, v, kid, part, by simpa using among, below⟩)⟩

/-- Freeing the blocks of a list, each with all it owns, frees just what is under them:
when they are parts of values at one depth, all different, and all of it is alive. -/
theorem free_all_of {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) (u : Shape) (depth : Nat)
    (parts : ∀ b tb alive, tag b = some tb → tb.shape = u →
      (∀ z, Sub cells u 0 b z → alive z = true) →
      ∃ after, freeParts cells size u 0 b alive = some after ∧
        ∀ z, after z = true ↔ alive z = true ∧ ¬Sub cells u 0 b z) :
    ∀ (blocks : List Blk) (alive : Blk → Bool), blocks.Nodup →
      (∀ k ∈ blocks, ∃ tk, tag k = some tk ∧ tk.shape = u ∧ tk.level = depth) →
      (∀ k ∈ blocks, ∀ t z, Under cells u k t z → alive z = true) →
      ∃ after, freeAll (freeParts cells size u 0) blocks alive = some after ∧
        ∀ z, after z = true ↔ alive z = true ∧ ¬∃ k ∈ blocks, ∃ t, Under cells u k t z
  | [], alive, _, _, _ => ⟨alive, rfl, fun z => by simp⟩
  | k :: rest, alive, nodup, tagged, living => by
    obtain ⟨tk, known_k, shape_k, level_k⟩ := tagged k (by simp)
    have here : alive k = true := living k (by simp) u k .self
    have below : ∀ z, Sub cells u 0 k z → alive z = true := by
      intro z sub
      obtain ⟨t, under⟩ := under_some.mpr (Or.inr sub)
      exact living k (by simp) t z under
    obtain ⟨first, freed, first_is⟩ := parts k tk alive known_k shape_k below
    have parts_nodup := List.nodup_cons.mp nodup
    have second_is : ∀ z, (z != k && first z) = true ↔
        alive z = true ∧ ¬∃ t, Under cells u k t z := by
      intro z
      rw [under_some, Bool.and_eq_true, first_is z]
      constructor
      · intro ⟨other, was, not_sub⟩
        refine ⟨was, ?_⟩
        rintro (same | sub)
        · simp [same] at other
        · exact not_sub sub
      · intro ⟨was, neither⟩
        refine ⟨?_, was, fun sub => neither (Or.inr sub)⟩
        have differ : z ≠ k := fun same => neither (Or.inl same)
        simp [differ]
    have rest_living : ∀ k' ∈ rest, ∀ t z, Under cells u k' t z →
        (z != k && first z) = true := by
      intro k' among t z under
      refine (second_is z).mpr ⟨living k' (by simp [among]) t z under, ?_⟩
      intro ⟨t', under'⟩
      obtain ⟨tk', known_k', shape_k', level_k'⟩ := tagged k' (by simp [among])
      have same : k = k' :=
        forest.under_one known_k known_k' (level_k.trans level_k'.symm) (shape_k ▸ under')
          (shape_k' ▸ under)
      exact parts_nodup.1 (same ▸ among)
    obtain ⟨after, done, after_is⟩ := free_all_of forest u depth parts rest
      (fun z => z != k && first z) parts_nodup.2
      (fun k' among => tagged k' (by simp [among])) rest_living
    refine ⟨after, ?_, ?_⟩
    · simp only [freeAll, here, ite_true, freed, Option.bind]
      exact done
    · intro z
      rw [after_is z, second_is z]
      constructor
      · intro ⟨⟨was, not_first⟩, not_rest⟩
        refine ⟨was, ?_⟩
        rintro ⟨k', among, found⟩
        rcases List.mem_cons.mp among with same | later
        · exact not_first (same ▸ found)
        · exact not_rest ⟨k', later, found⟩
      · intro ⟨was, absent⟩
        exact ⟨⟨was, fun found => absent ⟨k, by simp, found⟩⟩,
          fun ⟨k', among, found⟩ => absent ⟨k', by simp [among], found⟩⟩

/-- Freeing what the parts of a block own frees just that: when the block is a part of a
value and all it owns is alive. -/
theorem free_parts {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) :
    ∀ (s : Shape) (i : Nat) (b : Blk) (tb : Tag) (alive : Blk → Bool), tag b = some tb →
      (∀ j, s.part j = tb.shape.part (i + j)) →
      (∀ z, Sub cells s i b z → alive z = true) →
      ∃ after, freeParts cells size s i b alive = some after ∧
        ∀ z, after z = true ↔ alive z = true ∧ ¬Sub cells s i b z
  | .leaf, i, b, tb, alive, _, _, _ =>
    ⟨alive, rfl, fun z => ⟨fun was => ⟨was, sub_leaf⟩, fun both => both.1⟩⟩
  | .look item rest, i, b, tb, alive, known, fitting, living => by
    have fitting_rest : ∀ j, rest.part j = tb.shape.part (i + 1 + j) := by
      intro j
      have one := fitting (j + 1)
      have same : i + (j + 1) = i + 1 + j := by omega
      rw [same] at one
      simpa [Shape.part] using one
    obtain ⟨after, done, after_is⟩ := free_parts forest rest (i + 1) b tb alive known
      fitting_rest (fun z sub => living z (sub_look.mpr sub))
    refine ⟨after, by simpa [freeParts] using done, ?_⟩
    intro z
    rw [after_is z, sub_look]
  | .own item rest, i, b, tb, alive, known, fitting, living => by
    have fitting_rest : ∀ j, rest.part j = tb.shape.part (i + 1 + j) := by
      intro j
      have one := fitting (j + 1)
      have same : i + (j + 1) = i + 1 + j := by omega
      rw [same] at one
      simpa [Shape.part] using one
    have part_here : tb.shape.part i = some (.own item) := by
      have one := fitting 0
      simpa [Shape.part] using one.symm
    obtain ⟨nodup, kids⟩ := forest.down b tb i item known part_here
    have inner : ∀ k tk live, tag k = some tk → tk.shape = item →
        (∀ z, Sub cells item 0 k z → live z = true) →
        ∃ after, freeParts cells size item 0 k live = some after ∧
          ∀ z, after z = true ↔ live z = true ∧ ¬Sub cells item 0 k z := by
      intro k tk live known_k shape_k below
      exact free_parts forest item 0 k tk live known_k
        (fun j => by rw [shape_k, Nat.zero_add]) below
    obtain ⟨first, freed, first_is⟩ := free_all_of forest item (tb.level + 1) inner
      (cells b i) alive nodup (fun k among => ⟨_, kids k among, rfl, rfl⟩)
      (fun k among t z under => living z (sub_own.mpr (Or.inl ⟨k, among, t, under⟩)))
    have rest_living : ∀ z, Sub cells rest (i + 1) b z → first z = true := by
      intro z sub
      refine (first_is z).mpr ⟨living z (sub_own.mpr (Or.inr sub)), ?_⟩
      intro ⟨k, among, t, under⟩
      obtain ⟨j, v, k', t', part', among', under'⟩ := sub
      have part_there : tb.shape.part (i + 1 + j) = some (.own v) :=
        (fitting_rest j).symm.trans part'
      have known_k := kids k among
      have known_k' := (forest.down b tb (i + 1 + j) v known part_there).2 k' among'
      have same : k = k' := forest.under_one known_k known_k' rfl under under'
      have index := (forest.sole b b tb tb i (i + 1 + j) item v k known known part_here
        part_there among (same ▸ among')).2
      omega
    obtain ⟨after, done, after_is⟩ := free_parts forest rest (i + 1) b tb first known
      fitting_rest rest_living
    refine ⟨after, ?_, ?_⟩
    · have room : i < size b :=
        Nat.lt_of_lt_of_le (Shape.part_lt part_here) (forest.sized b tb known)
      simp only [freeParts, room, ite_true, freed, Option.bind]
      exact done
    · intro z
      rw [after_is z, first_is z, sub_own]
      constructor
      · intro ⟨⟨was, not_kid⟩, not_rest⟩
        exact ⟨was, fun either => either.elim not_kid not_rest⟩
      · intro ⟨was, neither⟩
        exact ⟨⟨was, fun found => neither (Or.inl found)⟩, fun sub => neither (Or.inr sub)⟩

/-- Freeing a value frees just the blocks under it, when it is a part of a value and all
of it is alive. -/
theorem free_tree {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) {b : Blk} {tb : Tag} (alive : Blk → Bool)
    (known : tag b = some tb)
    (living : ∀ t z, Under cells tb.shape b t z → alive z = true) :
    ∃ after, freeTree cells size tb.shape b alive = some after ∧
      ∀ z, after z = true ↔ alive z = true ∧ ¬∃ t, Under cells tb.shape b t z := by
  have inner : ∀ k tk live, tag k = some tk → tk.shape = tb.shape →
      (∀ z, Sub cells tb.shape 0 k z → live z = true) →
      ∃ after, freeParts cells size tb.shape 0 k live = some after ∧
        ∀ z, after z = true ↔ live z = true ∧ ¬Sub cells tb.shape 0 k z := by
    intro k tk live known_k shape_k below
    exact free_parts forest tb.shape 0 k tk live known_k
      (fun j => by rw [shape_k, Nat.zero_add]) below
  obtain ⟨after, done, after_is⟩ := free_all_of forest tb.shape tb.level inner [b] alive
    (by simp) (fun k among => by
      have here : k = b := by simpa using among
      exact ⟨tb, here ▸ known, rfl, rfl⟩)
    (fun k among t z under => by
      have here : k = b := by simpa using among
      exact living t z (here ▸ under))
  refine ⟨after, done, ?_⟩
  intro z
  rw [after_is z]
  simp

end Tz.Ledger
