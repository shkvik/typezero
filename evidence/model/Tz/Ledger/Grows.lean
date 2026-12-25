import Tz.Ledger.Facts

/-!
The act that makes a new block. After it the check still describes the machine.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- The parts of values after a new block is made: the new block is the top of a new
value, and the items a callee made with it are its parts. -/
def grownTag (tag : Blk → Option Tag) (m : Machine) (shape : Shape) (count : Nat)
    (x : Blk) : Option Tag :=
  if x = (m.next, 0) then some ⟨(m.next, 0), shape, 0⟩
  else if x ∈ newKids m.next count then some ⟨(m.next, 0), .leaf, 1⟩
  else tag x

/-- A new block, alone or with new items the function never saw. The new root of the check
is the new block of the machine. -/
theorem Fits.grown (fits : Fits frame guest origin place tag c m) (r : Nat) (shape : Shape)
    (empty : List Nat) (count width : Nat) (kinds : count ≠ 0 → shape = .list .leaf)
    (holds : ∀ i ∈ empty, i ≠ 0 ∨ count = 0) (wide : shape.width ≤ width)
    (plain : shape.choice = false) :
    Fits frame guest origin (fun k => if k = c.next then (m.next, 0) else place k)
      (grownTag tag m shape count) (c.grown r shape empty) (m.grown r count width) ∧
      Kept frame guest m (m.grown r count width) := by
  have below : ∀ {n : Nat} {root : Root}, c.root n = some root → n ≠ c.next := by
    intro n root known same
    have low := fits.known_lt known
    omega
  have old : ∀ {x : Blk}, x.1 < m.next → x ≠ (m.next, 0) ∧ x ∉ newKids m.next count := by
    intro x low
    constructor
    · intro same
      rw [same] at low
      exact Nat.lt_irrefl _ low
    · intro inside
      have first := (mem_newKids.mp inside).1
      omega
  have kid_not_root : ∀ {y : Blk}, y ∈ newKids m.next count → y ≠ (m.next, 0) := by
    intro y inside same
    rw [same] at inside
    exact Nat.lt_irrefl 0 (mem_newKids.mp inside).2.1
  have kid_count : ∀ {y : Blk}, y ∈ newKids m.next count → count ≠ 0 := by
    intro y inside none
    rw [none] at inside
    simp [newKids] at inside
  have same_place : ∀ {n : Nat}, n ≠ c.next →
      (if n = c.next then ((m.next, 0) : Blk) else place n) = place n := fun other => if_no other
  have same_cells : ∀ {x : Blk} (i : Nat), x.1 < m.next →
      (m.grown r count width).cells x i = m.cells x i := by
    intro x i low
    dsimp only [Machine.grown]
    rw [if_no (old low).1, if_no (old low).2]
  have same_tag : ∀ {x : Blk}, x.1 < m.next → grownTag tag m shape count x = tag x := by
    intro x low
    unfold grownTag
    rw [if_no (old low).1, if_no (old low).2]
  have root_tag : grownTag tag m shape count (m.next, 0) = some ⟨(m.next, 0), shape, 0⟩ := by
    unfold grownTag
    rw [if_yes rfl]
  have kid_tag : ∀ {y : Blk}, y ∈ newKids m.next count →
      grownTag tag m shape count y = some ⟨(m.next, 0), .leaf, 1⟩ := by
    intro y inside
    unfold grownTag
    rw [if_no (kid_not_root inside), if_yes inside]
  have root_cells : ∀ i, (m.grown r count width).cells (m.next, 0) i =
      if i = 0 then newKids m.next count else [] := by
    intro i
    dsimp only [Machine.grown]
    rw [if_yes rfl]
  have live_old : ∀ {n : Nat}, n ≠ c.next → (c.grown r shape empty).Live n → c.Live n := by
    intro n other ⟨root, known, alive⟩
    dsimp only [Check.grown] at known
    rw [if_no other] at known
    exact ⟨root, known, alive⟩
  have live_new : ∀ {n : Nat}, c.Live n → (c.grown r shape empty).Live n := by
    intro n ⟨root, known, alive⟩
    refine ⟨root, ?_, alive⟩
    dsimp only [Check.grown]
    rw [if_no (below known)]
    exact known
  have kept : Kept frame guest m (m.grown r count width) := by
    refine fits.kept (Nat.le_succ _) ?_ ?_ ?_ (fun j rj fj aj _ _ u y e above _ z inside =>
      fits.fixed_same fj aj (fun z e low => same_cells e low) above z inside)
    · intro x differ low
      exfalso
      apply differ
      dsimp only [Machine.grown]
      simp [(old low).1, (old low).2]
    · intro x differ low
      exfalso
      apply differ
      funext i
      exact same_cells i low
    · intro x low
      dsimp only [Machine.grown]
      rw [if_no (old low).1, if_no (old low).2]
  have view_new : ∀ t root, c.root t = some root → root.frozen = true →
      ∃ root', (c.grown r shape empty).root t = some root' ∧ root'.frozen = true ∧
        root'.shape = root.shape ∧
        (if t = c.next then ((m.next, 0) : Blk) else place t) = place t ∧
        ∀ u y, Under m.cells root.shape (place t) u y →
          Under (m.grown r count width).cells root.shape (place t) u y := by
    intro t root known frozen
    refine ⟨root, ?_, frozen, rfl, same_place (below known), ?_⟩
    · dsimp only [Check.grown]
      rw [if_no (below known)]
      exact known
    · intro u y under
      exact fits.under_kept kept known frozen under
  have inside_new : ∀ tops s x, (∀ t ∈ tops, t < c.next) →
      Inside place tag c m.cells tops s x →
      Inside (fun k => if k = c.next then (m.next, 0) else place k)
        (grownTag tag m shape count) (c.grown r shape empty) (m.grown r count width).cells
        tops s x := by
    intro tops s x low inside
    refine inside.keep (fun t among => live_old (Nat.ne_of_lt (low t among))) ?_
      (fun t _ => view_new t)
    intro tg known ⟨t, among, top⟩
    refine ⟨tg, ?_, rfl, t, among, ?_⟩
    · rw [same_tag (fits.tag_low known)]
      exact known
    · try dsimp only
      rw [same_place (Nat.ne_of_lt (low t among))]
      exact top
  -- A block the new state calls a part of a value: the new block, a new item, or an old part.
  have cases_of : ∀ {x : Blk} {t : Tag}, grownTag tag m shape count x = some t →
      (x = (m.next, 0) ∧ t = ⟨(m.next, 0), shape, 0⟩) ∨
        (x ∈ newKids m.next count ∧ t = ⟨(m.next, 0), .leaf, 1⟩) ∨
        (x.1 < m.next ∧ tag x = some t) := by
    intro x t known
    unfold grownTag at known
    by_cases new : x = (m.next, 0)
    · rw [if_yes new] at known
      exact Or.inl ⟨new, (Option.some.inj known).symm⟩
    · rw [if_no new] at known
      by_cases kid : x ∈ newKids m.next count
      · rw [if_yes kid] at known
        exact Or.inr (Or.inl ⟨kid, (Option.some.inj known).symm⟩)
      · rw [if_no kid] at known
        exact Or.inr (Or.inr ⟨fits.tag_low known, known⟩)
  have fits_after : Fits frame guest origin (fun k => if k = c.next then (m.next, 0) else place k)
      (grownTag tag m shape count) (c.grown r shape empty) (m.grown r count width) := by
    constructor
    case unseen =>
      intro n far
      dsimp only [Check.grown] at far ⊢
      rw [if_no (by omega)]
      exact fits.unseen n (by omega)
    case fresh =>
      intro x far
      dsimp only [Machine.grown] at far ⊢
      have not_root : x ≠ (m.next, 0) := by
        intro same
        rw [same] at far
        exact Nat.not_succ_le_self _ far
      have other : x ∉ newKids m.next count := by
        intro inside
        have first := (mem_newKids.mp inside).1
        omega
      simp [not_root, other, fits.fresh x (by omega)]
    case far =>
      intro x i y inside
      dsimp only [Machine.grown] at inside ⊢
      by_cases same : x = (m.next, 0)
      · rw [if_yes same] at inside
        by_cases first : i = 0
        · rw [if_yes first] at inside
          have at_next := (mem_newKids.mp inside).1
          omega
        · rw [if_no first] at inside
          cases inside
      · rw [if_no same] at inside
        by_cases kid : x ∈ newKids m.next count
        · rw [if_yes kid] at inside
          cases inside
        · rw [if_no kid] at inside
          exact Nat.lt_succ_of_lt (fits.far x i y inside)
    case low =>
      intro n root known
      dsimp only [Check.grown, Machine.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same]
        exact Nat.lt_succ_self _
      · rw [if_no same] at known
        rw [if_no same]
        exact Nat.lt_succ_of_lt (fits.low n root known)
    case twin =>
      intro n k rn rk known_n known_k soft_n soft_k same
      dsimp only [Check.grown] at known_n known_k same
      by_cases new_n : n = c.next
      · by_cases new_k : k = c.next
        · rw [new_n, new_k]
        · rw [if_no new_k] at known_k
          rw [if_yes new_n, if_no new_k] at same
          exact absurd same.symm (old (fits.low k rk known_k)).1
      · rw [if_no new_n] at known_n
        by_cases new_k : k = c.next
        · rw [if_no new_n, if_yes new_k] at same
          exact absurd same (old (fits.low n rn known_n)).1
        · rw [if_no new_k] at known_k
          rw [if_no new_n, if_no new_k] at same
          exact fits.twin n k rn rk known_n known_k soft_n soft_k same
    case regs =>
      intro x
      dsimp only [Check.grown, Machine.grown]
      by_cases same : x = r
      · rw [if_yes same, if_yes same]
        exact ⟨Nat.lt_succ_self _, by simp⟩
      · rw [if_no same, if_no same]
        exact (fits.regs x).mono (Nat.le_succ _)
          (fun n low => same_place (Nat.ne_of_lt low)) inside_new
    case alive =>
      intro n root known
      dsimp only [Check.grown, Machine.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        simp [same]
      · rw [if_no same] at known
        have place_old := old (fits.low n root known)
        rw [if_no same]
        simp [place_old.1, place_old.2, fits.alive n root known]
    case roots =>
      intro n root known alive soft
      dsimp only [Check.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        rw [if_yes same]
        exact root_tag
      · rw [if_no same] at known
        rw [if_no same, same_tag (fits.low n root known)]
        exact fits.roots n root known alive soft
    case tops =>
      intro x t known
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · subst shape_is
        refine ⟨by simp [Machine.grown, new], ?_, fun _ => new, c.next, ?_, by simp⟩
        · intro framed
          have low := fits.outside x framed
          rw [new] at low
          exact Nat.lt_irrefl _ low
        · exact ⟨{ alive := true, shape := shape, empty := empty }, by simp [Check.grown], rfl⟩
      · subst shape_is
        refine ⟨by simp [Machine.grown, kid], ?_, (fun wrong => absurd wrong (Nat.succ_ne_zero 0)), c.next, ?_,
          by simp⟩
        · intro framed
          have low := fits.outside x framed
          have first := (mem_newKids.mp kid).1
          omega
        · exact ⟨{ alive := true, shape := shape, empty := empty }, by simp [Check.grown], rfl⟩
      · obtain ⟨alive, unframed, at_top, n, live, here⟩ := fits.tops x t was
        refine ⟨by simp [Machine.grown, alive], unframed, at_top, n, live_new live, ?_⟩
        obtain ⟨root, found, _⟩ := live
        try dsimp only
        rw [same_place (below found)]
        exact here
    case down =>
      intro x t i s known part
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · subst shape_is
        rw [new, root_cells]
        by_cases first : i = 0
        · rw [if_yes first]
          refine ⟨nodup_newKids _ _, ?_⟩
          intro y inside
          have list := kinds (kid_count inside)
          rw [kid_tag inside]
          try dsimp only at part
          rw [list, first] at part
          simp only [Shape.list, Shape.part, Shape.flat, Shape.partIn, Option.some.injEq, Part.own.injEq] at part
          rw [← part]
        · rw [if_no first]
          exact ⟨List.nodup_nil, fun y inside => by cases inside⟩
      · subst shape_is
        simp [Shape.part, Shape.flat, Shape.partIn] at part
      · obtain ⟨nodup, kids⟩ := fits.down x t i s was part
        rw [same_cells i low]
        refine ⟨nodup, fun y inside => ?_⟩
        rw [same_tag (fits.far x i y inside)]
        exact kids y inside
    case sole =>
      intro x x' t t' i i' s s' y known known' part part' inside inside'
      have new_cells : ∀ {z : Blk} {j : Nat}, y ∈ (m.grown r count width).cells (m.next, 0) j →
          j = 0 ∧ y ∈ newKids m.next count := by
        intro z j among
        rw [root_cells] at among
        by_cases first : j = 0
        · rw [if_yes first] at among
          exact ⟨first, among⟩
        · rw [if_no first] at among
          cases among
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · rw [new] at inside
        obtain ⟨first, among⟩ := new_cells (z := x) inside
        rcases cases_of known' with ⟨new', _⟩ | ⟨kid', shape_is'⟩ | ⟨low', was'⟩
        · rw [new'] at inside'
          exact ⟨new.trans new'.symm, first.trans (new_cells (z := x) inside').1.symm⟩
        · subst shape_is'
          simp [Shape.part, Shape.flat, Shape.partIn] at part'
        · rw [same_cells i' low'] at inside'
          have old_y := fits.far x' i' y inside'
          have at_next := (mem_newKids.mp among).1
          omega
      · subst shape_is
        simp [Shape.part, Shape.flat, Shape.partIn] at part
      · rw [same_cells i low] at inside
        rcases cases_of known' with ⟨new', _⟩ | ⟨kid', shape_is'⟩ | ⟨low', was'⟩
        · rw [new'] at inside'
          have among := (new_cells (z := x) inside').2
          have old_y := fits.far x i y inside
          have at_next := (mem_newKids.mp among).1
          omega
        · subst shape_is'
          simp [Shape.part, Shape.flat, Shape.partIn] at part'
        · rw [same_cells i' low'] at inside'
          exact fits.sole x x' t t' i i' s s' y was was' part part' inside inside'
    case up =>
      intro y t known deep
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · subst shape_is
        exact absurd rfl deep
      · subst shape_is
        have list := kinds (kid_count kid)
        refine ⟨(m.next, 0), _, 0, root_tag, rfl, rfl, ?_, ?_⟩
        · rw [list]
          rfl
        · rw [root_cells, if_yes rfl]
          exact kid
      · obtain ⟨x, tx, i, known_x, top, level, part, inside⟩ := fits.up y t was deep
        have low_x := fits.tag_low known_x
        refine ⟨x, tx, i, ?_, top, level, part, ?_⟩
        · rw [same_tag low_x]
          exact known_x
        · rw [same_cells i low_x]
          exact inside
    case owned =>
      intro x alive unframed
      dsimp only [Machine.grown] at alive
      by_cases new : x = (m.next, 0)
      · exact ⟨_, new ▸ root_tag⟩
      · by_cases kid : x ∈ newKids m.next count
        · exact ⟨_, kid_tag kid⟩
        · have was : m.alive x = true := by simpa [new, kid] using alive
          obtain ⟨t, known⟩ := fits.owned x was unframed
          exact ⟨t, by rw [same_tag (fits.tag_low known)]; exact known⟩
    case srcs =>
      intro n root known s among
      dsimp only [Check.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        cases among
      · rw [if_no same] at known
        exact Nat.lt_succ_of_lt (fits.srcs n root known s among)
    case looks =>
      intro x t i s n root known part found here sound y inside
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · subst shape_is
        rw [new, root_cells] at inside
        by_cases first : i = 0
        · rw [if_yes first] at inside
          have list := kinds (kid_count inside)
          try dsimp only at part
          rw [list, first] at part
          simp [Shape.list, Shape.part, Shape.flat, Shape.partIn] at part
        · rw [if_no first] at inside
          cases inside
      · subst shape_is
        simp [Shape.part, Shape.flat, Shape.partIn] at part
      · rw [same_cells i low] at inside
        obtain ⟨k, other, found_k, _, there⟩ := fits.top was
        have old_n : n ≠ c.next := by
          intro new
          try dsimp only at here
          rw [if_yes new] at here
          have low_top := fits.low k other found_k
          rw [there, ← here] at low_top
          exact Nat.lt_irrefl _ low_top
        dsimp only [Check.grown] at found
        try dsimp only at here
        rw [if_no old_n] at found here
        exact inside_new root.srcs s y (fits.srcs n root found)
          (fits.looks x t i s n root was part found here sound y inside)
    case sized =>
      intro x t known
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · subst shape_is
        rw [new]
        show shape.width ≤ (m.grown r count width).size (m.next, 0)
        dsimp only [Machine.grown]
        rw [if_yes rfl]
        exact wide
      · subst shape_is
        exact Nat.zero_le _
      · have same : (m.grown r count width).size x = m.size x := by
          dsimp only [Machine.grown]
          rw [if_no (old low).1, if_no (old low).2]
        rw [same]
        exact fits.sized x t was
    case choice =>
      intro x t known
      rcases cases_of known with ⟨new, shape_is⟩ | ⟨kid, shape_is⟩ | ⟨low, was⟩
      · subst shape_is
        exact Shape.chosen_plain plain _
      · subst shape_is
        exact Shape.chosen_plain Shape.leaf_plain _
      · have same : (m.grown r count width).cells x = m.cells x :=
          funext fun i => same_cells i low
        rw [same]
        exact fits.choice x t was
    case choices =>
      intro n root t y known frozen under
      dsimp only [Check.grown] at known
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        cases frozen
      · rw [if_no same] at known
        try dsimp only at under
        rw [same_place same] at under
        exact fits.choices_kept kept known frozen under
    case empties =>
      intro n root known alive soft i among
      dsimp only [Check.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        rw [if_yes same, root_cells]
        rcases holds i among with later | none
        · rw [if_no later]
        · rw [none]
          simp [newKids]
      · rw [if_no same] at known
        rw [if_no same, same_cells i (fits.low n root known)]
        exact fits.empties n root known alive soft i among
    case outside =>
      intro x framed
      exact Nat.lt_succ_of_lt (fits.outside x framed)
    case lents =>
      intro n root known lent soft
      dsimp only [Check.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        cases lent
      · rw [if_no same] at known
        rw [if_no same]
        exact fits.lents n root known lent soft
    case guests =>
      intro x form lent
      obtain ⟨n, root, known, rest⟩ := fits.guests x form lent
      refine ⟨n, root, ?_, ?_⟩
      · dsimp only [Check.grown]
        rw [if_no (below known)]
        exact known
      · try dsimp only
        rw [same_place (below known)]
        exact rest
    case named =>
      intro n root i known role
      dsimp only [Check.grown] at known ⊢
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        cases role
      · rw [if_no same] at known
        rw [if_no same]
        exact fits.named n root i known role
    case views =>
      intro n root known frozen
      dsimp only [Check.grown] at known
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        cases frozen
      · rw [if_no same] at known
        obtain ⟨lent, kinds⟩ := fits.view_kept kept known frozen
        refine ⟨lent, ?_⟩
        try dsimp only
        rw [same_place same]
        exact kinds
    case gazes =>
      intro n root t y i s known frozen sound under part z inside
      dsimp only [Check.grown] at known
      by_cases same : n = c.next
      · rw [if_yes same] at known
        cases known
        cases frozen
      · rw [if_no same] at known
        try dsimp only at under
        rw [same_place same] at under
        exact inside_new root.srcs s z (fits.srcs n root known)
          (fits.gaze_kept kept known frozen sound under part z inside)
    case firms =>
      refine fits.firms_after ?_
      intro x tops s firm seen
      have other : x ≠ r := by
        intro same
        simp [Check.grown, same] at firm
      have was_firm : c.firm x = true := by simpa [Check.grown, other] using firm
      have same_seen : c.seen x = (c.grown r shape empty).seen x := by
        simp [Check.grown, other]
      have same_value : (m.grown r count width).reg x = m.reg x := by
        simp [Machine.grown, other]
      refine ⟨was_firm, same_seen, same_value, ?_⟩
      intro t among root' found' alive'
      have low : t < c.next := by
        have agree := fits.regs x
        rw [same_seen] at agree
        rcases seen with item | loose
        · rw [item] at agree
          exact agree.1 t among
        · rw [loose] at agree
          exact agree.1 t among
      have old_t : t ≠ c.next := Nat.ne_of_lt low
      have found : c.root t = some root' := by
        simpa [Check.grown, old_t] using found'
      refine ⟨root', found, alive', rfl, same_place old_t, ?_⟩
      intro y way
      exact fits.firm_same found alive' way (fun z i low_z => same_cells i low_z)
    case notes =>
      have marks := marks_cleared (c := c) (c' := c.grown r shape empty) (m := m)
        (m' := m.grown r count width) (r := r) (if_yes rfl)
        fun x other => ⟨if_no other, if_no other⟩
      refine fits.notes.grown (Nat.le_succ _) marks.1 marks.2 ?_ ?_ ?_
      · intro n root low known alive
        have known' : c.root n = some root := by
          simpa [Check.grown, Nat.ne_of_lt low] using known
        exact ⟨root, known', alive, rfl, same_place (Nat.ne_of_lt low), fun _ inside => inside⟩
      · intro n root far known
        by_cases new : n = c.next
        · dsimp only [Check.grown] at known
          rw [if_yes new] at known
          cases known
          rfl
        · have known' : c.root n = some root := by
            simpa [Check.grown, new] using known
          exact (fits.no_far known' far).elim
      · intro n root known alive _ u x i under z inside
        rw [same_cells i (fits.under_low known alive under)]
        exact inside
  exact ⟨fits_after, kept⟩

end Tz.Ledger
