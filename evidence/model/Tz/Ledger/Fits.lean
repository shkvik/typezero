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

/-- A block of a shape that says it is of one of several classes holds the fields of one of
them: one of the parts that stand for a class holds something. -/
def Shape.Chosen (s : Shape) (held : Nat → List Blk) : Prop :=
  s.choice = true → ∃ i, s.picked i = true ∧ held i ≠ []

/-- A block with no part that stands for a class is as it should be, whatever it holds. -/
theorem Shape.chosen_plain {s : Shape} (plain : s.choice = false) (held : Nat → List Blk) :
    s.Chosen held := by
  intro choice
  rw [plain] at choice
  cases choice

theorem Shape.leaf_plain : Shape.leaf.choice = false := rfl

theorem Shape.list_plain : (Shape.list .leaf).choice = false := rfl

/-- The block `y` of the shape `t` is a part of the value whose block is `b` and whose
shape is `s`: `b` itself, or what a cell of an owning part of such a block points at. -/
inductive Under (cells : Blk → Nat → List Blk) (s : Shape) (b : Blk) : Shape → Blk → Prop
  | self : Under cells s b s b
  | down {t u : Shape} {x y : Blk} {i : Nat} : Under cells s b t x →
      t.part i = some (.own u) → y ∈ cells x i → Under cells s b u y

/-- The block `y` of the shape `t` is reached from the block `b` of the shape `s` through
fixed parts only. Nothing is taken out of a fixed part while its block lives, so such a
block stays where it is for as long as `b` lives. -/
inductive Firm (cells : Blk → Nat → List Blk) (s : Shape) (b : Blk) : Shape → Blk → Prop
  | self : Firm cells s b s b
  | down {t u : Shape} {x y : Blk} {i : Nat} : Firm cells s b t x → t.fixed i = true →
      t.part i = some (.own u) → y ∈ cells x i → Firm cells s b u y

