import Tz.Ledger.Paths

/-!
A block inside a value as an argument that is lent for a change.

The callee wants a whole value for every parameter it may change. When a register points at
a block inside the value of a root, the check holds the block for a root while it judges
the call: the block with all it owns is lent, and the rest of the value it is a part of is
out of reach, like the frame. This file says what the machine looks like from that state,
and proves that the state describes the machine when the state of the caller does.

A call that is judged so says more than that its state describes the machine: it says which
roots stay roots at their blocks, and that the value of a root no argument points at is
what it was, part by part (`Stays`). With that the caller glues what it knew of the rest of
the value to what the call left of the block.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

open Check

theorem has_iff {tops : List Nat} {k : Nat} : tops.contains k = true ↔ k ∈ tops := by simp

theorem any_has {names tops : List Nat} :
    names.any tops.contains = true ↔ ∃ t ∈ names, t ∈ tops := by simp

theorem mem_lookedBy {c : Check} {tops : List Nat} {j : Nat} :
    j ∈ c.lookedBy tops ↔ ∃ t ∈ tops, ∃ root, c.root t = some root ∧ j ∈ root.srcs := by
  unfold Check.lookedBy
  rw [List.mem_flatMap]
  constructor
  · rintro ⟨t, among, inside⟩
    cases known : c.root t with
    | none => simp [known] at inside
    | some root =>
      rw [known] at inside
      exact ⟨t, among, root, known, inside⟩
  · rintro ⟨t, among, root, known, inside⟩
    refine ⟨t, among, ?_⟩
    rw [known]
    exact inside

theorem dim_false {c : Check} {tops : List Nat} (clear : c.dim tops = false) {t : Nat}
    (among : t ∈ tops) {root : Root} (known : c.root t = some root) :
    root.stale = false ∧ ∀ j ∈ root.srcs, j ∉ tops := by
  unfold Check.dim at clear
  have each := List.any_eq_false.mp clear t among
  rw [known] at each
  simp only [Bool.or_eq_true, not_or, Bool.not_eq_true] at each
  refine ⟨each.1, fun j inside top => ?_⟩
  have mixed : root.srcs.any tops.contains = true := any_has.mpr ⟨j, inside, top⟩
  rw [each.2] at mixed
  cases mixed

theorem focused_new {c : Check} {r : Nat} {tops : List Nat} {s : Shape} :
    (c.focused r tops s).root c.next =
      some
        { alive := true, shape := s, lent := true, srcs := c.lookedBy tops
          stale := c.dim tops } := by
  simp [Check.focused]

