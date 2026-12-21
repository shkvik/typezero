import Tz.Ledger.Paths

/-!
A block inside a value as an argument that is read.

The callee wants a whole value for every parameter. When a register points at a block
inside the value of a root, the check holds the block for a root while it judges the call:
the block with all it owns is lent to be read, and the rest of the value it is a part of is
out of reach, like the frame. This file says what the machine looks like from that state,
and proves that the state describes the machine when the state of the caller does.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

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
        { alive := true, shape := s, lent := true, frozen := true, srcs := c.lookedBy tops
          stale := c.dim tops } := by
  simp [Check.focused]

/-- A root of the state the call is judged in: the block that is held for a root, or a
root of the caller that is none of `tops`. -/
theorem focused_root {c : Check} {r : Nat} {tops : List Nat} {s : Shape} {k : Nat}
    {inner : Root} (known : (c.focused r tops s).root k = some inner) :
    (k = c.next ∧ inner =
        { alive := true, shape := s, lent := true, frozen := true, srcs := c.lookedBy tops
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

/-- The frame while the call is judged: the frame of the caller, and what is a part of a
value of one of `tops` and is not under the block. -/
def focusFrame (frame : Blk → Prop) (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (tops : List Nat) (s : Shape) (b : Blk) (x : Blk) : Prop :=
  frame x ∨ ∃ t, tag x = some t ∧ (∃ k ∈ tops, t.top = place k) ∧ ¬∃ u, Under m.cells s b u x

open Classical in
/-- What is lent while the call is judged: the block, to be read; and what the caller was
lent, but the roots `tops`. -/
noncomputable def focusGuest (guest : Blk → Option (Shape × Bool)) (place : Nat → Blk)
    (tops : List Nat) (s : Shape) (b : Blk) (x : Blk) : Option (Shape × Bool) :=
  if x = b then some (s, true) else if ∃ k ∈ tops, x = place k then none else guest x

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
theorem focusGuest_at : focusGuest guest place tops s b b = some (s, true) := by
  unfold focusGuest
  rw [if_yes rfl]

open Classical in
theorem focusGuest_off (other : x ≠ b) (off : ¬∃ k ∈ tops, x = place k) :
    focusGuest guest place tops s b x = guest x := by
  unfold focusGuest
  rw [if_no other, if_no off]

open Classical in
theorem focusGuest_out {form : Shape × Bool} (other : x ≠ b)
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
    (living : ∀ t ∈ tops, c.Live t) {n : Nat} {root : Root} (known : c.root n = some root)
    {k : Nat} (among : k ∈ tops) (same : place n = place k) : n ∈ tops := by
  obtain ⟨other, found, _⟩ := living k among
  rw [fits.one n k root other known found same]
  exact among

/-- The block a register points at when the check holds it for a block inside a value. -/
theorem Fits.aimed (fits : Fits frame guest origin place tag c m) {r : Nat} {s : Shape}
    (seen : c.seen r = .item tops s) (living : ∀ t ∈ tops, c.Live t) :
    ∃ b tb, m.reg r = .ptr b ∧ tag b = some tb ∧ tb.shape = s ∧
      ∃ k ∈ tops, tb.top = place k := by
  have agree := fits.regs r
  rw [seen] at agree
  obtain ⟨_, b, value, inside⟩ := agree
  obtain ⟨tb, known, shape, on⟩ := inside living
  exact ⟨b, tb, value, known, shape, on⟩

/-- A root that is none of `tops` is not at a block inside a value of one of `tops`. -/
theorem Fits.off_part (fits : Fits frame guest origin place tag c m)
    (living : ∀ t ∈ tops, c.Live t) {b : Blk} {tb : Tag} (known_b : tag b = some tb)
    (on_b : ∃ k ∈ tops, tb.top = place k) {k : Nat} {root : Root}
    (known : c.root k = some root) (out : k ∉ tops) : place k ≠ b := by
  intro same
  obtain ⟨k0, among0, top_b⟩ := on_b
  by_cases alive : root.alive = true
  · have top_tag := fits.roots k root known alive
    rw [same, known_b] at top_tag
    cases top_tag
    exact out (fits.top_one living known among0 (same.trans top_b))
  · have dead := fits.alive k root known
    rw [same, (fits.tops b tb known_b).1] at dead
    exact alive dead.symm

/-- The state the call is judged in describes the machine: the block is a root that is
lent to be read, and the rest of the values of `tops` is out of reach. -/
theorem Fits.focused (fits : Fits frame guest origin place tag c m) {r : Nat} {b : Blk}
    {tb : Tag} (living : ∀ t ∈ tops, c.Live t) (value : m.reg r = .ptr b)
    (known_b : tag b = some tb) (on_b : ∃ k ∈ tops, tb.top = place k) :
    Fits (focusFrame frame place tag m tops tb.shape b)
      (focusGuest guest place tops tb.shape b) origin (focusPlace place c b)
      (focusTag place tag m tops tb.shape b tb.level) (c.focused r tops tb.shape) m := by
  have apart : ∀ {k : Nat} {root : Root}, c.root k = some root → k ∉ tops → place k ≠ b :=
    fun known out => fits.off_part living known_b on_b known out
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
      Inside place tag c names u y →
      Inside (focusPlace place c b) (focusTag place tag m tops tb.shape b tb.level)
        (c.focused r tops tb.shape) names u y := by
    intro names u y low mixed inside living_inner
    have live_old : ∀ t ∈ names, c.Live t := by
      intro t among
      obtain ⟨inner, known, alive⟩ := living_inner t among
      rcases focused_root known with ⟨new, _⟩ | ⟨_, _, root, found, same_alive, _⟩
      · exact absurd new (Nat.ne_of_lt (low t among))
      · exact ⟨root, found, same_alive ▸ alive⟩
    obtain ⟨tg, known, shape, t, among, top⟩ := inside live_old
    obtain ⟨root_t, found_t, _⟩ := live_old t among
    have off : ¬∃ k ∈ tops, tg.top = place k := by
      rintro ⟨k, among_k, same⟩
      exact mixed (any_has.mpr ⟨t, among,
        fits.top_one living found_t among_k (top.symm.trans same)⟩)
    refine ⟨tg, focusTag_off known off, shape, t, among, ?_⟩
    unfold focusPlace
    rw [if_no (Nat.ne_of_lt (low t among))]
    exact top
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
  case one =>
    intro n k rn rk known_n known_k same
    unfold focusPlace at same
    rcases focused_root known_n with ⟨new_n, _⟩ | ⟨old_n, out_n, root_n, found_n, _⟩
    · rcases focused_root known_k with ⟨new_k, _⟩ | ⟨old_k, out_k, root_k, found_k, _⟩
      · rw [new_n, new_k]
      · rw [if_yes new_n, if_no old_k] at same
        exact absurd same.symm (apart found_k out_k)
    · rcases focused_root known_k with ⟨new_k, _⟩ | ⟨old_k, out_k, root_k, found_k, _⟩
      · rw [if_no old_n, if_yes new_k] at same
        exact absurd same (apart found_n out_n)
      · rw [if_no old_n, if_no old_k] at same
        exact fits.one n k root_n root_k found_n found_k same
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
    intro n inner known alive
    unfold focusPlace
    rcases focused_root known with ⟨new, shape⟩ |
      ⟨old, out, root, found, same_alive, same_shape, _⟩
    · rw [if_yes new, shape, tag_in known_b .self, Nat.sub_self]
    · rw [if_no old, same_shape]
      have top_tag := fits.roots n root found (same_alive ▸ alive)
      refine focusTag_off top_tag ?_
      rintro ⟨k, among, same⟩
      exact out (fits.top_one living found among same)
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
          have top_tag := fits.roots k rk found_k alive_k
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
  case empties =>
    intro n inner known alive e among
    unfold focusPlace
    rcases focused_root known with ⟨_, shape⟩ |
      ⟨old, _, root, found, same_alive, _, _, _, _, same_empty, _⟩
    · rw [shape] at among
      cases among
    · rw [if_no old]
      exact fits.empties n root found (same_alive ▸ alive) e (same_empty ▸ among)
  case outside =>
    intro x framed
    rcases framed with framed | ⟨t, known, _⟩
    · exact fits.outside x framed
    · exact fits.tag_low known
  case lents =>
    intro n inner known lent
    unfold focusPlace
    rcases focused_root known with ⟨new, _⟩ | ⟨old, out, root, found, _, _, same_lent, _⟩
    · rw [if_yes new]
      exact ⟨_, focusGuest_at⟩
    · rw [if_no old]
      obtain ⟨form, is_guest⟩ := fits.lents n root found (same_lent ▸ lent)
      refine ⟨form, ?_⟩
      rw [focusGuest_off (apart found out) fun ⟨k, among, same⟩ =>
        out (fits.top_one living found among same)]
      exact is_guest
  case guests =>
    intro x shape frozen lent
    by_cases here : x = b
    · rw [here, focusGuest_at] at lent
      cases lent
      refine ⟨c.next, _, focused_new, ?_, rfl, rfl, rfl, rfl⟩
      unfold focusPlace
      rw [if_yes rfl, here]
    · have was := focusGuest_out here lent
      obtain ⟨n, root, known, there, alive, is_lent, same_shape, is_frozen⟩ :=
        fits.guests x shape frozen was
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
      ⟨old, _, root, found, _, _, _, _, same_param, _⟩
    · rw [shape] at role
      cases role
    · rw [if_no old]
      exact fits.named n root i found (same_param ▸ role)

/-- What the caller may not touch stayed, when what may not be touched while the call is
judged stayed. -/
theorem Kept.unfocused (fits : Fits frame guest origin place tag c m) {b : Blk} {tb : Tag} (known_b : tag b = some tb)
    (on_b : ∃ k ∈ tops, tb.top = place k) {after : Machine}
    (kept : Kept (focusFrame frame place tag m tops tb.shape b)
      (focusGuest guest place tops tb.shape b) m after) : Kept frame guest m after := by
  have below : ∀ {u : Shape} {x : Blk}, Under m.cells tb.shape b u x →
      ∃ t, tag x = some t ∧ t.shape = u ∧ t.top = tb.top ∧ tb.level ≤ t.level ∧
        (t.level = tb.level → x = b) :=
    fun under => fits.forest.under known_b under
  -- A part of a value of one of `tops` is under the block or out of reach.
  have part : ∀ {y : Blk} {ty : Tag}, tag y = some ty → (∃ k ∈ tops, ty.top = place k) →
      after.cells y = m.cells y ∧ after.alive y = m.alive y := by
    intro y ty known on
    by_cases under : ∃ u, Under m.cells tb.shape b u y
    · obtain ⟨u, under_u⟩ := under
      exact kept.still b tb.shape focusGuest_at u y under_u
    · have framed : focusFrame frame place tag m tops tb.shape b y :=
        Or.inr ⟨ty, known, on, under⟩
      exact ⟨kept.cells y framed, kept.alive y (Or.inl framed)⟩
  constructor
  case next => exact kept.next
  case alive =>
    intro x quiet
    rcases quiet with framed | ⟨⟨shape, frozen⟩, lent⟩
    · exact kept.alive x (Or.inl (Or.inl framed))
    · obtain ⟨n, root, known, there, alive, _⟩ := fits.guests x shape frozen lent
      have top_tag := fits.roots n root known alive
      rw [there] at top_tag
      by_cases on : ∃ k ∈ tops, x = place k
      · exact (part top_tag on).2
      · by_cases here : x = b
        · rw [here]
          exact kept.alive b (Or.inr ⟨_, focusGuest_at⟩)
        · exact kept.alive x (Or.inr ⟨_, (focusGuest_off here on).trans lent⟩)
  case cells =>
    intro x framed
    exact kept.cells x (Or.inl framed)
  case sizes => exact kept.sizes
  case still =>
    intro g s lent t y under
    obtain ⟨n, root, known, there, alive, _, shape, _⟩ := fits.guests g s true lent
    have top_tag := fits.roots n root known alive
    rw [there, shape] at top_tag
    obtain ⟨ty, known_y, _, top_y, _⟩ := fits.forest.under top_tag under
    by_cases on : ∃ k ∈ tops, g = place k
    · exact part known_y (by rw [top_y]; exact on)
    · have other : g ≠ b := by
        intro same
        obtain ⟨k0, among0, top_b⟩ := on_b
        rw [same, known_b] at top_tag
        cases top_tag
        exact on ⟨k0, among0, same.trans top_b⟩
      exact kept.still g s ((focusGuest_off other on).trans lent) t y under

end Focus

end Tz.Ledger
