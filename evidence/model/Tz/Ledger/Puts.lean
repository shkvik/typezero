import Tz.Ledger.Grows

/-!
An address is put into a part of a block: a root that becomes a part of another value, or
a look. After each the check still describes the machine.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

/-- The parts of values after the value with the top `old` became a part of the value with
the top `new`, `shift` deeper. -/
def pushedTag (tag : Blk → Option Tag) (old new : Blk) (shift : Nat) (x : Blk) : Option Tag :=
  (tag x).map fun t => if t.top = old then ⟨new, t.shape, t.level + shift⟩ else t

theorem pushedTag_some {tag : Blk → Option Tag} {old new : Blk} {shift : Nat} {x : Blk}
    {after : Tag} (known : pushedTag tag old new shift x = some after) :
    ∃ t, tag x = some t ∧ after.shape = t.shape ∧
      ((t.top = old ∧ after.top = new ∧ after.level = t.level + shift) ∨
        (t.top ≠ old ∧ after = t)) := by
  unfold pushedTag at known
  cases was : tag x with
  | none => simp [was] at known
  | some t =>
    rw [was] at known
    have shape : (if t.top = old then ⟨new, t.shape, t.level + shift⟩ else t) = after :=
      Option.some.inj known
    refine ⟨t, rfl, ?_⟩
    by_cases moved : t.top = old
    · rw [if_yes moved] at shape
      rw [← shape]
      exact ⟨rfl, Or.inl ⟨moved, rfl, rfl⟩⟩
    · rw [if_no moved] at shape
      rw [← shape]
      exact ⟨rfl, Or.inr ⟨moved, rfl⟩⟩

theorem pushedTag_moved {tag : Blk → Option Tag} {old new : Blk} {shift : Nat} {x : Blk}
    {t : Tag} (known : tag x = some t) (moved : t.top = old) :
    pushedTag tag old new shift x = some ⟨new, t.shape, t.level + shift⟩ := by
  simp [pushedTag, known, moved]

theorem pushedTag_kept {tag : Blk → Option Tag} {old new : Blk} {shift : Nat} {x : Blk}
    {t : Tag} (known : tag x = some t) (stays : t.top ≠ old) :
    pushedTag tag old new shift x = some t := by
  simp [pushedTag, known, stays]

theorem pushed_root {c : Check} {n k i j : Nat} {s : Shape} {one after : Root}
    (known : (c.pushed n k i s one).root j = some after) :
    j ≠ k ∧ ∃ root, c.root j = some root ∧ after.alive = root.alive ∧
      after.shape = root.shape ∧ after.lent = root.lent ∧ after.frozen = root.frozen ∧
      after.param = root.param ∧
      (∀ e ∈ after.empty, e ∈ root.empty ∧ (j = n → e ≠ i)) ∧
      (after.stale = false → root.stale = false ∧ (j = n → one.stale = false)) ∧
      ∃ bigger : List Nat, after.srcs = bigger.map (rename k n) ∧ (∀ t ∈ root.srcs, t ∈ bigger) ∧
        (j = n → ∀ t ∈ one.srcs, t ∈ bigger) ∧ ∀ t ∈ bigger, t ∈ root.srcs ∨ t ∈ one.srcs := by
  dsimp only [Check.pushed] at known
  by_cases gone : j = k
  · rw [if_yes gone] at known
    cases known
  · rw [if_no gone] at known
    refine ⟨gone, ?_⟩
    cases was : c.root j with
    | none =>
      rw [was] at known
      cases known
    | some root =>
      rw [was] at known
      refine ⟨root, rfl, ?_⟩
      by_cases here : j = n
      · have shape : ({ root with
            srcs := (root.srcs ++ one.srcs).map (rename k n)
            stale := root.stale || one.stale
            empty := root.empty.filter (· != i) } : Root) = after := by
          simpa [here] using known
        rw [← shape]
        refine ⟨rfl, rfl, rfl, rfl, rfl, ?_, ?_, root.srcs ++ one.srcs, rfl, ?_, ?_, ?_⟩
        · intro e among
          have parts := List.mem_filter.mp among
          exact ⟨parts.1, fun _ => by simpa using parts.2⟩
        · intro sound
          have both : (root.stale || one.stale) = false := sound
          simp only [Bool.or_eq_false_iff] at both
          exact ⟨both.1, fun _ => both.2⟩
        · intro t among
          exact List.mem_append.mpr (Or.inl among)
        · intro _ t among
          exact List.mem_append.mpr (Or.inr among)
        · intro t among
          exact List.mem_append.mp among
      · have shape : ({ root with srcs := root.srcs.map (rename k n) } : Root) = after := by
          simpa [here] using known
        rw [← shape]
        refine ⟨rfl, rfl, rfl, rfl, rfl, ?_, ?_, root.srcs, rfl, fun t among => among, ?_, ?_⟩
        · intro e among
          exact ⟨among, fun same => absurd same here⟩
        · intro sound
          exact ⟨sound, fun same => absurd same here⟩
        · intro same
          exact absurd same here
        · intro t among
          exact Or.inl among

theorem pushed_full {c : Check} {n k i j : Nat} {s : Shape} {one root after : Root}
    (known : (c.pushed n k i s one).root j = some after) (was : c.root j = some root) :
    after.full = root.full := by
  dsimp only [Check.pushed] at known
  by_cases gone : j = k
  · rw [if_yes gone] at known
    cases known
  · rw [if_no gone, was] at known
    have shape := Option.some.inj known
    rw [← shape]
    split <;> rfl