/-- What is reached through fixed parts is a part of the value. -/
theorem Firm.under {cells : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (firm : Firm cells s b t y) : Under cells s b t y := by
  induction firm with
  | self => exact .self
  | down _ _ part inside ih => exact .down ih part inside

/-- Where the fixed parts on the way keep their cells, the way is still there. -/
theorem Firm.keep {cells other : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (firm : Firm cells s b t y)
    (more : ∀ u x i, Firm cells s b u x → u.fixed i = true → ∀ z ∈ cells x i, z ∈ other x i) :
    Firm other s b t y := by
  induction firm with
  | self => exact .self
  | down above fixed part inside ih => exact .down ih fixed part (more _ _ _ above fixed _ inside)

/-- A way through fixed parts, seen from a block on it. -/
theorem Firm.trans {cells : Blk → Nat → List Blk} {s t u : Shape} {b x y : Blk}
    (first : Firm cells s b t x) (second : Firm cells t x u y) : Firm cells s b u y := by
  induction second with
  | self => exact first
  | down _ fixed part inside ih => exact .down ih fixed part inside

/-- Every part of a shape that is fixed all the way down is fixed, and owns a value of
such a shape. -/
theorem Shape.still_partIn : ∀ {s : Shape} {i : Nat} {p : Part}, s.still = true →
    s.partIn i = some p → s.fixedIn i = true ∧ ∃ u, p = .own u ∧ u.still = true
  | .leaf, _, _, _, part => by simp [Shape.partIn] at part
  | .knot _ _, _, _, still, _ => by simp [Shape.still] at still
  | .var _, _, _, still, _ => by simp [Shape.still] at still
  | .own _ _, _, _, still, _ => by simp [Shape.still] at still
  | .look _ _, _, _, still, _ => by simp [Shape.still] at still
  | .fix item rest, 0, p, still, part => by
    simp only [Shape.still, Bool.and_eq_true] at still
    have same : Part.own item = p := by simpa [Shape.partIn] using part
    exact ⟨rfl, item, same.symm, still.1⟩
  | .pick item rest, 0, p, still, part => by
    simp only [Shape.still, Bool.and_eq_true] at still
    have same : Part.own item = p := by simpa [Shape.partIn] using part
    exact ⟨rfl, item, same.symm, still.1⟩
  | .fix item rest, i + 1, p, still, part => by
    simp only [Shape.still, Bool.and_eq_true] at still
    have deeper : rest.partIn i = some p := by simpa [Shape.partIn] using part
    have below := Shape.still_partIn (s := rest) still.2 deeper
    simpa [Shape.fixedIn] using below
  | .pick item rest, i + 1, p, still, part => by
    simp only [Shape.still, Bool.and_eq_true] at still
    have deeper : rest.partIn i = some p := by simpa [Shape.partIn] using part
    have below := Shape.still_partIn (s := rest) still.2 deeper
    simpa [Shape.fixedIn] using below

theorem Shape.still_flat : ∀ {s : Shape}, s.still = true → s.flat = s
  | .leaf, _ => rfl
  | .own _ _, _ => rfl
  | .look _ _, _ => rfl
  | .fix _ _, _ => rfl
  | .pick _ _, _ => rfl
  | .var _, _ => rfl
  | .knot _ _, still => by simp [Shape.still] at still

theorem Shape.still_part {s : Shape} {i : Nat} {p : Part} (still : s.still = true)
    (part : s.part i = some p) : s.fixed i = true ∧ ∃ u, p = .own u ∧ u.still = true := by
  unfold Shape.part at part
  unfold Shape.fixed
  rw [Shape.still_flat still] at part ⊢
  exact Shape.still_partIn still part

/-- What is under a value of a shape that is fixed all the way down is reached through
fixed parts only, and is of such a shape. -/
theorem Under.firm_of_still {cells : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (under : Under cells s b t y) (still : s.still = true) :
    Firm cells s b t y ∧ t.still = true := by
  induction under with
  | self => exact ⟨.self, still⟩
  | down _ part inside ih =>
    obtain ⟨way, fixed_all⟩ := ih
    obtain ⟨fixed, u, same, deeper⟩ := Shape.still_part fixed_all part
    cases same
    exact ⟨.down way fixed part inside, deeper⟩

/-- The block `y` of the shape `s` sits in a fixed part inside a value the function was
lent for a change, at the end of a way through fixed parts only, and every part of it is
fixed all the way down. The function takes nothing out of a fixed part of what is not its
own, so the block and all that is under it stay where they are for as long as the function
runs, though the function may change the value around them. -/
def Pinned (guest : Blk → Option Shape) (cells : Blk → Nat → List Blk) (s : Shape)
    (y : Blk) : Prop :=
  s.still = true ∧ ∃ g form t x i, guest g = some form ∧ Firm cells form g t x ∧
    t.fixed i = true ∧ t.part i = some (.own s) ∧ y ∈ cells x i

/-- A way through fixed parts is no way at all, or ends with a step out of a fixed part. -/
theorem Firm.split {cells : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (firm : Firm cells s b t y) :
    (t = s ∧ y = b) ∨ ∃ u x i, Firm cells s b u x ∧ u.fixed i = true ∧
      u.part i = some (.own t) ∧ y ∈ cells x i := by
  cases firm with
  | self => exact Or.inl ⟨rfl, rfl⟩
  | down above fixed part inside => exact Or.inr ⟨_, _, _, above, fixed, part, inside⟩

/-- The block is of this shape and is a part of the value of the root. Of a value the
function may change or free the proof holds a tag for every part. Of a value the function
may only read it holds no tag: the part is what is reached from the block of the root the
way the shape of the root says. So two values that are only read may share blocks. -/
def Within (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
    (cells : Blk → Nat → List Blk) (t : Nat) (shape : Shape) (x : Blk) : Prop :=
  (∃ tg, tag x = some tg ∧ tg.shape = shape ∧ tg.top = place t) ∨
    ∃ root, c.root t = some root ∧ root.frozen = true ∧
      Under cells root.shape (place t) shape x

/-- The block is of this shape and is a part of the value of one of the roots, as long as
all of them are alive. -/
def Inside (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
    (cells : Blk → Nat → List Blk) (tops : List Nat) (shape : Shape) (x : Blk) : Prop :=
  (∀ t ∈ tops, c.Live t) → ∃ t ∈ tops, Within place tag c cells t shape x

/-- What the check says of a register is true of the value in it. `place` says which block
of the machine a root of the check is, `tag` what part of which value a block is. -/
def Agrees (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
    (cells : Blk → Nat → List Blk) : Seen → Val → Prop
  | .null, v => v = .null
  | .plain, v => v = .plain
  | .root n, v => n < c.next ∧ v = .ptr (place n)
  | .item tops s, v =>
    (∀ t ∈ tops, t < c.next) ∧ ∃ x, v = .ptr x ∧ Inside place tag c cells tops s x
  | .loose tops s, v =>
    (∀ t ∈ tops, t < c.next) ∧
      (v = .null ∨ ∃ x, v = .ptr x ∧ Inside place tag c cells tops s x)
  | .gone, _ => True

/-- The block `x` is what the part `i` of the block `b` owns, or is under it. -/
def Below (cells : Blk → Nat → List Blk) (shape : Shape) (b : Blk) (i : Nat) (x : Blk) :
    Prop :=
  ∃ u z s, shape.part i = some (.own u) ∧ z ∈ cells b i ∧ Under cells u z s x

/-- What the check notes besides what a register holds is true of the machine. -/
structure Notes (place : Nat → Blk) (c : Check) (m : Machine) : Prop where
  low_way : ∀ r n i, (c.note r).way = some (n, i) → n < c.next
  low_came : ∀ r n i, (c.note r).came = some (n, i) → n < c.next
  /-- The block the register points at is owned by the part of the block of the root. -/
  ways : ∀ r n i x root, (c.note r).way = some (n, i) → m.reg r = .ptr x →
    c.root n = some root → root.alive = true → Below m.cells root.shape (place n) i x
  /-- The part the register was read from holds something, when the register does. -/
  cames : ∀ r n i root, (c.note r).came = some (n, i) → m.reg r ≠ .null →
    c.root n = some root → root.alive = true → m.cells (place n) i ≠ []
  /-- A part the check holds for full has cells. -/
  fulls : ∀ n root i, c.root n = some root → root.alive = true → i ∈ root.full →
    m.cells (place n) i ≠ []

/-- The check describes the machine, when its roots are the blocks `place` names and the
blocks are the parts of values `tag` says.

`frame` are the blocks of somebody else, which the function never changes and never frees.
`guest` are the blocks the function was lent for a change: of each it says what shape its
value has. `origin` says which block the value of each parameter is, and of what shape.

A root that may only be read is a block of the frame, and so is everything under it. Such
roots may be one block, or one may be under another: nothing is known of how they lie. -/
structure Fits (frame : Blk → Prop) (guest : Blk → Option Shape)
    (origin : Nat → Option (Blk × Shape)) (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
    (m : Machine) : Prop where
  unseen : ∀ n, c.next ≤ n → c.root n = none
  fresh : ∀ x : Blk, m.next ≤ x.1 → m.alive x = false
  far : ∀ x i y, y ∈ m.cells x i → y.1 < m.next
  low : ∀ n root, c.root n = some root → (place n).1 < m.next
  /-- Two roots the function may change are two blocks. -/
  twin : ∀ n k rn rk, c.root n = some rn → c.root k = some rk → rn.frozen = false →
    rk.frozen = false → place n = place k → n = k
  regs : ∀ r, Agrees place tag c m.cells (c.seen r) (m.reg r)
  alive : ∀ n root, c.root n = some root → m.alive (place n) = root.alive
  /-- An alive root the function may change is the top of its value. -/
  roots : ∀ n root, c.root n = some root → root.alive = true → root.frozen = false →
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
    ∀ y ∈ m.cells x i, Inside place tag c m.cells root.srcs s y
  /-- A part of a value has room for the parts its shape names. -/
  sized : ∀ x t, tag x = some t → t.shape.width ≤ m.size x
  /-- A part the check holds for empty has no cells, in a root the function may change. -/
  empties : ∀ n root, c.root n = some root → root.alive = true → root.frozen = false →
    ∀ i ∈ root.empty, m.cells (place n) i = []
  /-- The frame is old. -/
  outside : ∀ x, frame x → x.1 < m.next
  /-- A root that is lent for a change is one of the blocks the function was lent. -/
  lents : ∀ n root, c.root n = some root → root.lent = true → root.frozen = false →
    ∃ shape, guest (place n) = some shape
  /-- What the function was lent for a change is an alive root for as long as the function
  runs. -/
  guests : ∀ x shape, guest x = some shape →
    ∃ n root, c.root n = some root ∧ place n = x ∧ root.alive = true ∧ root.lent = true ∧
      root.shape = shape ∧ root.frozen = false
  /-- A root that is the value of a parameter is the block that was passed for it, and has
  the shape the value was passed with. -/
  named : ∀ n root i, c.root n = some root → root.param = some i →
    origin i = some (place n, root.shape)
  /-- A root that may only be read is lent. What is under it is of the frame: alive blocks
  with room for their parts. Or its block sits in a fixed part inside a value the function
  was lent for a change, and every part of it is fixed all the way down. -/
  views : ∀ n root, c.root n = some root → root.frozen = true →
    root.lent = true ∧
      ((∀ t y, Under m.cells root.shape (place n) t y →
          frame y ∧ m.alive y = true ∧ t.width ≤ m.size y) ∨
        Pinned guest m.cells root.shape (place n))
  /-- What a cell of a looking part under such a root points at is a part of a value the
  root looks into, while those roots are alive and were not changed. -/
  gazes : ∀ n root t y i s, c.root n = some root → root.frozen = true →
    root.stale = false → Under m.cells root.shape (place n) t y →
    t.part i = some (.look s) → ∀ z ∈ m.cells y i, Inside place tag c m.cells root.srcs s z
  /-- A part of a value that is of one of several classes holds the fields of one of them. -/
  choice : ∀ x t, tag x = some t → t.shape.Chosen (m.cells x)
  /-- So does such a block under a root that may only be read. -/
  choices : ∀ n root t y, c.root n = some root → root.frozen = true →
    Under m.cells root.shape (place n) t y → t.Chosen (m.cells y)
  /-- A register the check holds for firm points at a block reached through fixed parts
  only from the block of one of its roots, while those roots are alive. -/
  firms : ∀ r tops s x, c.firm r = true →
    (c.seen r = .item tops s ∨ c.seen r = .loose tops s) → m.reg r = .ptr x →
    (∀ t ∈ tops, c.Live t) →
    ∃ t ∈ tops, ∃ root, c.root t = some root ∧ Firm m.cells root.shape (place t) s x
  notes : Notes place c m

/-- What the function may not change stays as it was: the frame, and the aliveness of what
it was lent. What the function may only read is of the frame. -/
structure Kept (frame : Blk → Prop) (guest : Blk → Option Shape)
    (m after : Machine) : Prop where
  next : m.next ≤ after.next
  alive : ∀ x, (frame x ∨ ∃ form, guest x = some form) → after.alive x = m.alive x
  cells : ∀ x, frame x → after.cells x = m.cells x
  /-- No old block gets another size. -/
  sizes : ∀ x, x.1 < m.next → after.size x = m.size x
  /-- A fixed part of a block that is reached through fixed parts from a block the function
  was lent loses nothing: the function takes nothing out of a fixed part of what is not its
  own. -/
  fixed : ∀ x form, guest x = some form → ∀ s y i, Firm m.cells form x s y →
    s.fixed i = true → ∀ z ∈ m.cells y i, z ∈ after.cells y i
  /-- A block that sits in a fixed part inside a value the function was lent, and every part
  of which is fixed all the way down, keeps its cells: the function can change nothing in
  it. -/
  still : ∀ s z, Pinned guest m.cells s z → after.cells z = m.cells z

/-- What is reached through fixed parts from a block the function was lent is reached so
after. -/
theorem Kept.firm {frame : Blk → Prop} {guest : Blk → Option Shape} {m after : Machine}
    (kept : Kept frame guest m after) (x : Blk) (form : Shape) (lent : guest x = some form)
    (s : Shape) (y : Blk) (way : Firm m.cells form x s y) : Firm after.cells form x s y :=
  way.keep fun u z i above fixed w inside => kept.fixed x form lent u z i above fixed w inside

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

theorem Kept.same (frame : Blk → Prop) (guest : Blk → Option Shape) (m : Machine) :
    Kept frame guest m m :=
  ⟨Nat.le_refl _, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
    fun _ _ _ _ _ _ _ _ _ inside => inside, fun _ _ _ => rfl⟩

theorem Kept.then {frame : Blk → Prop} {guest : Blk → Option Shape}
    {m middle after : Machine} (first : Kept frame guest m middle)
    (second : Kept frame guest middle after) : Kept frame guest m after where
  next := Nat.le_trans first.next second.next
  alive := fun x quiet => (second.alive x quiet).trans (first.alive x quiet)
  cells := fun x quiet => (second.cells x quiet).trans (first.cells x quiet)
  sizes := fun x low =>
    (second.sizes x (Nat.lt_of_lt_of_le low first.next)).trans (first.sizes x low)
  fixed := fun x form lent s y i way fixed z inside =>
    second.fixed x form lent s y i (first.firm x form lent s y way) fixed z
      (first.fixed x form lent s y i way fixed z inside)
  still := fun s z pinned => by
    obtain ⟨fixed_all, g, form, t, x, i, lent, way, fixed, part, inside⟩ := pinned
    have later : Pinned guest middle.cells s z :=
      ⟨fixed_all, g, form, t, x, i, lent, first.firm g form lent t x way, fixed, part,
        first.fixed g form lent t x i way fixed z inside⟩
    exact (second.still s z later).trans
      (first.still s z ⟨fixed_all, g, form, t, x, i, lent, way, fixed, part, inside⟩)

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

/-- The way to a block stays when the cells on the way keep what the way goes through. -/
theorem Under.along {cells other : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (under : Under cells s b t y)
    (more : ∀ u x i v w, Under cells s b u x → u.part i = some (.own v) → w ∈ cells x i →
      Under cells v w t y → w ∈ other x i) : Under other s b t y := by
  induction under with
  | self => exact .self
  | down above part inside ih =>
    refine .down (ih fun u x i v w up own among below => ?_) part
      (more _ _ _ _ _ above part inside .self)
    exact more u x i v w up own among (.down below part inside)

theorem Firm.along {cells other : Blk → Nat → List Blk} {s t : Shape} {b y : Blk}
    (firm : Firm cells s b t y)
    (more : ∀ u x i v w, Under cells s b u x → u.part i = some (.own v) → w ∈ cells x i →
      Under cells v w t y → w ∈ other x i) : Firm other s b t y := by
  induction firm with
  | self => exact .self
  | down above fixed part inside ih =>
    refine .down (ih fun u x i v w up own among below => ?_) fixed part
      (more _ _ _ _ _ above.under part inside .self)
    exact more u x i v w up own among (.down below part inside)

/-- What a part of a block owns stays owned by it when the cells on the way keep what the
way goes through. -/
theorem Below.along {cells other : Blk → Nat → List Blk} {shape : Shape} {b x : Blk}
    {i : Nat} (below : Below cells shape b i x)
    (more : ∀ u y j v w t, Under cells shape b u y → u.part j = some (.own v) →
      w ∈ cells y j → Under cells v w t x → w ∈ other y j) : Below other shape b i x := by
  obtain ⟨u, z, s, part, inside, under⟩ := below
  refine ⟨u, z, s, part, more _ _ _ _ _ _ .self part inside under, ?_⟩
  exact under.along fun u' y j v w up own among later =>
    more u' y j v w s (Under.trans (.down .self part inside) up) own among later

theorem Below.under {cells : Blk → Nat → List Blk} {shape : Shape} {b x : Blk} {i : Nat}
    (below : Below cells shape b i x) : ∃ t, Under cells shape b t x := by
  obtain ⟨u, z, s, part, inside, under⟩ := below
  exact ⟨s, Under.trans (.down .self part inside) under⟩

theorem Below.further {cells : Blk → Nat → List Blk} {shape s t : Shape} {b x y : Blk}
    {i : Nat} {u : Shape} {z : Blk} (part : shape.part i = some (.own u)) (inside : z ∈ cells b i)
    (above : Under cells u z s x) (under : Under cells s x t y) : Below cells shape b i y :=
  ⟨u, z, t, part, inside, above.trans under⟩

theorem Note.way_left {note : Note} {lost : Nat → Nat → Bool} {n i : Nat}
    (found : (note.without lost).way = some (n, i)) :
    note.way = some (n, i) ∧ lost n i = false := by
  unfold Note.without at found
  dsimp only at found
  cases way : note.way with
  | none => simp [way] at found
  | some pair =>
    obtain ⟨k, j⟩ := pair
    simp only [way] at found
    by_cases gone : lost k j = true
    · rw [if_yes gone] at found
      cases found
    · rw [if_no gone] at found
      cases found
      exact ⟨rfl, by simpa using gone⟩

theorem Note.came_left {note : Note} {lost : Nat → Nat → Bool} {n i : Nat}
    (found : (note.without lost).came = some (n, i)) :
    note.came = some (n, i) ∧ lost n i = false := by
  unfold Note.without at found
  dsimp only at found
  cases came : note.came with
  | none => simp [came] at found
  | some pair =>
    obtain ⟨k, j⟩ := pair
    simp only [came] at found
    by_cases gone : lost k j = true
    · rw [if_yes gone] at found
      cases found
    · rw [if_no gone] at found
      cases found
      exact ⟨rfl, by simpa using gone⟩

/-- One register is written and nothing is noted of it; the rest is noted as it was. -/
theorem marks_cleared {c c' : Check} {m m' : Machine} {r : Nat} (none_at : c'.note r = {})
    (there : ∀ x, x ≠ r → c'.note x = c.note x ∧ m'.reg x = m.reg x) :
    (∀ x n i, (c'.note x).way = some (n, i) →
        (c.note x).way = some (n, i) ∧ m'.reg x = m.reg x) ∧
      ∀ x n i, (c'.note x).came = some (n, i) →
        (c.note x).came = some (n, i) ∧ m'.reg x = m.reg x := by
  constructor <;> intro x n i found
  · by_cases same : x = r
    · rw [same, none_at] at found
      cases found
    · rw [(there x same).1] at found
      exact ⟨found, (there x same).2⟩
  · by_cases same : x = r
    · rw [same, none_at] at found
      cases found
    · rw [(there x same).1] at found
      exact ⟨found, (there x same).2⟩

/-- What is noted stays true after an act, when the act keeps the ways and the parts that
are still noted. -/
theorem Notes.after {place place' : Nat → Blk} {c c' : Check} {m m' : Machine}
    (notes : Notes place c m) (next : c.next ≤ c'.next)
    (marks_way : ∀ r n i, (c'.note r).way = some (n, i) →
      (c.note r).way = some (n, i) ∧ m'.reg r = m.reg r)
    (marks_came : ∀ r n i, (c'.note r).came = some (n, i) →
      (c.note r).came = some (n, i) ∧ m'.reg r = m.reg r)
    (roots : ∀ n root', n < c.next → c'.root n = some root' → root'.alive = true →
      ∃ root, c.root n = some root ∧ root.alive = true ∧ root.shape = root'.shape ∧
        place' n = place n ∧ ∀ i ∈ root'.full, i ∈ root.full)
    (fresh : ∀ n root', c.next ≤ n → c'.root n = some root' → root'.full = [])
    (ways : ∀ r n i x root, (c'.note r).way = some (n, i) → m.reg r = .ptr x →
      c.root n = some root → root.alive = true → (∃ root', c'.root n = some root') →
      Below m.cells root.shape (place n) i x → Below m'.cells root.shape (place n) i x)
    (parts : ∀ n root i, c.root n = some root → root.alive = true →
      (∃ root', c'.root n = some root' ∧
        (i ∈ root'.full ∨ ∃ r, (c'.note r).came = some (n, i))) →
      m.cells (place n) i ≠ [] → m'.cells (place n) i ≠ []) : Notes place' c' m' where
  low_way := fun r n i found =>
    Nat.lt_of_lt_of_le (notes.low_way r n i (marks_way r n i found).1) next
  low_came := fun r n i found =>
    Nat.lt_of_lt_of_le (notes.low_came r n i (marks_came r n i found).1) next
  ways := fun r n i x root' found value known alive => by
    obtain ⟨was, same⟩ := marks_way r n i found
    obtain ⟨root, old, live, shape, here, _⟩ :=
      roots n root' (notes.low_way r n i was) known alive
    rw [here, ← shape]
    rw [same] at value
    exact ways r n i x root found value old live ⟨root', known⟩
      (notes.ways r n i x root was value old live)
  cames := fun r n i root' found value known alive => by
    obtain ⟨was, same⟩ := marks_came r n i found
    obtain ⟨root, old, live, _, here, _⟩ :=
      roots n root' (notes.low_came r n i was) known alive
    rw [here]
    rw [same] at value
    exact parts n root i old live ⟨root', known, Or.inr ⟨r, found⟩⟩
      (notes.cames r n i root was value old live)
  fulls := fun n root' i known alive inside => by
    by_cases low : n < c.next
    · obtain ⟨root, old, live, _, here, all⟩ := roots n root' low known alive
      rw [here]
      exact parts n root i old live ⟨root', known, Or.inl inside⟩
        (notes.fulls n root i old live (all i inside))
    · rw [fresh n root' (Nat.le_of_not_lt low) known] at inside
      cases inside

/-- What is noted stays true after an act that takes nothing out of what is under the
roots. -/
theorem Notes.grown {place place' : Nat → Blk} {c c' : Check} {m m' : Machine}
    (notes : Notes place c m) (next : c.next ≤ c'.next)
    (marks_way : ∀ r n i, (c'.note r).way = some (n, i) →
      (c.note r).way = some (n, i) ∧ m'.reg r = m.reg r)
    (marks_came : ∀ r n i, (c'.note r).came = some (n, i) →
      (c.note r).came = some (n, i) ∧ m'.reg r = m.reg r)
    (roots : ∀ n root', n < c.next → c'.root n = some root' → root'.alive = true →
      ∃ root, c.root n = some root ∧ root.alive = true ∧ root.shape = root'.shape ∧
        place' n = place n ∧ ∀ i ∈ root'.full, i ∈ root.full)
    (fresh : ∀ n root', c.next ≤ n → c'.root n = some root' → root'.full = [])
    (cells : ∀ n root, c.root n = some root → root.alive = true → (∃ root', c'.root n = some root') →
      ∀ u x i, Under m.cells root.shape (place n) u x → ∀ z ∈ m.cells x i, z ∈ m'.cells x i) :
    Notes place' c' m' :=
  notes.after next marks_way marks_came roots fresh
    (fun _ n _ _ root _ _ known alive still below =>
      below.along fun u y j _ w _ above _ among _ =>
        cells n root known alive still u y j above w among)
    (fun n root i known alive still some_cell none_left => by
      obtain ⟨root', found, _⟩ := still
      cases items : m.cells (place n) i with
      | nil => exact some_cell items
      | cons z rest =>
        have inside := cells n root known alive ⟨root', found⟩ _ _ i .self z (by rw [items]; simp)
        rw [none_left] at inside
        cases inside)

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}

theorem Shape.partIn_lt : ∀ {s : Shape} {i : Nat} {p : Part}, s.partIn i = some p →
    i < s.widthIn
  | .leaf, _, _, part => by simp [Shape.partIn] at part
  | .knot _ _, _, _, part => by simp [Shape.partIn] at part
  | .var _, _, _, part => by simp [Shape.partIn] at part
  | .own _ rest, 0, _, _ => Nat.succ_pos _
  | .look _ rest, 0, _, _ => Nat.succ_pos _
  | .fix _ rest, 0, _, _ => Nat.succ_pos _
  | .pick _ rest, 0, _, _ => Nat.succ_pos _
  | .own _ rest, i + 1, p, part => by
    have deeper : rest.partIn i = some p := by simpa [Shape.partIn] using part
    exact Nat.succ_lt_succ (Shape.partIn_lt deeper)
  | .look _ rest, i + 1, p, part => by
    have deeper : rest.partIn i = some p := by simpa [Shape.partIn] using part
    exact Nat.succ_lt_succ (Shape.partIn_lt deeper)
  | .fix _ rest, i + 1, p, part => by
    have deeper : rest.partIn i = some p := by simpa [Shape.partIn] using part
    exact Nat.succ_lt_succ (Shape.partIn_lt deeper)
  | .pick _ rest, i + 1, p, part => by
    have deeper : rest.partIn i = some p := by simpa [Shape.partIn] using part
    exact Nat.succ_lt_succ (Shape.partIn_lt deeper)

theorem Shape.part_lt {s : Shape} {i : Nat} {p : Part} (part : s.part i = some p) :
    i < s.width :=
  Shape.partIn_lt part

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

/-- What the owning parts of a block of the shape `s` own, from the part `i` on. -/
def Sub (cells : Blk → Nat → List Blk) (s : Shape) (i : Nat) (b z : Blk) : Prop :=
  ∃ j u k t, s.part (i + j) = some (.own u) ∧ k ∈ cells b (i + j) ∧ Under cells u k t z

/-- What the parts from `i` on own is what the part `i` owns and what the parts after it
own. -/
theorem sub_step {cells : Blk → Nat → List Blk} {s : Shape} {i : Nat} {b z : Blk} :
    Sub cells s i b z ↔
      (∃ u, s.part i = some (.own u) ∧ ∃ k ∈ cells b i, ∃ t, Under cells u k t z) ∨
        Sub cells s (i + 1) b z := by
  constructor
  · intro ⟨j, u, k, t, part, among, under⟩
    cases j with
    | zero => exact Or.inl ⟨u, part, k, among, t, under⟩
    | succ j =>
      have same : i + (j + 1) = i + 1 + j := by omega
      rw [same] at part among
      exact Or.inr ⟨j, u, k, t, part, among, under⟩
  · intro either
    rcases either with ⟨u, part, k, among, t, under⟩ | ⟨j, u, k, t, part, among, under⟩
    · exact ⟨0, u, k, t, part, among, under⟩
    · have same : i + 1 + j = i + (j + 1) := by omega
      rw [same] at part among
      exact ⟨j + 1, u, k, t, part, among, under⟩

/-- Past the last part nothing is owned. -/
theorem sub_end {cells : Blk → Nat → List Blk} {s : Shape} {i : Nat} {b z : Blk}
    (past : s.width ≤ i) : ¬Sub cells s i b z := by
  intro ⟨j, u, k, t, part, _⟩
  have low := Shape.part_lt part
  omega

/-- What is under a block is the block or what its owning parts own. -/
theorem under_some {cells : Blk → Nat → List Blk} {u : Shape} {k z : Blk} :
    (∃ t, Under cells u k t z) ↔ z = k ∨ Sub cells u 0 k z := by
  constructor
  · intro ⟨t, under⟩
    rcases under_iff.mp under with ⟨_, here⟩ | ⟨i, v, kid, part, among, below⟩
    · exact Or.inl here
    · exact Or.inr ⟨i, v, kid, t, by simpa using part, by simpa using among, below⟩
  · intro either
    rcases either with here | ⟨i, v, kid, t, part, among, below⟩
    · subst here
      exact ⟨u, .self⟩
    · exact ⟨t, under_iff.mpr
        (Or.inr ⟨i, v, kid, by simpa using part, by simpa using among, below⟩)⟩

/-- Freeing went no deeper than the machine can go and freed just the blocks `lost`, or it
was too deep. It was not a memory error. -/
def Freed.Good (found : Freed) (alive : Blk → Bool) (lost : Blk → Prop) : Prop :=
  found = .deep ∨ ∃ after, found = .ok after ∧ ∀ z, after z = true ↔ alive z = true ∧ ¬lost z

/-- Freeing the blocks of a list, each with all it owns, frees just what is under them:
when they are parts of values at one depth, all different, and all of it is alive. -/
theorem free_all_of {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) (u : Shape) (depth : Nat)
    (inner : Blk → (Blk → Bool) → Freed)
    (parts : ∀ b tb alive, tag b = some tb → tb.shape = u →
      (∀ z, Sub cells u 0 b z → alive z = true) →
      (inner b alive).Good alive (Sub cells u 0 b)) :
    ∀ (blocks : List Blk) (alive : Blk → Bool), blocks.Nodup →
      (∀ k ∈ blocks, ∃ tk, tag k = some tk ∧ tk.shape = u ∧ tk.level = depth) →
      (∀ k ∈ blocks, ∀ t z, Under cells u k t z → alive z = true) →
      (freeAll inner blocks alive).Good alive fun z => ∃ k ∈ blocks, ∃ t, Under cells u k t z
  | [], alive, _, _, _ => Or.inr ⟨alive, rfl, fun z => by simp⟩
  | k :: rest, alive, nodup, tagged, living => by
    obtain ⟨tk, known_k, shape_k, level_k⟩ := tagged k (by simp)
    have here : alive k = true := living k (by simp) u k .self
    have below : ∀ z, Sub cells u 0 k z → alive z = true := by
      intro z sub
      obtain ⟨t, under⟩ := under_some.mpr (Or.inr sub)
      exact living k (by simp) t z under
    rcases parts k tk alive known_k shape_k below with deep | ⟨first, freed, first_is⟩
    · exact Or.inl (by simp only [freeAll, here, ite_true, deep])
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
    have step : freeAll inner (k :: rest) alive =
        freeAll inner rest (fun z => z != k && first z) := by
      simp only [freeAll, here, ite_true, freed]
    rw [step]
    rcases free_all_of forest u depth inner parts rest
      (fun z => z != k && first z) parts_nodup.2
      (fun k' among => tagged k' (by simp [among])) rest_living with deep | ⟨after, done, after_is⟩
    · exact Or.inl deep
    refine Or.inr ⟨after, done, ?_⟩
    intro z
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

/-- Freeing what the parts of a block own, from the part `i` on, frees just that: when the
block is a part of a value, all it owns is alive, and `inner` frees just what a block of
any shape owns. -/
theorem free_parts {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size)
    (inner : Shape → Blk → (Blk → Bool) → Freed)
    (deeper : ∀ u b tb alive, tag b = some tb → tb.shape = u →
      (∀ z, Sub cells u 0 b z → alive z = true) →
      (inner u b alive).Good alive (Sub cells u 0 b))
    {b : Blk} {tb : Tag} (known : tag b = some tb) :
    ∀ (left i : Nat) (alive : Blk → Bool), i + left = tb.shape.width →
      (∀ z, Sub cells tb.shape i b z → alive z = true) →
      (freeParts cells size inner tb.shape b left i alive).Good alive (Sub cells tb.shape i b)
  | 0, i, alive, full, _ =>
    Or.inr ⟨alive, rfl, fun z =>
      ⟨fun was => ⟨was, sub_end (by omega)⟩, fun both => both.1⟩⟩
  | left + 1, i, alive, full, living => by
    have later : ∀ (now : Blk → Bool), (∀ z, Sub cells tb.shape (i + 1) b z → now z = true) →
        (freeParts cells size inner tb.shape b left (i + 1) now).Good now
          (Sub cells tb.shape (i + 1) b) :=
      fun now alive_now => free_parts forest inner deeper known left (i + 1) now (by omega)
        alive_now
    cases part_here : tb.shape.part i with
    | none =>
      have same : freeParts cells size inner tb.shape b (left + 1) i alive =
          freeParts cells size inner tb.shape b left (i + 1) alive := by
        simp only [freeParts, part_here]
      rw [same]
      rcases later alive (fun z sub => living z (sub_step.mpr (Or.inr sub))) with
        deep | ⟨after, done, after_is⟩
      · exact Or.inl deep
      refine Or.inr ⟨after, done, fun z => ?_⟩
      rw [after_is z, sub_step (i := i)]
      constructor
      · intro ⟨was, not_rest⟩
        refine ⟨was, ?_⟩
        rintro (⟨u, part, _⟩ | sub)
        · rw [part_here] at part
          cases part
        · exact not_rest sub
      · intro ⟨was, neither⟩
        exact ⟨was, fun sub => neither (Or.inr sub)⟩
    | some found =>
      cases found with
      | look item =>
        have same : freeParts cells size inner tb.shape b (left + 1) i alive =
            freeParts cells size inner tb.shape b left (i + 1) alive := by
          simp only [freeParts, part_here]
        rw [same]
        rcases later alive (fun z sub => living z (sub_step.mpr (Or.inr sub))) with
          deep | ⟨after, done, after_is⟩
        · exact Or.inl deep
        refine Or.inr ⟨after, done, fun z => ?_⟩
        rw [after_is z, sub_step (i := i)]
        constructor
        · intro ⟨was, not_rest⟩
          refine ⟨was, ?_⟩
          rintro (⟨u, part, _⟩ | sub)
          · rw [part_here] at part
            cases part
          · exact not_rest sub
        · intro ⟨was, neither⟩
          exact ⟨was, fun sub => neither (Or.inr sub)⟩
      | own item =>
        obtain ⟨nodup, kids⟩ := forest.down b tb i item known part_here
        have room : i < size b :=
          Nat.lt_of_lt_of_le (Shape.part_lt part_here) (forest.sized b tb known)
        have here_is : ∀ z, (∃ u, tb.shape.part i = some (.own u) ∧
            ∃ k ∈ cells b i, ∃ t, Under cells u k t z) ↔
            ∃ k ∈ cells b i, ∃ t, Under cells item k t z := by
          intro z
          constructor
          · rintro ⟨u, part, found⟩
            rw [part_here] at part
            cases part
            exact found
          · intro found
            exact ⟨item, part_here, found⟩
        rcases free_all_of forest item (tb.level + 1) (inner item)
          (fun k tk live known_k shape_k below => deeper item k tk live known_k shape_k below)
          (cells b i) alive nodup (fun k among => ⟨_, kids k among, rfl, rfl⟩)
          (fun k among t z under =>
            living z (sub_step.mpr (Or.inl ⟨item, part_here, k, among, t, under⟩))) with
          deep | ⟨first, freed, first_is⟩
        · exact Or.inl (by simp only [freeParts, part_here, room, ite_true, deep])
        have same : freeParts cells size inner tb.shape b (left + 1) i alive =
            freeParts cells size inner tb.shape b left (i + 1) first := by
          simp only [freeParts, part_here, room, ite_true, freed]
        rw [same]
        have rest_living : ∀ z, Sub cells tb.shape (i + 1) b z → first z = true := by
          intro z sub
          refine (first_is z).mpr ⟨living z (sub_step.mpr (Or.inr sub)), ?_⟩
          intro ⟨k, among, t, under⟩
          obtain ⟨j, v, k', t', part', among', under'⟩ := sub
          have known_k := kids k among
          have known_k' := (forest.down b tb (i + 1 + j) v known part').2 k' among'
          have one : k = k' := forest.under_one known_k known_k' rfl under under'
          have index := (forest.sole b b tb tb i (i + 1 + j) item v k known known part_here
            part' among (one ▸ among')).2
          omega
        rcases later first rest_living with deep | ⟨after, done, after_is⟩
        · exact Or.inl deep
        refine Or.inr ⟨after, done, fun z => ?_⟩
        rw [after_is z, first_is z, sub_step (i := i), here_is z]
        constructor
        · intro ⟨⟨was, not_kid⟩, not_rest⟩
          exact ⟨was, fun either => either.elim not_kid not_rest⟩
        · intro ⟨was, neither⟩
          exact ⟨⟨was, fun found => neither (Or.inl found)⟩, fun sub => neither (Or.inr sub)⟩

/-- Freeing what a block owns frees just that, or is too deep: when the block is a part of
a value and all it owns is alive. -/
theorem free_block {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) :
    ∀ (fuel : Nat) (u : Shape) (b : Blk) (tb : Tag) (alive : Blk → Bool), tag b = some tb →
      tb.shape = u → (∀ z, Sub cells u 0 b z → alive z = true) →
      (freeBlock cells size fuel u b alive).Good alive (Sub cells u 0 b)
  | 0, _, _, _, _, _, _, _ => Or.inl rfl
  | fuel + 1, u, b, tb, alive, known, shape, living => by
    subst shape
    exact free_parts forest (freeBlock cells size fuel) (free_block forest fuel) known
      tb.shape.width 0 alive (by omega) living

/-- Freeing a value frees just the blocks under it, or is too deep: when it is a part of a
value and all of it is alive. -/
theorem free_tree {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk}
    {size : Blk → Nat} (forest : Forest tag cells size) {b : Blk} {tb : Tag} (fuel : Nat)
    (alive : Blk → Bool) (known : tag b = some tb)
    (living : ∀ t z, Under cells tb.shape b t z → alive z = true) :
    (freeTree cells size fuel tb.shape b alive).Good alive
      fun z => ∃ t, Under cells tb.shape b t z := by
  rcases free_all_of forest tb.shape tb.level (freeBlock cells size fuel tb.shape)
    (fun k tk live known_k shape_k below =>
      free_block forest fuel tb.shape k tk live known_k shape_k below) [b] alive
    (by simp) (fun k among => by
      have here : k = b := by simpa using among
      exact ⟨tb, here ▸ known, rfl, rfl⟩)
    (fun k among t z under => by
      have here : k = b := by simpa using among
      exact living t z (here ▸ under)) with deep | ⟨after, done, after_is⟩
  · exact Or.inl deep
  refine Or.inr ⟨after, done, ?_⟩
  intro z
  rw [after_is z]
  simp

end Tz.Ledger