/-- A root of the state the call is judged in: the block that is held for a root, or a
root of the caller that is none of `tops`. -/
theorem focused_root {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {k : Nat}
    {inner : Root} (known : (c.focused r tops s).root k = some inner) :
    (k = c.next ∧ inner =
        { alive := true, shape := s, lent := true, srcs := c.lookedBy tops
          stale := c.dim tops }) ∨
      (k ≠ c.next ∧ k ∉ tops ∧ ∃ root, c.root k = some root ∧ inner.alive = root.alive ∧
        inner.shape = root.shape ∧ inner.lent = root.lent ∧ inner.frozen = root.frozen ∧
        inner.param = root.param ∧ inner.empty = root.empty ∧ inner.srcs = root.srcs ∧
        (inner.stale = false → root.stale = false ∧ ∀ j ∈ root.srcs, j ∉ tops)) := by
  dsimp only [Check.focused] at known
  by_cases new : k = c.next
  · rw [if_yes new] at known
    exact Or.inl ⟨new, (Option.some.inj known).symm⟩
  · rw [if_no new] at known
    by_cases top : tops.contains k = true
    · rw [if_yes top] at known
      cases known
    · rw [if_no top] at known
      cases found : c.root k with
      | none =>
        rw [found] at known
        cases known
      | some root =>
        rw [found] at known
        refine Or.inr ⟨new, fun among => top (has_iff.mpr among), root, rfl, ?_⟩
        have shape : (if root.srcs.any tops.contains = true then { root with stale := true }
            else root) = inner := Option.some.inj known
        by_cases mixed : root.srcs.any tops.contains = true
        · rw [if_yes mixed] at shape
          subst shape
          exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun wrong => nomatch wrong⟩
        · rw [if_no mixed] at shape
          subst shape
          exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun clear =>
            ⟨clear, fun j inside among => mixed (any_has.mpr ⟨j, inside, among⟩)⟩⟩

theorem focused_full {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {k : Nat}
    {inner root : Root} (other : k ≠ c.next)
    (known : (c.focused r tops s).root k = some inner) (found : c.root k = some root) :
    inner.full = root.full := by
  dsimp only [Check.focused] at known
  rw [if_no other] at known
  by_cases top : tops.contains k = true
  · rw [if_yes top] at known
    cases known
  · rw [if_no top, found] at known
    have shape : (if root.srcs.any tops.contains = true then { root with stale := true }
        else root) = inner := Option.some.inj known
    by_cases mixed : root.srcs.any tops.contains = true
    · rw [if_yes mixed] at shape
      rw [← shape]
    · rw [if_no mixed] at shape
      rw [← shape]

theorem focused_known {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {k : Nat}
    {root : Root} (other : k ≠ c.next) (out : k ∉ tops) (known : c.root k = some root) :
    ∃ inner, (c.focused r tops s).root k = some inner ∧ inner.alive = root.alive ∧
      inner.shape = root.shape ∧ inner.lent = root.lent ∧ inner.frozen = root.frozen := by
  have top : ¬tops.contains k = true := fun top => out (has_iff.mp top)
  by_cases mixed : root.srcs.any tops.contains = true
  · refine ⟨{ root with stale := true }, ?_, rfl, rfl, rfl, rfl⟩
    dsimp only [Check.focused]
    rw [if_no other, if_no top, known]
    show some (if root.srcs.any tops.contains = true then _ else _) = _
    rw [if_yes mixed]
  · refine ⟨root, ?_, rfl, rfl, rfl, rfl⟩
    dsimp only [Check.focused]
    rw [if_no other, if_no top, known]
    show some (if root.srcs.any tops.contains = true then _ else _) = _
    rw [if_no mixed]

theorem focused_absent {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {k : Nat}
    (other : k ≠ c.next) (known : c.root k = none) : (c.focused r tops s).root k = none := by
  dsimp only [Check.focused]
  rw [if_no other]
  by_cases top : tops.contains k = true
  · rw [if_yes top]
  · rw [if_no top, known]
    rfl

/-- A register that points at an old root in the state the call is judged in points at it
in the state of the caller. -/
theorem focused_seen_old {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {a k : Nat}
    (is : (c.focused r tops s).seen a = .root k) (other : k ≠ c.next) :
    c.seen a = .root k := by
  dsimp only [Check.focused] at is
  by_cases here : a = r
  · rw [if_yes here] at is
    cases is
    exact absurd rfl other
  · rw [if_no here] at is
    cases seen : c.seen a with
    | null => rw [seen] at is; cases is
    | plain => rw [seen] at is; cases is
    | gone => rw [seen] at is; cases is
    | root j =>
      rw [seen] at is
      dsimp only at is
      by_cases top : tops.contains j = true
      · rw [if_yes top] at is
        cases is
      · rw [if_no top] at is
        exact is
    | item names u =>
      rw [seen] at is
      dsimp only at is
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed] at is
        cases is
      · rw [if_no mixed] at is
        cases is
    | loose names u =>
      rw [seen] at is
      dsimp only at is
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed] at is
        cases is
      · rw [if_no mixed] at is
        cases is

/-- A register that points at an old root or into its value in the state the call is
judged in does so in the state of the caller. -/
theorem focused_points {c : Check} {r : Nat} {tops : List Nat} {s : Shape}
    {a k : Nat} (is : ((c.focused r tops s).seen a).points k = true)
    (other : k ≠ c.next) : (c.seen a).points k = true := by
  dsimp only [Check.focused] at is
  by_cases here : a = r
  · rw [if_yes here] at is
    simp only [Seen.points, beq_iff_eq] at is
    exact absurd is.symm other
  · rw [if_no here] at is
    cases seen : c.seen a with
    | null => rw [seen] at is; exact is
    | plain => rw [seen] at is; exact is
    | gone => rw [seen] at is; exact is
    | root j =>
      rw [seen] at is
      dsimp only at is
      by_cases top : tops.contains j = true
      · rw [if_yes top] at is
        cases is
      · rw [if_no top] at is
        exact is
    | item names u =>
      rw [seen] at is
      dsimp only at is
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed] at is
        cases is
      · rw [if_no mixed] at is
        exact is
    | loose names u =>
      rw [seen] at is
      dsimp only at is
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed] at is
        cases is
      · rw [if_no mixed] at is
        exact is

/-- Only the register of the block points at the root the block is held for. -/
theorem focused_seen_new {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {a : Nat}
    (is : (c.focused r tops s).seen a = .root c.next)
    (bound : ∀ k, c.seen a = .root k → k < c.next) : a = r := by
  apply Classical.byContradiction
  intro here
  exact Nat.lt_irrefl _ (bound _ (focused_seen_old is (fun same => here (by
    dsimp only [Check.focused] at is
    rw [if_no here] at is
    cases seen : c.seen a with
    | null => rw [seen] at is; cases is
    | plain => rw [seen] at is; cases is
    | gone => rw [seen] at is; cases is
    | root j =>
      rw [seen] at is
      dsimp only at is
      by_cases top : tops.contains j = true
      · rw [if_yes top] at is
        cases is
      · rw [if_no top] at is
        cases is
        exact absurd (bound _ seen) (Nat.lt_irrefl _)
    | item names u =>
      rw [seen] at is
      dsimp only at is
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed] at is
        cases is
      · rw [if_no mixed] at is
        cases is
    | loose names u =>
      rw [seen] at is
      dsimp only at is
      by_cases mixed : names.any tops.contains = true
      · rw [if_yes mixed] at is
        cases is
      · rw [if_no mixed] at is
        cases is))))

/-- A register that is passed only to be read is read by every parameter it is passed
for. -/
theorem readOnly_at {r : Nat} : ∀ {params : List Param} {args : List Nat} {i : Nat}
    {param : Param}, readOnly params args r = true → args[i]? = some r →
    params[i]? = some param → param.pass = .read
  | [], _, _, _, _, _, at_param => by simp at at_param
  | _ :: _, [], _, _, _, at_arg, _ => by simp at at_arg
  | first :: params, a :: args, 0, param, reads, at_arg, at_param => by
    simp only [List.getElem?_cons_zero, Option.some.injEq] at at_arg at_param
    subst at_arg
    subst at_param
    unfold Check.readOnly at reads
    simp only [List.zip_cons_cons, List.all_cons, Bool.and_eq_true, Bool.or_eq_true,
      bne_iff_ne, beq_iff_eq] at reads
    rcases reads.1 with differ | read
    · exact absurd rfl differ
    · exact read
  | first :: params, a :: args, i + 1, param, reads, at_arg, at_param => by
    simp only [List.getElem?_cons_succ] at at_arg at_param
    refine readOnly_at ?_ at_arg at_param
    unfold Check.readOnly at reads ⊢
    simp only [List.zip_cons_cons, List.all_cons, Bool.and_eq_true] at reads
    exact reads.2

/-- A register that is never passed to be taken is not taken by any parameter it is passed
for. -/
theorem notGiven_at {r : Nat} : ∀ {params : List Param} {args : List Nat} {i : Nat}
    {param : Param}, notGiven params args r = true → args[i]? = some r →
    params[i]? = some param → param.pass ≠ .own
  | [], _, _, _, _, _, at_param => by simp at at_param
  | _ :: _, [], _, _, _, at_arg, _ => by simp at at_arg
  | first :: params, a :: args, 0, param, given, at_arg, at_param => by
    simp only [List.getElem?_cons_zero, Option.some.injEq] at at_arg at_param
    subst at_arg
    subst at_param
    unfold Check.notGiven at given
    simp only [List.zip_cons_cons, List.all_cons, Bool.and_eq_true, Bool.or_eq_true,
      bne_iff_ne] at given
    rcases given.1 with differ | kept
    · exact absurd rfl differ
    · exact kept
  | first :: params, a :: args, i + 1, param, given, at_arg, at_param => by
    simp only [List.getElem?_cons_succ] at at_arg at_param
    refine notGiven_at ?_ at_arg at_param
    unfold Check.notGiven at given ⊢
    simp only [List.zip_cons_cons, List.all_cons, Bool.and_eq_true] at given
    exact given.2

/-- What the check asked before it lent a block inside a value for a change. -/
theorem lendable_some {c : Check} {params : List Param} {args : List Nat} {r n : Nat}
    {tops : List Nat} {s : Shape} (may : c.lendable params args r tops s = some n) :
    tops = [n] ∧ (∃ root, c.root n = some root ∧ root.alive = true ∧ root.frozen = false) ∧
      s.hasLooks = false ∧ s.still = false ∧ notGiven params args r = true := by
  cases tops with
  | nil => simp [Check.lendable] at may
  | cons k rest =>
    cases rest with
    | cons j more => simp [Check.lendable] at may
    | nil =>
      have may : (if ((match c.root k with
          | some root => root.alive && !root.frozen
          | none => false) && !s.hasLooks && !s.still && notGiven params args r &&
          !readOnly params args r) = true then some k
          else none) = some n := may
      by_cases fine : ((match c.root k with
          | some root => root.alive && !root.frozen
          | none => false) && !s.hasLooks && !s.still && notGiven params args r &&
          !readOnly params args r) = true
      · rw [if_yes fine] at may
        cases may
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at fine
        obtain ⟨⟨⟨⟨root_fine, plain⟩, unfixed⟩, given⟩, _⟩ := fine
        refine ⟨rfl, ?_, plain, unfixed, given⟩
        cases known : c.root n with
        | none =>
          rw [known] at root_fine
          cases root_fine
        | some root =>
          rw [known] at root_fine
          simp only [Bool.and_eq_true, Bool.not_eq_true'] at root_fine
          exact ⟨root, rfl, root_fine.1, root_fine.2⟩
      · rw [if_no fine] at may
        cases may

/-- The frame while the call is judged: the frame of the caller, and what is a part of a
value of one of `tops` and is not under the block. -/
def focusFrame (frame : Blk → Prop) (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (tops : List Nat) (s : Shape) (b : Blk) (x : Blk) : Prop :=
  frame x ∨ ∃ t, tag x = some t ∧ (∃ k ∈ tops, t.top = place k) ∧ ¬∃ u, Under m.cells s b u x

open Classical in
/-- What is lent for a change while the call is judged: the block; and what the caller was
lent, but the roots `tops`. -/
noncomputable def focusGuest (guest : Blk → Option Shape) (place : Nat → Blk)
    (tops : List Nat) (s : Shape) (b : Blk) (x : Blk) : Option Shape :=
  if x = b then some s else if ∃ k ∈ tops, x = place k then none else guest x

open Classical in
/-- The parts of values while the call is judged: what is under the block is a part of
the value of the block, and nothing else of the values of `tops` is a part of a value. -/
noncomputable def focusTag (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (tops : List Nat) (s : Shape) (b : Blk) (level : Nat) (x : Blk) : Option Tag :=
  match tag x with
  | none => none
  | some t =>
    if ∃ k ∈ tops, t.top = place k then
      if ∃ u, Under m.cells s b u x then some ⟨b, t.shape, t.level - level⟩ else none
    else some t

/-- Where the roots are while the call is judged. -/
def focusPlace (place : Nat → Blk) (c : Check) (b : Blk) (k : Nat) : Blk :=
  if k = c.next then b else place k

section Ghosts

variable {place : Nat → Blk} {tag : Blk → Option Tag} {m : Machine} {tops : List Nat}
  {s : Shape} {b x : Blk} {level : Nat}

open Classical in
theorem focusGuest_at : focusGuest guest place tops s b b = some s := by
  unfold focusGuest
  rw [if_yes rfl]

open Classical in
theorem focusGuest_off (other : x ≠ b) (off : ¬∃ k ∈ tops, x = place k) :
    focusGuest guest place tops s b x = guest x := by
  unfold focusGuest
  rw [if_no other, if_no off]

open Classical in
theorem focusGuest_out {form : Shape} (other : x ≠ b)
    (lent : focusGuest guest place tops s b x = some form) : guest x = some form := by
  unfold focusGuest at lent
  rw [if_no other] at lent
  by_cases on : ∃ k ∈ tops, x = place k
  · rw [if_yes on] at lent
    cases lent
  · rw [if_no on] at lent
    exact lent

open Classical in
theorem focusTag_in {t : Tag} (known : tag x = some t) (on : ∃ k ∈ tops, t.top = place k)
    (under : ∃ u, Under m.cells s b u x) :
    focusTag place tag m tops s b level x = some ⟨b, t.shape, t.level - level⟩ := by
  unfold focusTag
  rw [known]
  dsimp only
  rw [if_yes on, if_yes under]

open Classical in
theorem focusTag_off {t : Tag} (known : tag x = some t) (off : ¬∃ k ∈ tops, t.top = place k) :
    focusTag place tag m tops s b level x = some t := by
  unfold focusTag
  rw [known]
  dsimp only
  rw [if_no off]

open Classical in
theorem focusTag_some {inner : Tag}
    (held : focusTag place tag m tops s b level x = some inner) :
    ∃ t, tag x = some t ∧ inner.shape = t.shape ∧
      (((∃ k ∈ tops, t.top = place k) ∧ (∃ u, Under m.cells s b u x) ∧ inner.top = b ∧
          inner.level = t.level - level) ∨
        ((¬∃ k ∈ tops, t.top = place k) ∧ inner = t)) := by
  unfold focusTag at held
  cases known : tag x with
  | none =>
    rw [known] at held
    cases held
  | some t =>
    rw [known] at held
    dsimp only at held
    by_cases on : ∃ k ∈ tops, t.top = place k
    · rw [if_yes on] at held
      by_cases under : ∃ u, Under m.cells s b u x
      · rw [if_yes under] at held
        cases held
        exact ⟨t, rfl, rfl, Or.inl ⟨on, under, rfl, rfl⟩⟩
      · rw [if_no under] at held
        cases held
    · rw [if_no on] at held
      cases held
      exact ⟨_, rfl, rfl, Or.inr ⟨on, rfl⟩⟩

end Ghosts

section Focus

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {tops : List Nat}

/-- A root at the block of one of `tops` is one of `tops`. -/
theorem Fits.top_one (fits : Fits frame guest origin place tag c m)
    (living : ∀ t ∈ tops, c.Live t)
    (soft : ∀ t ∈ tops, ∀ root, c.root t = some root → root.frozen = false) {n : Nat}
    {root : Root} (known : c.root n = some root)
    {k : Nat} (among : k ∈ tops) (same : place n = place k) : n ∈ tops := by
  obtain ⟨other, found, _⟩ := living k among
  rw [(fits.one k n other root found known same.symm (soft k among other found)).symm]
  exact among

/-- A root that is none of `tops` is not at a block inside a value of one of `tops`. -/
theorem Fits.off_part (fits : Fits frame guest origin place tag c m)
    (living : ∀ t ∈ tops, c.Live t)
    (soft : ∀ t ∈ tops, ∀ root, c.root t = some root → root.frozen = false) {b : Blk}
    {tb : Tag} (known_b : tag b = some tb)
    (on_b : ∃ k ∈ tops, tb.top = place k) {k : Nat} {root : Root}
    (known : c.root k = some root) (out : k ∉ tops)
    (loose : tb.shape.still = false ∨ root.frozen = false) : place k ≠ b := by
  intro same
  obtain ⟨k0, among0, top_b⟩ := on_b
  by_cases alive : root.alive = true
  · have soft_k : root.frozen = false := by
      rcases fits.tagged_kind known_b known same with free | ⟨frozen, _, shape, pinned⟩
      · exact free
      · rcases loose with unfixed | free
        · rw [shape, pinned.1] at unfixed
          cases unfixed
        · exact free
    have top_tag := fits.roots k root known alive soft_k
    rw [same, known_b] at top_tag
    cases top_tag
    exact out (fits.top_one living soft known among0 (same.trans top_b))
  · have dead := fits.alive k root known
    rw [same, (fits.tops b tb known_b).1] at dead
    exact alive dead.symm

/-- Two parts of values with a common part under them: one is under the other. -/
theorem Forest.meet {tag : Blk → Option Tag} {cells : Blk → Nat → List Blk} {size : Blk → Nat}
    (forest : Forest tag cells size) {b y : Blk} {tb ty : Tag} (known_b : tag b = some tb)
    (known_y : tag y = some ty) {u v : Shape} {z : Blk}
    (from_b : Under cells tb.shape b u z) (from_y : Under cells ty.shape y v z) :
    (∃ w, Under cells tb.shape b w y) ∨ ∃ w, Under cells ty.shape y w b := by
  induction from_b generalizing v with
  | self => exact Or.inr ⟨_, from_y⟩
  | down above part inside ih =>
    cases from_y with
    | self => exact Or.inl ⟨_, .down above part inside⟩
    | down above' part' inside' =>
      obtain ⟨tx, known_x, shape_x, _⟩ := forest.under known_b above
      obtain ⟨tx', known_x', shape_x', _⟩ := forest.under known_y above'
      have one := forest.sole _ _ tx tx' _ _ _ _ _ known_x known_x' (shape_x ▸ part)
        (shape_x' ▸ part') inside inside'
      exact ih (one.1 ▸ above')

/-- A way through fixed parts from the block of a root to a block under a part of its value
goes through that part: the block is reached through fixed parts from the part. -/
theorem Fits.firm_under (fits : Fits frame guest origin place tag c m) {n : Nat}
    {top : Root} (known_n : c.root n = some top) (alive_n : top.alive = true)
    (soft : top.frozen = false) {b : Blk} {tb : Tag} (known_b : tag b = some tb) {s : Shape}
    {y : Blk} (way : Firm m.cells top.shape (place n) s y)
    (under : ∃ v, Under m.cells tb.shape b v y) : Firm m.cells tb.shape b s y := by
  have root_tag := fits.roots n top known_n alive_n soft
  induction way with
  | self =>
    obtain ⟨v, under⟩ := under
    obtain ⟨t, found, _, _, deeper, only⟩ := fits.forest.under known_b under
    rw [root_tag] at found
    cases found
    have here : place n = b := only (Nat.le_antisymm deeper (Nat.zero_le _)).symm
    have shape_b : tb.shape = top.shape := by
      have tag_b := root_tag
      rw [here, known_b] at tag_b
      exact congrArg Tag.shape (Option.some.inj tag_b)
    rw [shape_b, ← here]
    exact .self
  | @down t0 u0 x0 y0 i0 above fixed part inside ih =>
    obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.firm_tag known_n alive_n soft above
    obtain ⟨v, under⟩ := under
    have kid := (fits.down x0 tx i0 u0 known_x (shape_x ▸ part)).2 y0 inside
    cases under with
    | self =>
      rw [known_b] at kid
      have shape_b := congrArg Tag.shape (Option.some.inj kid)
      simp only at shape_b
      rw [shape_b]
      exact .self
    | down above' part' inside' =>
      obtain ⟨tz, known_z, shape_z, _⟩ := fits.forest.under known_b above'
      have one := fits.sole _ _ tx tz _ _ _ _ _ known_x known_z (shape_x ▸ part)
        (shape_z ▸ part') inside inside'
      exact .down (ih ⟨_, one.1 ▸ above'⟩) fixed part inside

/-- A block that sits in a fixed part inside a value the function was lent, while a call is
judged with a block inside a value lent: the block and what is under it are out of reach,
or the block sits in a fixed part under the block that is lent. The block that is lent has
a part that is not fixed, so it is not such a block and is not under one. -/
theorem Fits.pinned_focus (fits : Fits frame guest origin place tag c m)
    (living : ∀ t ∈ tops, c.Live t)
    (soft : ∀ t ∈ tops, ∀ root, c.root t = some root → root.frozen = false) {b : Blk}
    {tb : Tag} (known_b : tag b = some tb) (on_b : ∃ k ∈ tops, tb.top = place k)
    (loose : tb.shape.still = false) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) :
    (∀ u z, Under m.cells s y u z → focusFrame frame place tag m tops tb.shape b z) ∨
      Pinned (focusGuest guest place tops tb.shape b) m.cells s y := by
  obtain ⟨j, root, t, x, i, found, alive, soft_j, _, guest_j, way, fixed, part, inside⟩ :=
    fits.pin_root pinned
  obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.firm_tag found alive soft_j way
  have known_y := (fits.down x tx i s known_x (shape_x ▸ part)).2 y inside
  by_cases among : j ∈ tops
  case neg =>
    have other : place j ≠ b :=
      fits.off_part living soft known_b on_b found among (Or.inr soft_j)
    have off : ¬∃ k ∈ tops, place j = place k := by
      rintro ⟨k, among_k, same⟩
      obtain ⟨root_k, found_k, _⟩ := living k among_k
      exact among (fits.one j k root root_k found found_k same soft_j ▸ among_k)
    exact Or.inr ⟨pinned.1, place j, root.shape, t, x, i,
      (focusGuest_off other off).trans guest_j, way, fixed, part, inside⟩
  by_cases under_y : ∃ v, Under m.cells tb.shape b v y
  · obtain ⟨v, under⟩ := under_y
    cases under with
    | self =>
      rw [known_b] at known_y
      have shape_b := congrArg Tag.shape (Option.some.inj known_y)
      simp only at shape_b
      rw [shape_b, pinned.1] at loose
      cases loose
    | down above' part' inside' =>
      obtain ⟨tz, known_z, shape_z, _⟩ := fits.forest.under known_b above'
      have one := fits.sole _ _ tx tz _ _ _ _ _ known_x known_z (shape_x ▸ part)
        (shape_z ▸ part') inside inside'
      exact Or.inr ⟨pinned.1, b, tb.shape, t, x, i, focusGuest_at,
        fits.firm_under found alive soft_j known_b way ⟨_, one.1 ▸ above'⟩, fixed, part,
        inside⟩
  · refine Or.inl fun u z below => ?_
    obtain ⟨tz, known_z, _, top_z, _⟩ := fits.forest.under known_y below
    refine Or.inr ⟨tz, known_z, ⟨j, among, top_z.trans top_x⟩, ?_⟩
    rintro ⟨w, under_z⟩
    rcases fits.forest.meet known_b known_y under_z below with on_b' | ⟨w', under_b⟩
    · exact under_y on_b'
    · obtain ⟨tb', known_b', shape_b', _⟩ := fits.forest.under known_y under_b
      rw [known_b] at known_b'
      cases known_b'
      have fixed_all := (under_b.firm_of_still pinned.1).2
      rw [← shape_b', loose] at fixed_all
      cases fixed_all

/-- The state the call is judged in describes the machine: the block is a root that is
lent for a change, and the rest of the values of `tops` is out of reach. -/
theorem Fits.focused (fits : Fits frame guest origin place tag c m) {r : Nat} {b : Blk}
    {tb : Tag} (living : ∀ t ∈ tops, c.Live t)
    (soft : ∀ t ∈ tops, ∀ root, c.root t = some root → root.frozen = false)
    (value : m.reg r = .ptr b)
    (known_b : tag b = some tb) (on_b : ∃ k ∈ tops, tb.top = place k)
    (unfixed : tb.shape.still = false) :
    Fits (focusFrame frame place tag m tops tb.shape b)
      (focusGuest guest place tops tb.shape b) origin (focusPlace place c b)
      (focusTag place tag m tops tb.shape b tb.level) (c.focused r tops tb.shape) m := by
  have apart : ∀ {k : Nat} {root : Root}, c.root k = some root → k ∉ tops → place k ≠ b :=
    fun known out => fits.off_part living soft known_b on_b known out (Or.inl unfixed)
  obtain ⟨k0, among0, top_b⟩ := on_b
  obtain ⟨root0, found0, alive0⟩ := living k0 among0
  have below : ∀ {u : Shape} {x : Blk}, Under m.cells tb.shape b u x →
      ∃ t, tag x = some t ∧ t.shape = u ∧ t.top = tb.top ∧ tb.level ≤ t.level ∧
        (t.level = tb.level → x = b) :=
    fun under => fits.forest.under known_b under
  have tag_in : ∀ {x : Blk} {t : Tag} {u : Shape}, tag x = some t →
      Under m.cells tb.shape b u x →
      focusTag place tag m tops tb.shape b tb.level x =
        some ⟨b, t.shape, t.level - tb.level⟩ := by
    intro x t u known under
    obtain ⟨t', known', _, top, _⟩ := below under
    rw [known] at known'
    cases known'
    exact focusTag_in known ⟨k0, among0, top.trans top_b⟩ ⟨u, under⟩
  have inside_keep : ∀ {names : List Nat} {u : Shape} {y : Blk},
      (∀ t ∈ names, t < c.next) → ¬names.any tops.contains = true →
      Inside place tag c m.cells names u y →
      Inside (focusPlace place c b) (focusTag place tag m tops tb.shape b tb.level)
        (c.focused r tops tb.shape) m.cells names u y := by
    intro names u y low mixed inside living_inner
    have live_old : ∀ t ∈ names, c.Live t := by
      intro t among
      obtain ⟨inner, known, alive⟩ := living_inner t among
      rcases focused_root known with ⟨new, _⟩ | ⟨_, _, root, found, same_alive, _⟩
      · exact absurd new (Nat.ne_of_lt (low t among))
      · exact ⟨root, found, same_alive ▸ alive⟩
    obtain ⟨t, among, within⟩ := inside live_old
    obtain ⟨root_t, found_t, _⟩ := live_old t among
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known, shape, top⟩ | ⟨view, found_v, frozen_v, under⟩
    · have off : ¬∃ k ∈ tops, tg.top = place k := by
        rintro ⟨k, among_k, same⟩
        exact mixed (any_has.mpr ⟨t, among,
          fits.top_one living soft found_t among_k (top.symm.trans same)⟩)
      refine Or.inl ⟨tg, focusTag_off known off, shape, ?_⟩
      unfold focusPlace
      rw [if_no (Nat.ne_of_lt (low t among))]
      exact top
    · have out : t ∉ tops := fun top => mixed (any_has.mpr ⟨t, among, top⟩)
      obtain ⟨kept, known_kept, _, same_shape, _, same_frozen⟩ :=
        focused_known (r := r) (s := tb.shape) (Nat.ne_of_lt (low t among)) out found_v
      refine Or.inr ⟨kept, known_kept, same_frozen.trans frozen_v, ?_⟩
      unfold focusPlace
      rw [if_no (Nat.ne_of_lt (low t among)), same_shape]
      exact under
  constructor
  case unseen =>
    intro n far
    have far' : c.next + 1 ≤ n := far
    dsimp only [Check.focused]
    rw [if_no (by omega)]
    by_cases top : tops.contains n = true
    · rw [if_yes top]
    · rw [if_no top, fits.unseen n (by omega)]
      rfl
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro n inner known
    unfold focusPlace
    rcases focused_root known with ⟨new, _⟩ | ⟨other, _, root, found, _⟩
    · rw [if_yes new]
      exact fits.tag_low known_b
    · rw [if_no other]
      exact fits.low n root found
  case twin =>
    intro n k rn rk known_n known_k soft_n soft_k same
    unfold focusPlace at same
    rcases focused_root known_n with ⟨new_n, _⟩ |
      ⟨old_n, out_n, root_n, found_n, _, _, _, frozen_n, _⟩
    · rcases focused_root known_k with ⟨new_k, _⟩ | ⟨old_k, out_k, root_k, found_k, _⟩
      · rw [new_n, new_k]
      · rw [if_yes new_n, if_no old_k] at same
        exact absurd same.symm (apart found_k out_k)
    · rcases focused_root known_k with ⟨new_k, _⟩ | ⟨old_k, out_k, root_k, found_k, _⟩
      · rw [if_no old_n, if_yes new_k] at same
        exact absurd same (apart found_n out_n)
      · rw [if_no old_n, if_no old_k] at same
        exact fits.one n k root_n root_k found_n found_k same (frozen_n.symm.trans soft_n)
  case regs =>
    intro x
    dsimp only [Check.focused]
    by_cases here : x = r
    · rw [if_yes here, here]
      refine ⟨Nat.lt_succ_self _, ?_⟩
      unfold focusPlace
      rw [if_yes rfl]
      exact value
    · rw [if_no here]
      have old := fits.regs x
      cases seen_x : c.seen x with
      | null =>
        rw [seen_x] at old
        exact old
      | plain =>
        rw [seen_x] at old
        exact old
      | gone => trivial
      | root k =>
        rw [seen_x] at old
        dsimp only
        by_cases top : tops.contains k = true
        · rw [if_yes top]
          trivial
        · rw [if_no top]
          refine ⟨Nat.lt_succ_of_lt old.1, ?_⟩
          unfold focusPlace
          rw [if_no (Nat.ne_of_lt old.1)]
          exact old.2
      | item names u =>
        rw [seen_x] at old
        dsimp only
        by_cases mixed : names.any tops.contains = true
        · rw [if_yes mixed]
          trivial
        · rw [if_no mixed]
          obtain ⟨low, y, at_y, inside⟩ := old
          exact ⟨fun t among => Nat.lt_succ_of_lt (low t among), y, at_y,
            inside_keep low mixed inside⟩
      | loose names u =>
        rw [seen_x] at old
        dsimp only
        by_cases mixed : names.any tops.contains = true
        · rw [if_yes mixed]
          trivial
        · rw [if_no mixed]
          obtain ⟨low, either⟩ := old
          refine ⟨fun t among => Nat.lt_succ_of_lt (low t among), ?_⟩
          rcases either with hollow | ⟨y, at_y, inside⟩
          · exact Or.inl hollow
          · exact Or.inr ⟨y, at_y, inside_keep low mixed inside⟩
  case alive =>
    intro n inner known
    unfold focusPlace
    rcases focused_root known with ⟨new, shape⟩ | ⟨old, _, root, found, same_alive, _⟩
    · rw [if_yes new, shape]
      exact (fits.tops b tb known_b).1
    · rw [if_no old, same_alive]
      exact fits.alive n root found
  case roots =>
    intro n inner known alive soft_inner
    unfold focusPlace
    rcases focused_root known with ⟨new, shape⟩ |
      ⟨old, out, root, found, same_alive, same_shape, _, same_frozen, _⟩
    · rw [if_yes new, shape, tag_in known_b .self, Nat.sub_self]
    · rw [if_no old, same_shape]
      have top_tag := fits.roots n root found (same_alive ▸ alive)
        (same_frozen.symm.trans soft_inner)
      refine focusTag_off top_tag ?_
      rintro ⟨k, among, same⟩
      exact out (fits.top_one living soft found among same)
  case tops =>
    intro x inner known
    obtain ⟨t, was, same_shape, either⟩ := focusTag_some known
    obtain ⟨alive, unframed, at_top, n, live_n, here⟩ := fits.tops x t was
    rcases either with ⟨_, under, top_inner, level_inner⟩ | ⟨off, same⟩
    · refine ⟨alive, ?_, ?_, c.next, ⟨_, focused_new, rfl⟩, ?_⟩
      · intro framed
        rcases framed with framed | ⟨t', known', _, out⟩
        · exact unframed framed
        · exact out under
      · intro level
        obtain ⟨u, under_u⟩ := under
        obtain ⟨t', known', _, _, deeper, only⟩ := below under_u
        rw [was] at known'
        cases known'
        rw [top_inner]
        exact only (by omega)
      · unfold focusPlace
        rw [if_yes rfl, top_inner]
    · subst same
      obtain ⟨root_n, found_n, alive_n⟩ := live_n
      have out_n : n ∉ tops := fun among => off ⟨n, among, here.symm⟩
      have other : n ≠ c.next := Nat.ne_of_lt (fits.known_lt found_n)
      obtain ⟨kept, known_kept, same_alive, _⟩ :=
        focused_known (r := r) (s := tb.shape) other out_n found_n
      refine ⟨alive, ?_, at_top, n, ⟨kept, known_kept, same_alive.trans alive_n⟩, ?_⟩
      · intro framed
        rcases framed with framed | ⟨t', known', on, _⟩
        · exact unframed framed
        · rw [was] at known'
          cases known'
          exact off on
      · unfold focusPlace
        rw [if_no other]
        exact here
  case down =>
    intro x inner i u known own
    obtain ⟨t, was, same_shape, either⟩ := focusTag_some known
    rw [same_shape] at own
    obtain ⟨nodup, kids⟩ := fits.down x t i u was own
    refine ⟨nodup, fun y inside => ?_⟩
    have kid := kids y inside
    rcases either with ⟨_, ⟨w, under⟩, top_inner, level_inner⟩ | ⟨off, same⟩
    · obtain ⟨t', known', shape', _, deeper, _⟩ := below under
      rw [was] at known'
      cases known'
      have deeper_y : Under m.cells tb.shape b u y := .down under (shape' ▸ own) inside
      rw [tag_in kid deeper_y, top_inner, level_inner]
      have level : t.level + 1 - tb.level = t.level - tb.level + 1 := by omega
      show some (⟨b, u, t.level + 1 - tb.level⟩ : Tag) = _
      rw [level]
    · subst same
      exact focusTag_off kid off
  case sole =>
    intro x x' inner inner' i i' u u' y known known' own own' inside inside'
    obtain ⟨t, was, same_shape, _⟩ := focusTag_some known
    obtain ⟨t', was', same_shape', _⟩ := focusTag_some known'
    exact fits.sole x x' t t' i i' u u' y was was' (same_shape ▸ own) (same_shape' ▸ own')
      inside inside'
  case up =>
    intro y inner known deep
    obtain ⟨t, was, same_shape, either⟩ := focusTag_some known
    rcases either with ⟨_, ⟨w, under⟩, top_inner, level_inner⟩ | ⟨off, same⟩
    · obtain ⟨ty, known_y, _, _, deeper_y, _⟩ := below under
      rw [was] at known_y
      cases known_y
      have deep_old : t.level ≠ 0 := by omega
      obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ := fits.up y t was deep_old
      have under_x : ∃ v, Under m.cells tb.shape b v x := by
        cases under with
        | self =>
          rw [known_b] at was
          cases was
          omega
        | down above' part' inside' =>
          obtain ⟨tx', known_x', shape_x', _⟩ := below above'
          have same := (fits.sole _ _ tx tx' _ _ _ _ _ known_x known_x' part
            (shape_x' ▸ part') inside inside').1
          exact ⟨_, same ▸ above'⟩
      obtain ⟨v, under_v⟩ := under_x
      obtain ⟨tx', known_x', _, _, deeper_x, _⟩ := below under_v
      rw [known_x] at known_x'
      cases known_x'
      refine ⟨x, _, i, tag_in known_x under_v, top_inner.symm, ?_, ?_, inside⟩
      · show tx.level - tb.level + 1 = inner.level
        omega
      · show tx.shape.part i = some (.own inner.shape)
        rw [same_shape]
        exact part
    · subst same
      obtain ⟨x, tx, i, known_x, same_top, above, part, inside⟩ := fits.up y inner was deep
      exact ⟨x, tx, i, focusTag_off known_x (by rw [same_top]; exact off), same_top, above,
        part, inside⟩
  case owned =>
    intro x alive unframed
    have not_outer : ¬frame x := fun framed => unframed (Or.inl framed)
    obtain ⟨t, known⟩ := fits.owned x alive not_outer
    by_cases on : ∃ k ∈ tops, t.top = place k
    · by_cases under : ∃ u, Under m.cells tb.shape b u x
      · obtain ⟨u, under_u⟩ := under
        exact ⟨_, tag_in known under_u⟩
      · exact absurd (Or.inr ⟨t, known, on, under⟩) unframed
    · exact ⟨t, focusTag_off known on⟩
  case srcs =>
    intro n inner known j among
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨_, _, root, found, _, _, _, _, _, _, same_srcs, _⟩
    · rw [shape] at among
      obtain ⟨t, _, root_t, found_t, inside⟩ := mem_lookedBy.mp among
      exact Nat.lt_succ_of_lt (fits.srcs t root_t found_t j inside)
    · rw [same_srcs] at among
      exact Nat.lt_succ_of_lt (fits.srcs n root found j among)
  case looks =>
    intro x inner i u n holder known look found_n here sound y inside
    obtain ⟨t, was, same_shape, either⟩ := focusTag_some known
    rw [same_shape] at look
    unfold focusPlace at here
    rcases focused_root found_n with ⟨new, shape⟩ |
      ⟨old, out, root, found, _, _, _, _, _, _, same_srcs, clean⟩
    · rw [if_yes new] at here
      rw [shape] at sound
      rw [shape]
      have top_x : t.top = tb.top := by
        rcases either with ⟨_, ⟨w, under⟩, _⟩ | ⟨off, same⟩
        · obtain ⟨t', known', _, top, _⟩ := below under
          rw [was] at known'
          cases known'
          exact top
        · subst same
          obtain ⟨_, _, _, k, ⟨rk, found_k, alive_k⟩, here_k⟩ := fits.tops x inner was
          have top_tag := fits.roots k rk found_k alive_k (fits.top_soft was found_k here_k)
          rw [here_k, ← here, known_b] at top_tag
          cases top_tag
          exact here.symm
      obtain ⟨stale0, apart0⟩ := dim_false sound among0 found0
      have old := fits.looks x t i u k0 root0 was look found0
        (top_b.symm.trans top_x.symm) stale0 y inside
      have kept := inside_keep (fun j among => fits.srcs k0 root0 found0 j among)
        (fun mixed => by
          obtain ⟨j, among_j, top⟩ := any_has.mp mixed
          exact apart0 j among_j top) old
      exact kept.wider fun j among => mem_lookedBy.mpr ⟨k0, among0, root0, found0, among⟩
    · rw [if_no old] at here
      obtain ⟨stale_off, apart_srcs⟩ := clean sound
      have same : inner = t := by
        rcases either with ⟨_, _, top_inner, _⟩ | ⟨_, same⟩
        · exact absurd (here.trans top_inner) (apart found out)
        · exact same
      subst same
      rw [same_srcs]
      exact inside_keep (fun j among => fits.srcs n root found j among)
        (fun mixed => by
          obtain ⟨j, among_j, top⟩ := any_has.mp mixed
          exact apart_srcs j among_j top)
        (fits.looks x inner i u n root was look found here stale_off y inside)
  case sized =>
    intro x inner known
    obtain ⟨t, was, same_shape, _⟩ := focusTag_some known
    rw [same_shape]
    exact fits.sized x t was
  case choice =>
    intro x inner known
    obtain ⟨t, was, same_shape, _⟩ := focusTag_some known
    rw [same_shape]
    exact fits.choice x t was
  case choices =>
    intro n inner u y known frozen_inner under
    unfold focusPlace at under
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨old, _, root, found, _, same_shape, _, same_frozen, _⟩
    · rw [shape] at frozen_inner
      cases frozen_inner
    · rw [if_no old, same_shape] at under
      exact fits.choices n root u y found (same_frozen.symm.trans frozen_inner) under
  case empties =>
    intro n inner known alive soft_n e among
    unfold focusPlace
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨old, _, root, found, same_alive, _, _, same_frozen, _, same_empty, _⟩
    · rw [shape] at among
      cases among
    · rw [if_no old]
      exact fits.empties n root found (same_alive ▸ alive) (same_frozen.symm.trans soft_n) e
        (same_empty ▸ among)
  case outside =>
    intro x framed
    rcases framed with framed | ⟨t, known, _⟩
    · exact fits.outside x framed
    · exact fits.tag_low known
  case lents =>
    intro n inner known lent soft_inner
    unfold focusPlace
    rcases focused_root known with ⟨new, _⟩ |
      ⟨old, out, root, found, _, _, same_lent, same_frozen, _⟩
    · rw [if_yes new]
      exact ⟨_, focusGuest_at⟩
    · rw [if_no old]
      obtain ⟨form, is_guest⟩ := fits.lents n root found (same_lent ▸ lent)
        (same_frozen.symm.trans soft_inner)
      refine ⟨form, ?_⟩
      rw [focusGuest_off (apart found out) fun ⟨k, among, same⟩ =>
        out (fits.top_one living soft found among same)]
      exact is_guest
  case guests =>
    intro x shape lent
    by_cases here : x = b
    · rw [here, focusGuest_at] at lent
      cases lent
      refine ⟨c.next, _, focused_new, ?_, rfl, rfl, rfl, rfl⟩
      unfold focusPlace
      rw [if_yes rfl, here]
    · have was := focusGuest_out here lent
      obtain ⟨n, root, known, there, alive, is_lent, same_shape, is_frozen⟩ :=
        fits.guests x shape was
      have other : n ≠ c.next := Nat.ne_of_lt (fits.known_lt known)
      have out : n ∉ tops := by
        intro among
        have on : ∃ k ∈ tops, x = place k := ⟨n, among, there.symm⟩
        unfold focusGuest at lent
        rw [if_no here, if_yes on] at lent
        cases lent
      obtain ⟨kept, known_kept, same_alive, same_form, same_lent, same_frozen⟩ :=
        focused_known (r := r) (s := tb.shape) other out known
      refine ⟨n, kept, known_kept, ?_, same_alive.trans alive, same_lent.trans is_lent,
        same_form.trans same_shape, same_frozen.trans is_frozen⟩
      unfold focusPlace
      rw [if_no other]
      exact there
  case named =>
    intro n inner i known role
    unfold focusPlace
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨old, _, root, found, _, same_shape, _, _, same_param, _⟩
    · rw [shape] at role
      cases role
    · rw [if_no old, same_shape]
      exact fits.named n root i found (same_param ▸ role)
  case views =>
    intro n inner known frozen_inner
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨old, _, root, found, _, same_shape, same_lent, same_frozen, _⟩
    · rw [shape] at frozen_inner
      cases frozen_inner
    · obtain ⟨lent, kinds⟩ := fits.views n root found (same_frozen.symm.trans frozen_inner)
      refine ⟨same_lent.trans lent, ?_⟩
      unfold focusPlace
      rw [if_no old, same_shape]
      rcases kinds with framed | pinned
      · exact Or.inl fun u y under => ⟨Or.inl (framed u y under).1, (framed u y under).2⟩
      · rcases fits.pinned_focus living soft known_b ⟨k0, among0, top_b⟩ unfixed pinned with
          framed | lent_on
        · refine Or.inl fun u y under => ⟨framed u y under, ?_⟩
          obtain ⟨ty, _, _, known_y, shape_y, _⟩ := fits.pin_part pinned under
          exact ⟨(fits.tops y ty known_y).1, shape_y ▸ fits.sized y ty known_y⟩
        · exact Or.inr lent_on
  case gazes =>
    intro n inner u y i s known frozen_inner sound under look z inside
    unfold focusPlace at under
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨old, out, root, found, _, same_shape, _, same_frozen, _, _, same_srcs, clean⟩
    · rw [shape] at frozen_inner
      cases frozen_inner
    · obtain ⟨stale_off, apart_srcs⟩ := clean sound
      rw [if_no old, same_shape] at under
      rw [same_srcs]
      exact inside_keep (fun j among => fits.srcs n root found j among)
        (fun mixed => by
          obtain ⟨j, among_j, top⟩ := any_has.mp mixed
          exact apart_srcs j among_j top)
        (fits.gazes n root u y i s found (same_frozen.symm.trans frozen_inner) stale_off under
          look z inside)
  case firms =>
    refine fits.firms_after ?_
    intro q names u firm seen
    have other : q ≠ r := by
      intro here
      simp [Check.focused, here] at firm
    have was_firm : c.firm q = true := by simpa [Check.focused, other] using firm
    have same_seen : c.seen q = (c.focused r tops tb.shape).seen q := by
      have told : (c.focused r tops tb.shape).seen q =
          match c.seen q with
          | .root k => if tops.contains k then .gone else .root k
          | .item others t => if others.any tops.contains then .gone else .item others t
          | .loose others t => if others.any tops.contains then .gone else .loose others t
          | kept => kept := by
        dsimp only [Check.focused]
        rw [if_no other]
        cases c.seen q <;> rfl
      rw [told] at seen ⊢
      generalize c.seen q = old at seen ⊢
      cases old with
      | null => rfl
      | plain => rfl
      | gone => rfl
      | root k =>
        exfalso
        by_cases is_top : k ∈ tops
        · simp [is_top] at seen
        · simp [is_top] at seen
      | item others t =>
        by_cases mixed : others.any tops.contains = true
        · simp [mixed] at seen
        · simp [mixed]
      | loose others t =>
        by_cases mixed : others.any tops.contains = true
        · simp [mixed] at seen
        · simp [mixed]
    refine ⟨was_firm, same_seen, rfl, ?_⟩
    intro t among root' found' alive'
    have low : t < c.next := by
      have agree := fits.regs q
      rw [same_seen] at agree
      rcases seen with item | loose
      · rw [item] at agree
        exact agree.1 t among
      · rw [loose] at agree
        exact agree.1 t among
    rcases focused_root found' with ⟨new, _⟩ | ⟨old, _, root, found, same_alive, same_shape, _⟩
    · exact absurd new (Nat.ne_of_lt low)
    · refine ⟨root, found, same_alive ▸ alive', same_shape.symm, ?_, fun _ way => way⟩
      unfold focusPlace
      rw [if_no old]
  case notes =>
    refine fits.notes.grown (Nat.le_succ _) ?_ ?_ ?_ ?_
      (fun _ _ _ _ _ _ _ _ _ _ inside => inside)
    · intro x n i found
      dsimp only [Check.focused] at found
      by_cases here : x = r
      · rw [if_yes here] at found
        cases found
      · rw [if_no here] at found
        exact ⟨(Note.way_left found).1, rfl⟩
    · intro x n i found
      dsimp only [Check.focused] at found
      by_cases here : x = r
      · rw [if_yes here] at found
        cases found
      · rw [if_no here] at found
        exact ⟨(Note.came_left found).1, rfl⟩
    · intro n inner low found alive
      rcases focused_root found with ⟨new, _⟩ | ⟨old, _, root, was, same_alive, same_shape, _⟩
      · exact absurd new (Nat.ne_of_lt low)
      · refine ⟨root, was, same_alive ▸ alive, same_shape.symm, ?_, ?_⟩
        · unfold focusPlace
          rw [if_no old]
        · rw [focused_full old found was]
          exact fun _ among => among
    · intro n inner far found
      rcases focused_root found with ⟨_, shape⟩ | ⟨_, _, root, was, _⟩
      · rw [shape]
      · exact (fits.no_far was far).elim

/-- A way through fixed parts from the block of the root, after a call that was judged
with a block inside the value lent: every block on the way is still reached so; and a block
on the way that is under the lent block is reached from it through fixed parts, as the
lent block is from the block of the root. -/
theorem Fits.firm_split (fits : Fits frame guest origin place tag c m) {n : Nat}
    {top : Root} (known_n : c.root n = some top) (alive_n : top.alive = true)
    (soft : top.frozen = false) {b : Blk} {tb : Tag} (known_b : tag b = some tb)
    {after : Machine}
    (kept : Kept (focusFrame frame place tag m [n] tb.shape b)
      (focusGuest guest place [n] tb.shape b) m after) {s : Shape} {y : Blk}
    (way : Firm m.cells top.shape (place n) s y) :
    Firm after.cells top.shape (place n) s y ∧
      ((∃ v, Under m.cells tb.shape b v y) →
        Firm m.cells tb.shape b s y ∧ Firm after.cells top.shape (place n) tb.shape b) := by
  have root_tag := fits.roots n top known_n alive_n soft
  induction way with
  | self =>
    refine ⟨.self, ?_⟩
    rintro ⟨v, under⟩
    obtain ⟨t, found, _, _, deeper, only⟩ := fits.forest.under known_b under
    rw [root_tag] at found
    cases found
    have here : place n = b := only (Nat.le_antisymm deeper (Nat.zero_le _)).symm
    have shape_b : tb.shape = top.shape := by
      have tag_b := root_tag
      rw [here, known_b] at tag_b
      exact congrArg Tag.shape (Option.some.inj tag_b)
    rw [shape_b, ← here]
    exact ⟨.self, .self⟩
  | @down t0 u0 x0 y0 i0 above fixed part inside ih =>
    obtain ⟨reached, inner⟩ := ih
    obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.firm_tag known_n alive_n soft above
    by_cases under_x : ∃ v, Under m.cells tb.shape b v x0
    · obtain ⟨from_b, to_b⟩ := inner under_x
      have longer := Firm.down from_b fixed part inside
      have after_b := kept.firm b tb.shape focusGuest_at _ _ longer
      exact ⟨to_b.trans after_b, fun _ => ⟨longer, to_b⟩⟩
    · have framed : focusFrame frame place tag m [n] tb.shape b x0 :=
        Or.inr ⟨tx, known_x, ⟨n, by simp, top_x⟩, under_x⟩
      have still : y0 ∈ after.cells x0 i0 := by
        rw [kept.cells x0 framed]
        exact inside
      have next := Firm.down reached fixed part still
      refine ⟨next, ?_⟩
      rintro ⟨v, under⟩
      have kid := (fits.down x0 tx i0 u0 known_x (shape_x ▸ part)).2 y0 inside
      cases under with
      | self =>
        rw [known_b] at kid
        have shape_b := congrArg Tag.shape (Option.some.inj kid)
        simp only at shape_b
        rw [shape_b]
        exact ⟨.self, shape_b ▸ next⟩
      | down above' part' inside' =>
        exfalso
        obtain ⟨tz, known_z, shape_z, _⟩ := fits.forest.under known_b above'
        have one := fits.sole _ _ tx tz _ _ _ _ _ known_x known_z (shape_x ▸ part)
          (shape_z ▸ part') inside inside'
        exact under_x ⟨_, one.1 ▸ above'⟩

/-- What the caller may not touch stayed, when what may not be touched while the call is
judged stayed. The root of the value the block is inside is one and is not frozen. -/
theorem Kept.unfocused_lent (fits : Fits frame guest origin place tag c m) {n : Nat}
    {top : Root} (known_n : c.root n = some top) (alive_n : top.alive = true)
    (soft : top.frozen = false) {b : Blk} {tb : Tag} (known_b : tag b = some tb)
    (top_b : tb.top = place n) (unfixed : tb.shape.still = false) {after : Machine}
    (kept : Kept (focusFrame frame place tag m [n] tb.shape b)
      (focusGuest guest place [n] tb.shape b) m after) : Kept frame guest m after := by
  have root_tag := fits.roots n top known_n alive_n soft
  have soft_all : ∀ t ∈ [n], ∀ root, c.root t = some root → root.frozen = false := by
    intro t among root found
    rw [List.mem_singleton.mp among, known_n] at found
    cases found
    exact soft
  -- The block of the root is the block that is lent, or it is out of reach.
  have top_kept : after.alive (place n) = m.alive (place n) := by
    by_cases here : place n = b
    · rw [here]
      exact kept.alive b (Or.inr ⟨_, focusGuest_at⟩)
    · have framed : focusFrame frame place tag m [n] tb.shape b (place n) := by
        refine Or.inr ⟨_, root_tag, ⟨n, by simp, rfl⟩, ?_⟩
        rintro ⟨u, under⟩
        obtain ⟨t, known, _, _, deeper, only⟩ := fits.forest.under known_b under
        rw [root_tag] at known
        cases known
        exact here (only (Nat.le_antisymm deeper (Nat.zero_le _)).symm)
      exact kept.alive _ (Or.inl framed)
  constructor
  case next => exact kept.next
  case alive =>
    intro x quiet
    rcases quiet with framed | ⟨shape, lent⟩
    · exact kept.alive x (Or.inl (Or.inl framed))
    · obtain ⟨k, root, known, there, alive, _, _, soft_k⟩ := fits.guests x shape lent
      by_cases same : k = n
      · rw [← there, same]
        exact top_kept
      · have other : x ≠ b := by
          rw [← there]
          exact fits.off_part (tops := [n]) (fun t among => by
            rw [List.mem_singleton.mp among]
            exact ⟨top, known_n, alive_n⟩) soft_all known_b ⟨n, by simp, top_b⟩ known
            (fun among => same (List.mem_singleton.mp among)) (Or.inr soft_k)
        have off : ¬∃ j ∈ [n], x = place j := by
          rintro ⟨j, among, here⟩
          rw [List.mem_singleton.mp among] at here
          exact same (fits.one k n root top known known_n (there.trans here) soft_k)
        exact kept.alive x (Or.inr ⟨_, (focusGuest_off other off).trans lent⟩)
  case cells =>
    intro x framed
    exact kept.cells x (Or.inl framed)
  case sizes => exact kept.sizes
  case fixed =>
    intro x form lent s y i way fixed_i z inside
    obtain ⟨k, root, known, there, alive, _, shape, soft_k⟩ := fits.guests x form lent
    by_cases same : k = n
    case neg =>
      have other : x ≠ b := by
        rw [← there]
        exact fits.off_part (tops := [n]) (fun t among => by
          rw [List.mem_singleton.mp among]
          exact ⟨top, known_n, alive_n⟩) soft_all known_b ⟨n, by simp, top_b⟩ known
          (fun among => same (List.mem_singleton.mp among)) (Or.inr soft_k)
      have off : ¬∃ j ∈ [n], x = place j := by
        rintro ⟨j, among, here⟩
        rw [List.mem_singleton.mp among] at here
        exact same (fits.one k n root top known known_n (there.trans here) soft_k)
      exact kept.fixed x form ((focusGuest_off other off).trans lent) s y i way fixed_i z inside
    subst same
    rw [known_n] at known
    cases known
    rw [← there, ← shape] at way
    by_cases under_y : ∃ v, Under m.cells tb.shape b v y
    · exact kept.fixed b tb.shape focusGuest_at s y i
        (fits.firm_under known_n alive_n soft known_b way under_y) fixed_i z inside
    · obtain ⟨ty, known_y, _, top_y⟩ := fits.firm_tag known_n alive_n soft way
      rw [kept.cells y (Or.inr ⟨ty, known_y, ⟨_, List.mem_singleton.mpr rfl, top_y⟩, under_y⟩)]
      exact inside
  case still =>
    intro s z pinned
    rcases fits.pinned_focus (tops := [n]) (fun t among => by
        rw [List.mem_singleton.mp among]
        exact ⟨top, known_n, alive_n⟩) soft_all known_b ⟨n, by simp, top_b⟩ unfixed pinned with
      framed | lent_on
    · exact kept.cells z (framed _ _ .self)
    · exact kept.still s z lent_on

end Focus

/-- What a call leaves as it was. `place`, `tag`, `c`, `m` are of before the call, `moved`,
`marks`, `after`, `machine` of after it. -/
structure Stays (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check) (m : Machine)
    (params : List Param) (args : List Nat) (moved : Nat → Blk) (marks : Blk → Option Tag)
    (after : Check) (machine : Machine) : Prop where
  /-- An alive root that is not given away is an alive root at its block. -/
  roots : ∀ k root, c.root k = some root → root.alive = true →
    (∀ (i a : Nat) (param : Param), args[i]? = some a → params[i]? = some param → c.seen a = .root k →
      param.pass ≠ .own) →
    (∃ now, after.root k = some now ∧ now.alive = true ∧ now.shape = root.shape ∧
      now.frozen = root.frozen) ∧ moved k = place k
  /-- The value of an alive root no argument points at or into has the parts it had, and
  they hold what they held. -/
  values : ∀ k root, c.root k = some root → root.alive = true →
    (∀ a ∈ args, (c.seen a).points k = false) → ∀ x t, t.top = place k →
    (tag x = some t → marks x = some t ∧ machine.cells x = m.cells x) ∧
      (marks x = some t → tag x = some t)
  /-- A number that named no root names none. -/
  absent : ∀ k, k < c.next → c.root k = none → after.root k = none
  /-- A root that may only be read was such a root before the call, at its block. -/
  views : ∀ k now, after.root k = some now → now.frozen = true →
    ∃ root, c.root k = some root ∧ root.frozen = true ∧ root.shape = now.shape ∧
      moved k = place k

theorem calm_iff {c : Check} {args : List Nat} {k : Nat} :
    c.calm args k = true ↔ c.Live k ∧ ∀ a ∈ args, (c.seen a).points k = false := by
  unfold Check.calm
  rw [Bool.and_eq_true, live_iff]
  simp

/-- Where the roots are after a call that was judged with a block held for a root: the
roots `tops` are where they were, the rest is where the judged call left it. -/
def unfocusPlace (place : Nat → Blk) (tops : List Nat) (moved : Nat → Blk) (k : Nat) : Blk :=
  if k ∈ tops then place k else moved k

end Tz.Ledger