theorem pushed_known {c : Check} {n k i j : Nat} {s : Shape} {one root : Root}
    (known : c.root j = some root) (other : j ≠ k) :
    ∃ after, (c.pushed n k i s one).root j = some after ∧ after.alive = root.alive ∧
      after.shape = root.shape ∧ after.lent = root.lent ∧ after.frozen = root.frozen ∧
      after.param = root.param := by
  dsimp only [Check.pushed]
  rw [if_no other, known]
  refine ⟨_, rfl, ?_⟩
  split <;> exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- A root of the function's own is put into an owning part of a block inside the value of
another root: it is a part of that value from then on. -/
theorem Fits.pushed (fits : Fits frame guest origin place tag c m) {n k i : Nat}
    {list one : Root} {s : Shape} {b : Blk} {tb : Tag} (known_n : c.root n = some list)
    (alive_n : list.alive = true) (soft : list.frozen = false) (known_b : tag b = some tb)
    (top_b : tb.top = place n) (part : tb.shape.part i = some (.own s))
    (known_k : c.root k = some one) (alive_k : one.alive = true) (mine : one.lent = false)
    (shape_k : one.shape = s) (differ : k ≠ n)
    (fills : tb.shape.fixed i = true → tb.level = 0) :
    Fits frame guest origin place (pushedTag tag (place k) (place n) (tb.level + 1))
      (c.pushed n k i s one) (m.write b i (place k :: m.cells b i)) ∧
      Kept frame guest m (m.write b i (place k :: m.cells b i)) := by
  have soft_k : one.frozen = false := fits.soft_of_own known_k mine
  have apart : place k ≠ place n := fits.other known_k known_n differ soft_k
  have tag_k := fits.roots k one known_k alive_k soft_k
  have stays_b : tb.top ≠ place k := fun same => apart (same.symm.trans top_b)
  have cells_at : ∀ (x : Blk) (j : Nat), (m.write b i (place k :: m.cells b i)).cells x j =
      if x = b ∧ j = i then place k :: m.cells b i else m.cells x j := fun _ _ => rfl
  have more : ∀ {x : Blk} {j : Nat} {y : Blk}, y ∈ m.cells x j →
      y ∈ (m.write b i (place k :: m.cells b i)).cells x j := by
    intro x j y inside
    rw [cells_at]
    by_cases here : x = b ∧ j = i
    · obtain ⟨at_b, at_i⟩ := here
      subst at_b
      subst at_i
      rw [if_yes ⟨rfl, rfl⟩]
      exact List.mem_cons_of_mem _ inside
    · rw [if_no here]
      exact inside
  have less : ∀ {x : Blk} {j : Nat} {y : Blk},
      y ∈ (m.write b i (place k :: m.cells b i)).cells x j →
      (x = b ∧ j = i ∧ y = place k) ∨ y ∈ m.cells x j := by
    intro x j y inside
    rw [cells_at] at inside
    by_cases here : x = b ∧ j = i
    · rw [if_yes here] at inside
      rcases List.mem_cons.mp inside with new | was
      · exact Or.inl ⟨here.1, here.2, new⟩
      · exact Or.inr (by rw [here.1, here.2]; exact was)
    · rw [if_no here] at inside
      exact Or.inr inside
  -- The root that is pushed is in no owning cell.
  have not_held : ∀ {x : Blk} {t : Tag} {j : Nat} {u : Shape}, tag x = some t →
      t.shape.part j = some (.own u) → place k ∉ m.cells x j := by
    intro x t j u known own inside
    have kid := (fits.down x t j u known own).2 _ inside
    rw [tag_k] at kid
    have level := congrArg Tag.level (Option.some.inj kid)
    simp at level
  have live_old : ∀ {j : Nat}, (c.pushed n k i s one).Live j → j ≠ k ∧ c.Live j := by
    intro j ⟨after, known, alive⟩
    obtain ⟨other, root, was, same_alive, _⟩ := pushed_root known
    exact ⟨other, root, was, same_alive ▸ alive⟩
  have live_new : ∀ {j : Nat}, c.Live j → j ≠ k → (c.pushed n k i s one).Live j := by
    intro j ⟨root, known, alive⟩ other
    obtain ⟨after, found, same_alive, _⟩ := pushed_known (n := n) (i := i) (s := s) (one := one)
      known other
    exact ⟨after, found, same_alive.trans alive⟩
  have kept : Kept frame guest m (m.write b i (place k :: m.cells b i)) := by
    refine fits.kept (Nat.le_refl _) (fun x differ _ => absurd rfl differ) ?_ (fun _ _ => rfl)
      (fun j rj fj aj _ _ u y e above fixed z inside =>
        fits.fixed_write known_b (fun _ z inside => List.mem_cons_of_mem _ inside) fj aj above
          fixed z inside)
    intro x differ _
    have here : x = b := by
      apply Classical.byContradiction
      intro other
      apply differ
      funext j
      rw [cells_at, if_no (fun both => other both.1)]
    refine ⟨tb, n, list, here ▸ known_b, known_n, top_b.symm, soft, ?_⟩
    cases fixed : tb.shape.fixed i with
    | true => exact Or.inl (fills fixed)
    | false => exact Or.inr (Or.inl ⟨i, _, part, fixed⟩)
  have inside_new : ∀ {tops bigger : List Nat} {u : Shape} {y : Blk},
      Inside place tag c m.cells tops u y → (∀ t ∈ tops, t ∈ bigger) →
      Inside place (pushedTag tag (place k) (place n) (tb.level + 1)) (c.pushed n k i s one)
        (m.write b i (place k :: m.cells b i)).cells (bigger.map (rename k n)) u y := by
    intro tops bigger u y inside sub living
    have was_living : ∀ t ∈ tops, c.Live t := by
      intro t among
      by_cases is_k : t = k
      · exact is_k ▸ ⟨one, known_k, alive_k⟩
      · have turned : rename k n t ∈ bigger.map (rename k n) :=
          List.mem_map.mpr ⟨t, sub t among, rfl⟩
        have same : rename k n t = t := if_no is_k
        rw [same] at turned
        exact (live_old (living t turned)).2
    obtain ⟨t, among, within⟩ := inside was_living
    obtain ⟨root_t, known_t, _⟩ := was_living t among
    have turned : rename k n t ∈ bigger.map (rename k n) :=
      List.mem_map.mpr ⟨t, sub t among, rfl⟩
    rcases within with ⟨tg, known, shape, top⟩ | ⟨root, found, frozen, under⟩
    · by_cases is_k : t = k
      · refine ⟨rename k n t, turned,
          Or.inl ⟨_, pushedTag_moved known (top.trans (is_k ▸ rfl)), shape, ?_⟩⟩
        simp [rename, is_k]
      · have stays : tg.top ≠ place k := by
          rw [top]
          exact fits.apart known_t known_k is_k soft_k
        refine ⟨rename k n t, turned, Or.inl ⟨tg, pushedTag_kept known stays, shape, ?_⟩⟩
        simp [rename, is_k, top]
    · have other : t ≠ k := by
        intro is_k
        rw [is_k, known_k] at found
        cases found
        rw [soft_k] at frozen
        cases frozen
      obtain ⟨after, found', _, same_shape, _, same_frozen, _⟩ :=
        pushed_known (n := n) (i := i) (s := s) (one := one) found other
      have same : rename k n t = t := if_no other
      rw [same] at turned
      refine ⟨t, turned, Or.inr ⟨after, found', same_frozen.trans frozen, ?_⟩⟩
      rw [same_shape]
      exact fits.under_kept kept found frozen under
  have fits_after : Fits frame guest origin place
      (pushedTag tag (place k) (place n) (tb.level + 1)) (c.pushed n k i s one)
      (m.write b i (place k :: m.cells b i)) := by
    constructor
    case unseen =>
      intro j far
      dsimp only [Check.pushed] at far ⊢
      by_cases gone : j = k
      · rw [if_yes gone]
      · rw [if_no gone, fits.unseen j far]
        rfl
    case fresh => exact fits.fresh
    case far =>
      intro x j y inside
      rcases less inside with ⟨_, _, new⟩ | was
      · rw [new]
        exact fits.low k one known_k
      · exact fits.far x j y was
    case low =>
      intro j after known
      obtain ⟨_, root, was, _⟩ := pushed_root known
      exact fits.low j root was
    case twin =>
      intro j j' ra rb known_a known_b soft_a soft_b same
      obtain ⟨_, root_a, was_a, _, _, _, frozen_a, _⟩ := pushed_root known_a
      obtain ⟨_, root_b, was_b, _, _, _, frozen_b, _⟩ := pushed_root known_b
      exact fits.twin j j' root_a root_b was_a was_b (frozen_a.symm.trans soft_a)
        (frozen_b.symm.trans soft_b) same
    case regs =>
      intro r
      have agree := fits.regs r
      dsimp only [Check.pushed]
      have value : (m.write b i (place k :: m.cells b i)).reg r = m.reg r := rfl
      rw [value]
      cases seen : c.seen r with
      | null => rw [seen] at agree; exact agree
      | plain => rw [seen] at agree; exact agree
      | gone => trivial
      | root j =>
        rw [seen] at agree
        try dsimp only
        by_cases is_k : j = k
        · rw [if_yes is_k]
          refine ⟨fun t among => ?_, place k, is_k ▸ agree.2, ?_⟩
          · have here : t = n := by simpa using among
            rw [here]
            exact fits.known_lt known_n
          · intro _
            exact ⟨n, by simp, Or.inl ⟨_, pushedTag_moved tag_k rfl, shape_k, rfl⟩⟩
        · rw [if_no is_k]
          exact agree
      | item tops u =>
        rw [seen] at agree
        obtain ⟨low, x, held, inside⟩ := agree
        refine ⟨?_, x, held, inside_new inside fun t among => among⟩
        intro t among
        obtain ⟨t0, among0, same⟩ := List.mem_map.mp among
        rw [← same]
        unfold rename
        split
        · exact fits.known_lt known_n
        · exact low t0 among0
      | loose tops u =>
        rw [seen] at agree
        obtain ⟨low, either⟩ := agree
        refine ⟨?_, ?_⟩
        · intro t among
          obtain ⟨t0, among0, same⟩ := List.mem_map.mp among
          rw [← same]
          unfold rename
          split
          · exact fits.known_lt known_n
          · exact low t0 among0
        · rcases either with nothing | ⟨x, held, inside⟩
          · exact Or.inl nothing
          · exact Or.inr ⟨x, held, inside_new inside fun t among => among⟩
    case alive =>
      intro j after known
      obtain ⟨_, root, was, same_alive, _⟩ := pushed_root known
      rw [same_alive]
      exact fits.alive j root was
    case roots =>
      intro j after known alive soft_j
      obtain ⟨other, root, was, same_alive, same_shape, _, same_frozen, _⟩ := pushed_root known
      rw [same_shape]
      exact pushedTag_kept
        (fits.roots j root was (same_alive ▸ alive) (same_frozen.symm.trans soft_j))
        (fits.apart was known_k other soft_k)
    case tops =>
      intro x after known
      obtain ⟨t, was, _, either⟩ := pushedTag_some known
      obtain ⟨alive, unframed, at_top, j, live, here⟩ := fits.tops x t was
      refine ⟨alive, unframed, ?_, ?_⟩
      · rcases either with ⟨_, _, level⟩ | ⟨_, same⟩
        · intro zero
          omega
        · rw [same]
          exact at_top
      · rcases either with ⟨_, top, _⟩ | ⟨stays, same⟩
        · exact ⟨n, live_new ⟨list, known_n, alive_n⟩ (Ne.symm differ), top.symm⟩
        · rw [same]
          refine ⟨j, live_new live ?_, here⟩
          intro is_k
          exact stays (here.symm.trans (is_k ▸ rfl))
    case down =>
      intro x after j u known own
      obtain ⟨t, was, shape, either⟩ := pushedTag_some known
      rw [shape] at own
      obtain ⟨nodup, kids⟩ := fits.down x t j u was own
      have kid_tag : ∀ y ∈ m.cells x j,
          pushedTag tag (place k) (place n) (tb.level + 1) y =
            some ⟨after.top, u, after.level + 1⟩ := by
        intro y inside
        rcases either with ⟨moved, top, level⟩ | ⟨stays, same⟩
        · rw [pushedTag_moved (kids y inside) moved, top, level]
          have sum : t.level + 1 + (tb.level + 1) = t.level + (tb.level + 1) + 1 := by omega
          simp only [sum]
        · rw [same]
          exact pushedTag_kept (kids y inside) stays
      rw [cells_at]
      by_cases here : x = b ∧ j = i
      · rw [if_yes here]
        obtain ⟨at_b, at_i⟩ := here
        subst at_b
        subst at_i
        rw [known_b] at was
        cases was
        have same_after : after = tb := by
          rcases either with ⟨moved, _⟩ | ⟨_, same⟩
          · exact absurd moved stays_b
          · exact same
        have same_u : u = s := by
          rw [part] at own
          cases own
          rfl
        refine ⟨List.nodup_cons.mpr ⟨not_held known_b part, nodup⟩, ?_⟩
        intro y inside
        rcases List.mem_cons.mp inside with new | old
        · rw [new, pushedTag_moved tag_k rfl, same_after, top_b, same_u, shape_k]
          simp
        · exact kid_tag y old
      · rw [if_no here]
        exact ⟨nodup, kid_tag⟩
    case sole =>
      intro x x' after after' j j' u u' y known known' own own' inside inside'
      obtain ⟨t, was, shape, _⟩ := pushedTag_some known
      obtain ⟨t', was', shape', _⟩ := pushedTag_some known'
      rw [shape] at own
      rw [shape'] at own'
      rcases less inside with ⟨at_b, at_i, new⟩ | old
      · rcases less inside' with ⟨at_b', at_i', _⟩ | old'
        · exact ⟨at_b.trans at_b'.symm, at_i.trans at_i'.symm⟩
        · exact absurd (new ▸ old') (not_held was' own')
      · rcases less inside' with ⟨_, _, new'⟩ | old'
        · exact absurd (new' ▸ old) (not_held was own)
        · exact fits.sole x x' t t' j j' u u' y was was' own own' old old'
    case up =>
      intro y after known deep
      obtain ⟨t, was, shape, either⟩ := pushedTag_some known
      rcases either with ⟨moved, top, level⟩ | ⟨stays, same⟩
      · by_cases at_top : t.level = 0
        · have is_k : y = place k := ((fits.tops y t was).2.2.1 at_top).trans moved
          have same_t : t = ⟨place k, one.shape, 0⟩ := by
            rw [is_k, tag_k] at was
            exact (Option.some.inj was).symm
          refine ⟨b, tb, i, pushedTag_kept known_b stays_b, top_b.trans top.symm, ?_, ?_, ?_⟩
          · rw [level, at_top]
            omega
          · rw [shape, same_t, shape_k]
            exact part
          · rw [cells_at, if_yes ⟨rfl, rfl⟩, is_k]
            exact List.mem_cons_self
        · obtain ⟨x, tx, j, known_x, same_top, above, own, inside⟩ := fits.up y t was at_top
          refine ⟨x, _, j, pushedTag_moved known_x (same_top.trans moved), top.symm, ?_, ?_,
            more inside⟩
          · rw [level]
            try dsimp only
            omega
          · rw [shape]
            exact own
      · rw [same] at deep ⊢
        obtain ⟨x, tx, j, known_x, same_top, above, own, inside⟩ := fits.up y t was deep
        exact ⟨x, tx, j, pushedTag_kept known_x (same_top ▸ stays), same_top, above, own,
          more inside⟩
    case owned =>
      intro x alive unframed
      obtain ⟨t, known⟩ := fits.owned x alive unframed
      by_cases moved : t.top = place k
      · exact ⟨_, pushedTag_moved known moved⟩
      · exact ⟨_, pushedTag_kept known moved⟩
    case srcs =>
      intro j after known t among
      obtain ⟨_, root, was, _, _, _, _, _, _, _, bigger, shape, _, _, from_old⟩ :=
        pushed_root known
      rw [shape] at among
      obtain ⟨t0, among0, same⟩ := List.mem_map.mp among
      rw [← same]
      unfold rename
      split
      · exact fits.known_lt known_n
      · rcases from_old t0 among0 with first | second
        · exact fits.srcs j root was t0 first
        · exact fits.srcs k one known_k t0 second
    case looks =>
      intro x after j u j' root' known look found here sound y inside
      obtain ⟨t, was, shape, either⟩ := pushedTag_some known
      rw [shape] at look
      obtain ⟨other, root, was_root, _, _, _, _, _, _, calm, bigger, srcs_are, old_in, one_in, _⟩ :=
        pushed_root found
      have old_cells : y ∈ m.cells x j := by
        rcases less inside with ⟨at_b, at_i, _⟩ | old
        · rw [at_b, known_b] at was
          cases was
          rw [at_i, part] at look
          cases look
        · exact old
      rw [srcs_are]
      rcases either with ⟨moved, top, _⟩ | ⟨stays, same⟩
      · have is_n : j' = n :=
          (fits.one n j' list root known_n was_root (here.trans top).symm soft).symm
        refine inside_new (fits.looks x t j u k one was look known_k moved.symm
          ((calm sound).2 is_n) y old_cells) (one_in is_n)
      · rw [same] at here
        exact inside_new (fits.looks x t j u j' root was look was_root here (calm sound).1 y
          old_cells) old_in
    case sized =>
      intro x after known
      obtain ⟨t, was, shape, _⟩ := pushedTag_some known
      rw [shape]
      exact fits.sized x t was
    case choice =>
      intro x after known
      obtain ⟨t, was, shape, _⟩ := pushedTag_some known
      rw [shape]
      intro choice
      obtain ⟨j, picked, full⟩ := fits.choice x t was choice
      refine ⟨j, picked, ?_⟩
      rw [cells_at]
      by_cases here : x = b ∧ j = i
      · rw [if_yes here]
        simp
      · rw [if_no here]
        exact full
    case choices =>
      intro j after t y known frozen under
      obtain ⟨_, root, was, _, same_shape, _, same_frozen, _⟩ := pushed_root known
      rw [same_shape] at under
      exact fits.choices_kept kept was (same_frozen.symm.trans frozen) under
    case empties =>
      intro j after known alive soft_after e among
      obtain ⟨other, root, was, same_alive, _, _, same_frozen, _, empty, _⟩ := pushed_root known
      obtain ⟨was_empty, not_i⟩ := empty e among
      have soft_j : root.frozen = false := same_frozen.symm.trans soft_after
      rw [cells_at]
      by_cases here : place j = b ∧ e = i
      · exfalso
        have tag_j := fits.roots j root was (same_alive ▸ alive) soft_j
        rw [here.1, known_b] at tag_j
        cases tag_j
        have same : j = n :=
          fits.one j n root list was known_n (by rw [here.1]; exact top_b) soft_j
        exact not_i same here.2
      · rw [if_no here]
        exact fits.empties j root was (same_alive ▸ alive) soft_j e was_empty
    case outside => exact fits.outside
    case lents =>
      intro j after known lent soft_j
      obtain ⟨_, root, was, _, _, same_lent, same_frozen, _⟩ := pushed_root known
      exact fits.lents j root was (same_lent ▸ lent) (same_frozen.symm.trans soft_j)
    case guests =>
      intro x shape lent
      obtain ⟨j, root, known, here, alive, is_lent, same_shape, same_frozen⟩ :=
        fits.guests x shape lent
      have other : j ≠ k := by
        intro same
        rw [same, known_k] at known
        cases known
        rw [mine] at is_lent
        cases is_lent
      obtain ⟨after, found, alive', shape', lent', frozen', _⟩ :=
        pushed_known (n := n) (i := i) (s := s) (one := one) known other
      exact ⟨j, after, found, here, alive'.trans alive, lent'.trans is_lent,
        shape'.trans same_shape, frozen'.trans same_frozen⟩
    case named =>
      intro j after e known role
      obtain ⟨_, root, was, _, same_shape, _, _, same_param, _⟩ := pushed_root known
      rw [same_shape]
      exact fits.named j root e was (same_param ▸ role)
    case views =>
      intro j after known frozen
      obtain ⟨_, root, was, _, same_shape, same_lent, same_frozen, _⟩ := pushed_root known
      obtain ⟨lent, kinds⟩ := fits.view_kept kept was (same_frozen.symm.trans frozen)
      refine ⟨same_lent.trans lent, ?_⟩
      rw [same_shape]
      exact kinds
    case gazes =>
      intro j after t y e u known frozen sound under look z inside
      obtain ⟨_, root, was, _, same_shape, _, same_frozen, _, _, calm, bigger, srcs_are, old_in,
        _, _⟩ := pushed_root known
      rw [same_shape] at under
      rw [srcs_are]
      exact inside_new (fits.gaze_kept kept was (same_frozen.symm.trans frozen) (calm sound).1
        under look z inside) old_in
    case firms =>
      refine fits.firms_after ?_
      intro x tops u firm seen
      have rename_same : ∀ {names : List Nat}, k ∉ names → names.map (rename k n) = names := by
        intro names absent
        induction names with
        | nil => rfl
        | cons head rest ih =>
          have other : head ≠ k := fun same => absent (by simp [same])
          have rest_out : k ∉ rest := fun inside => absent (List.mem_cons_of_mem _ inside)
          simp [rename, other, ih rest_out]
      have roots_of : ∀ t ∈ tops, ∀ root', (c.pushed n k i s one).root t = some root' →
          root'.alive = true →
          ∃ root, c.root t = some root ∧ root.alive = true ∧ root.shape = root'.shape ∧
            place t = place t ∧
            ∀ y, Firm m.cells root.shape (place t) u y →
              Firm (m.write b i (place k :: m.cells b i)).cells root.shape (place t) u y := by
        intro t _ root' found' alive'
        obtain ⟨_, root, was_root, same_alive, same_shape, _⟩ := pushed_root found'
        have alive_root : root.alive = true := same_alive ▸ alive'
        exact ⟨root, was_root, alive_root, same_shape.symm, rfl, fun y way =>
          fits.firm_write known_b (fun _ z inside => List.mem_cons_of_mem _ inside) was_root
            alive_root way⟩
      dsimp only [Check.pushed] at firm seen
      cases was : c.seen x with
      | null => simp [was] at seen
      | plain => simp [was] at seen
      | gone => simp [was] at seen
      | root j =>
        simp only [was] at firm seen
        by_cases gone : j = k
        · simp [gone] at firm
        · simp [gone] at seen
      | item names t =>
        simp only [was] at firm seen
        by_cases inside : k ∈ names
        · simp [inside] at firm
        · rw [if_no inside] at firm
          rw [rename_same inside] at seen
          refine ⟨firm, ?_, rfl, roots_of⟩
          simp only [Check.pushed, was, rename_same inside]
      | loose names t =>
        simp only [was] at firm seen
        by_cases inside : k ∈ names
        · simp [inside] at firm
        · rw [if_no inside] at firm
          rw [rename_same inside] at seen
          refine ⟨firm, ?_, rfl, roots_of⟩
          simp only [Check.pushed, was, rename_same inside]
    case notes =>
      have grows : ∀ {j : Nat} {root : Root}, c.root j = some root → root.alive = true →
          ∀ u y e, Under m.cells root.shape (place j) u y → ∀ z ∈ m.cells y e,
            z ∈ (m.write b i (place k :: m.cells b i)).cells y e := by
        intro j root _ _ u y e _ z inside
        dsimp only [Machine.write]
        by_cases here : y = b ∧ e = i
        · rw [if_yes here]
          rw [here.1, here.2] at inside
          exact List.mem_cons_of_mem _ inside
        · rw [if_no here]
          exact inside
      refine fits.notes.grown (Nat.le_refl _) (fun r j e found => ⟨(Note.way_left found).1, rfl⟩)
        (fun r j e found => ⟨(Note.came_left found).1, rfl⟩) ?_ ?_
        (fun j root known alive _ => grows known alive)
      · intro j after _ known alive
        obtain ⟨_, root, was, same_alive, same_shape, _⟩ := pushed_root known
        refine ⟨root, was, same_alive ▸ alive, same_shape.symm, rfl, ?_⟩
        rw [pushed_full known was]
        exact fun _ inside => inside
      · intro j after far known
        obtain ⟨_, root, was, _⟩ := pushed_root known
        exact (fits.no_far was far).elim
  exact ⟨fits_after, kept⟩

/-- A look is put into a looking part of a block inside the value of a root: the root
looks into more roots from then on. -/
theorem Fits.looked (fits : Fits frame guest origin place tag c m) {n i : Nat} {list : Root}
    {s : Shape} {b x : Blk} {tb : Tag} {tops : List Nat} (known_n : c.root n = some list)
    (alive_n : list.alive = true) (soft : list.frozen = false) (known_b : tag b = some tb)
    (top_b : tb.top = place n) (part : tb.shape.part i = some (.look s))
    (inside : Inside place tag c m.cells tops s x) (low : ∀ t ∈ tops, t < c.next)
    (old_x : x.1 < m.next) :
    Fits frame guest origin place tag
      (c.put n (list.looking tops i))
      (m.write b i (x :: m.cells b i)) ∧
      Kept frame guest m (m.write b i (x :: m.cells b i)) := by
  have cells_at : ∀ (z : Blk) (j : Nat), (m.write b i (x :: m.cells b i)).cells z j =
      if z = b ∧ j = i then x :: m.cells b i else m.cells z j := fun _ _ => rfl
  have own_cells : ∀ {z : Blk} {t : Tag} {j : Nat} {u : Shape}, tag z = some t →
      t.shape.part j = some (.own u) →
      (m.write b i (x :: m.cells b i)).cells z j = m.cells z j := by
    intro z t j u known own
    rw [cells_at]
    by_cases here : z = b ∧ j = i
    · exfalso
      rw [here.1, known_b] at known
      cases known
      rw [here.2, part] at own
      cases own
    · rw [if_no here]
  have after_root : ∀ {j : Nat} {after : Root},
      (c.put n (list.looking tops i)).root j = some after →
      (j = n ∧ after = (list.looking tops i)) ∨ (j ≠ n ∧ c.root j = some after) := by
    intro j after known
    dsimp only [Check.put] at known
    by_cases here : j = n
    · rw [if_yes here] at known
      exact Or.inl ⟨here, (Option.some.inj known).symm⟩
    · rw [if_no here] at known
      exact Or.inr ⟨here, known⟩
  have old_root : ∀ {j : Nat} {after : Root},
      (c.put n (list.looking tops i)).root j = some after →
      ∃ root, c.root j = some root ∧ after.alive = root.alive ∧ after.shape = root.shape ∧
        after.lent = root.lent ∧ after.frozen = root.frozen ∧ after.param = root.param ∧
        after.stale = root.stale := by
    intro j after known
    rcases after_root known with ⟨here, shape⟩ | ⟨_, was⟩
    · rw [here, shape]
      exact ⟨list, known_n, rfl, rfl, rfl, rfl, rfl, rfl⟩
    · exact ⟨after, was, rfl, rfl, rfl, rfl, rfl, rfl⟩
  have new_root : ∀ {j : Nat} {root : Root}, c.root j = some root →
      ∃ after, (c.put n (list.looking tops i)).root j = some after ∧
        after.alive = root.alive ∧ after.shape = root.shape ∧ after.lent = root.lent ∧
        after.frozen = root.frozen := by
    intro j root known
    dsimp only [Check.put]
    by_cases here : j = n
    · rw [if_yes here]
      rw [here, known_n] at known
      cases known
      exact ⟨_, rfl, rfl, rfl, rfl, rfl⟩
    · rw [if_no here]
      exact ⟨root, known, rfl, rfl, rfl, rfl⟩
  have live_old : ∀ {j : Nat}, (c.put n (list.looking tops i)).Live j → c.Live j := by
    intro j ⟨after, known, alive⟩
    obtain ⟨root, was, same_alive, _⟩ := old_root known
    exact ⟨root, was, same_alive ▸ alive⟩
  have live_new : ∀ {j : Nat}, c.Live j → (c.put n (list.looking tops i)).Live j := by
    intro j ⟨root, known, alive⟩
    obtain ⟨after, found, same_alive, _⟩ := new_root known
    exact ⟨after, found, same_alive.trans alive⟩
  have kept : Kept frame guest m (m.write b i (x :: m.cells b i)) := by
    refine fits.kept (Nat.le_refl _) (fun z differ _ => absurd rfl differ) ?_ (fun _ _ => rfl)
      (fun j rj fj aj _ _ u y e above fixed z inside =>
        fits.fixed_write known_b (fun _ z inside => List.mem_cons_of_mem _ inside) fj aj above
          fixed z inside)
    intro z differ _
    have here : z = b := by
      apply Classical.byContradiction
      intro other
      apply differ
      funext j
      rw [cells_at, if_no (fun both => other both.1)]
    exact ⟨tb, n, list, here ▸ known_b, known_n, top_b.symm, soft,
      Or.inr (Or.inl ⟨i, _, part, Shape.look_loose part⟩)⟩
  have inside_new : ∀ {names : List Nat} {u : Shape} {y : Blk},
      Inside place tag c m.cells names u y →
      Inside place tag (c.put n (list.looking tops i)) (m.write b i (x :: m.cells b i)).cells
        names u y := by
    intro names u y was
    refine was.keep (fun t _ => live_old) (fun tg known top => ⟨tg, known, rfl, top⟩) ?_
    intro t _ root found frozen
    obtain ⟨after, found', _, same_shape, _, same_frozen⟩ := new_root found
    exact ⟨after, found', same_frozen.trans frozen, same_shape, rfl,
      fun u y under => fits.under_kept kept found frozen under⟩
  have fits_after : Fits frame guest origin place tag
      (c.put n (list.looking tops i))
      (m.write b i (x :: m.cells b i)) := by
    constructor
    case unseen =>
      intro j far
      dsimp only [Check.put]
      have other : j ≠ n := by
        intro here
        have low := fits.known_lt known_n
        have beyond : c.next ≤ j := far
        omega
      rw [if_no other]
      exact fits.unseen j far
    case fresh => exact fits.fresh
    case far =>
      intro z j y among
      rw [cells_at] at among
      by_cases here : z = b ∧ j = i
      · rw [if_yes here] at among
        rcases List.mem_cons.mp among with new | old
        · rw [new]
          exact old_x
        · exact fits.far b i y old
      · rw [if_no here] at among
        exact fits.far z j y among
    case low =>
      intro j after known
      obtain ⟨root, was, _⟩ := old_root known
      exact fits.low j root was
    case twin =>
      intro j j' ra rb known_a known_b soft_a soft_b same
      obtain ⟨root_a, was_a, _, _, _, frozen_a, _⟩ := old_root known_a
      obtain ⟨root_b, was_b, _, _, _, frozen_b, _⟩ := old_root known_b
      exact fits.twin j j' root_a root_b was_a was_b (frozen_a.symm.trans soft_a)
        (frozen_b.symm.trans soft_b) same
    case regs =>
      intro r
      exact (fits.regs r).mono (Nat.le_refl _) (fun _ _ => rfl)
        fun names u y _ was => inside_new was
    case alive =>
      intro j after known
      obtain ⟨root, was, same_alive, _⟩ := old_root known
      rw [same_alive]
      exact fits.alive j root was
    case roots =>
      intro j after known alive soft_j
      obtain ⟨root, was, same_alive, same_shape, _, same_frozen, _⟩ := old_root known
      rw [same_shape]
      exact fits.roots j root was (same_alive ▸ alive) (same_frozen.symm.trans soft_j)
    case tops =>
      intro z t known
      obtain ⟨alive, unframed, at_top, j, live, here⟩ := fits.tops z t known
      exact ⟨alive, unframed, at_top, j, live_new live, here⟩
    case down =>
      intro z t j u known own
      rw [own_cells known own]
      exact fits.down z t j u known own
    case sole =>
      intro z z' t t' j j' u u' y known known' own own' among among'
      rw [own_cells known own] at among
      rw [own_cells known' own'] at among'
      exact fits.sole z z' t t' j j' u u' y known known' own own' among among'
    case up =>
      intro y t known deep
      obtain ⟨z, tz, j, known_z, top, level, own, among⟩ := fits.up y t known deep
      refine ⟨z, tz, j, known_z, top, level, own, ?_⟩
      rw [own_cells known_z own]
      exact among
    case owned => exact fits.owned
    case srcs =>
      intro j after known t among
      rcases after_root known with ⟨_, shape⟩ | ⟨_, was⟩
      · rw [shape] at among
        rcases List.mem_append.mp among with new | old
        · exact low t new
        · exact fits.srcs n list known_n t old
      · exact fits.srcs j after was t among
    case looks =>
      intro z t j u j' root' known look found here sound y among
      rw [cells_at] at among
      rcases after_root found with ⟨is_n, shape⟩ | ⟨other, was⟩
      · rw [shape] at sound ⊢
        try dsimp only at sound ⊢
        have old_case : y ∈ m.cells z j →
            Inside place tag (c.put n (list.looking tops i))
              (m.write b i (x :: m.cells b i)).cells (tops ++ list.srcs) u y := by
          intro old
          exact inside_new ((fits.looks z t j u n list known look known_n (is_n ▸ here) sound y
            old).wider fun k at_k => List.mem_append.mpr (Or.inr at_k))
        by_cases at_b : z = b ∧ j = i
        · rw [if_yes at_b] at among
          rcases List.mem_cons.mp among with new | old
          · rw [at_b.1, known_b] at known
            cases known
            rw [at_b.2, part] at look
            cases look
            rw [new]
            exact inside_new (inside.wider fun k at_k => List.mem_append.mpr (Or.inl at_k))
          · exact old_case (by rw [at_b.1, at_b.2]; exact old)
        · rw [if_no at_b] at among
          exact old_case among
      · have old : y ∈ m.cells z j := by
          by_cases at_b : z = b ∧ j = i
          · exfalso
            rw [at_b.1, known_b] at known
            cases known
            exact other
              (fits.one n j' list root' known_n was (here.trans top_b).symm soft).symm
          · rw [if_no at_b] at among
            exact among
        exact inside_new (fits.looks z t j u j' root' known look was here sound y old)
    case sized => exact fits.sized
    case choice =>
      intro y t known choice
      obtain ⟨j, picked, full⟩ := fits.choice y t known choice
      refine ⟨j, picked, ?_⟩
      rw [cells_at]
      by_cases here : y = b ∧ j = i
      · rw [if_yes here]
        simp
      · rw [if_no here]
        exact full
    case choices =>
      intro j after t y known frozen under
      rcases after_root known with ⟨_, shape⟩ | ⟨_, was⟩
      · exfalso
        rw [shape] at frozen
        have wrong : list.frozen = true := frozen
        rw [soft] at wrong
        cases wrong
      · exact fits.choices_kept kept was frozen under
    case empties =>
      intro j after known alive soft_j e among
      rw [cells_at]
      rcases after_root known with ⟨is_n, shape⟩ | ⟨other, was⟩
      · rw [shape] at among
        have parts := List.mem_filter.mp among
        have not_i : e ≠ i := by simpa using parts.2
        rw [if_no (fun both => not_i both.2), is_n]
        exact fits.empties n list known_n alive_n soft e parts.1
      · have differ : ¬(place j = b ∧ e = i) := by
          intro both
          have tag_j := fits.roots j after was alive soft_j
          rw [both.1, known_b] at tag_j
          cases tag_j
          exact other
            (fits.one j n after list was known_n (by rw [both.1]; exact top_b) soft_j)
        rw [if_no differ]
        exact fits.empties j after was alive soft_j e among
    case outside => exact fits.outside
    case lents =>
      intro j after known lent soft_j
      obtain ⟨root, was, _, _, same_lent, same_frozen, _⟩ := old_root known
      exact fits.lents j root was (same_lent ▸ lent) (same_frozen.symm.trans soft_j)
    case guests =>
      intro z shape lent
      obtain ⟨j, root, known, here, alive, is_lent, same_shape, same_frozen⟩ :=
        fits.guests z shape lent
      obtain ⟨after, found, alive', shape', lent', frozen'⟩ := new_root known
      exact ⟨j, after, found, here, alive'.trans alive, lent'.trans is_lent,
        shape'.trans same_shape, frozen'.trans same_frozen⟩
    case named =>
      intro j after e known role
      obtain ⟨root, was, _, same_shape, _, _, same_param, _⟩ := old_root known
      rw [same_shape]
      exact fits.named j root e was (same_param ▸ role)
    case views =>
      intro j after known frozen
      rcases after_root known with ⟨_, shape⟩ | ⟨_, was⟩
      · exfalso
        rw [shape] at frozen
        have wrong : list.frozen = true := frozen
        rw [soft] at wrong
        cases wrong
      · exact fits.view_kept kept was frozen
    case gazes =>
      intro j after t y e u known frozen sound under look z among
      rcases after_root known with ⟨_, shape⟩ | ⟨_, was⟩
      · exfalso
        rw [shape] at frozen
        have wrong : list.frozen = true := frozen
        rw [soft] at wrong
        cases wrong
      · exact inside_new (fits.gaze_kept kept was frozen sound under look z among)
    case firms =>
      refine fits.firms_after ?_
      intro r names u firm seen
      refine ⟨firm, rfl, rfl, ?_⟩
      intro t _ root' found' alive'
      have grows : ∀ {root : Root}, c.root t = some root → root.alive = true →
          ∀ y, Firm m.cells root.shape (place t) u y →
            Firm (m.write b i (x :: m.cells b i)).cells root.shape (place t) u y :=
        fun found alive y way =>
          fits.firm_write known_b (fun _ z inside => List.mem_cons_of_mem _ inside) found alive
            way
      rcases after_root found' with ⟨here, shape⟩ | ⟨_, was⟩
      · subst here
        rw [shape] at alive'
        refine ⟨list, known_n, alive_n, ?_, rfl, grows known_n alive_n⟩
        rw [shape]
        rfl
      · exact ⟨root', was, alive', rfl, rfl, grows was alive'⟩
    case notes =>
      have grows : ∀ {j : Nat} {root : Root}, c.root j = some root → root.alive = true →
          ∀ u y e, Under m.cells root.shape (place j) u y → ∀ z ∈ m.cells y e,
            z ∈ (m.write b i (x :: m.cells b i)).cells y e := by
        intro j root _ _ u y e _ z inside
        dsimp only [Machine.write]
        by_cases here : y = b ∧ e = i
        · rw [if_yes here]
          rw [here.1, here.2] at inside
          exact List.mem_cons_of_mem _ inside
        · rw [if_no here]
          exact inside
      refine fits.notes.grown (Nat.le_refl _) (fun r j e found => ⟨found, rfl⟩)
        (fun r j e found => ⟨found, rfl⟩) ?_ ?_ (fun j root known alive _ => grows known alive)
      · intro j after _ known alive
        rcases after_root known with ⟨here, shape⟩ | ⟨_, was⟩
        · subst here
          subst shape
          exact ⟨list, known_n, alive_n, rfl, rfl, fun _ inside => inside⟩
        · exact ⟨after, was, alive, rfl, rfl, fun _ inside => inside⟩
      · intro j after far known
        rcases after_root known with ⟨here, _⟩ | ⟨_, was⟩
        · subst here
          exact (fits.no_far known_n far).elim
        · exact (fits.no_far was far).elim
  exact ⟨fits_after, kept⟩

end Tz.Ledger
