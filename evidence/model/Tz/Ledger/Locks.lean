import Tz.Ledger.Changes

/-!
A value of the function's own is locked: every owning part of its block is fixed from then
on. The machine does nothing. The proof holds the block for a block of the locked shape,
and the check forgets what pointed into the value, so nothing is left that knew the block
by the shape it had.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}
  {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

theorem Shape.lockIn_partIn : ∀ (s : Shape) (i : Nat), s.lockIn.partIn i = s.partIn i
  | .leaf, i => by cases i <;> rfl
  | .knot _ _, i => by cases i <;> rfl
  | .var _, i => by cases i <;> rfl
  | .own _ _, 0 => rfl
  | .look _ _, 0 => rfl
  | .fix _ _, 0 => rfl
  | .pick _ _, 0 => rfl
  | .own _ rest, i + 1 => Shape.lockIn_partIn rest i
  | .look _ rest, i + 1 => Shape.lockIn_partIn rest i
  | .fix _ rest, i + 1 => Shape.lockIn_partIn rest i
  | .pick _ rest, i + 1 => Shape.lockIn_partIn rest i

theorem Shape.lockIn_widthIn : ∀ (s : Shape), s.lockIn.widthIn = s.widthIn
  | .leaf => rfl
  | .knot _ _ => rfl
  | .var _ => rfl
  | .own _ rest => congrArg (· + 1) (Shape.lockIn_widthIn rest)
  | .look _ rest => congrArg (· + 1) (Shape.lockIn_widthIn rest)
  | .fix _ rest => congrArg (· + 1) (Shape.lockIn_widthIn rest)
  | .pick _ rest => congrArg (· + 1) (Shape.lockIn_widthIn rest)

theorem Shape.lockIn_flat (s : Shape) : s.lockIn.flat = s.lockIn := by
  cases s <;> rfl

/-- A locked block has the parts it had. -/
theorem Shape.locked_part (s : Shape) (i : Nat) : s.locked.part i = s.part i := by
  unfold Shape.part Shape.locked
  rw [Shape.lockIn_flat, Shape.lockIn_partIn]

theorem Shape.locked_width (s : Shape) : s.locked.width = s.width := by
  unfold Shape.width Shape.locked
  rw [Shape.lockIn_flat, Shape.lockIn_widthIn]

/-- A shape that is the locked shape written out, as a type that holds itself is, has the
parts of the block that was locked. -/
theorem Shape.lock_part {s shape : Shape} (same : shape.flat = s.locked) (i : Nat) :
    shape.part i = s.part i := by
  rw [← Shape.locked_part s i]
  unfold Shape.part
  rw [same]
  unfold Shape.locked
  rw [Shape.lockIn_flat]

theorem Shape.lock_width {s shape : Shape} (same : shape.flat = s.locked) :
    shape.width = s.width := by
  rw [← Shape.locked_width s]
  unfold Shape.width
  rw [same]
  unfold Shape.locked
  rw [Shape.lockIn_flat]

theorem Shape.plainIn_partIn : ∀ (s : Shape) (i : Nat), s.plainIn.partIn i = s.partIn i
  | .leaf, i => by cases i <;> rfl
  | .knot _ _, i => by cases i <;> rfl
  | .var _, i => by cases i <;> rfl
  | .own _ _, 0 => rfl
  | .look _ _, 0 => rfl
  | .fix _ _, 0 => rfl
  | .pick _ _, 0 => rfl
  | .own _ rest, i + 1 => Shape.plainIn_partIn rest i
  | .look _ rest, i + 1 => Shape.plainIn_partIn rest i
  | .fix _ rest, i + 1 => Shape.plainIn_partIn rest i
  | .pick _ rest, i + 1 => Shape.plainIn_partIn rest i

theorem Shape.plainIn_widthIn : ∀ (s : Shape), s.plainIn.widthIn = s.widthIn
  | .leaf => rfl
  | .knot _ _ => rfl
  | .var _ => rfl
  | .own _ rest => congrArg (· + 1) (Shape.plainIn_widthIn rest)
  | .look _ rest => congrArg (· + 1) (Shape.plainIn_widthIn rest)
  | .fix _ rest => congrArg (· + 1) (Shape.plainIn_widthIn rest)
  | .pick _ rest => congrArg (· + 1) (Shape.plainIn_widthIn rest)

/-- A shape that names the parts of the locked block, whether it marks some of them as
standing for a class or not, has the parts of the block that was locked. -/
theorem Shape.plain_part {s shape : Shape} (same : shape.flat.plainIn = s.locked.plainIn)
    (i : Nat) : shape.part i = s.part i := by
  rw [← Shape.locked_part s i]
  unfold Shape.part
  rw [← Shape.plainIn_partIn shape.flat i, same, Shape.plainIn_partIn]
  unfold Shape.locked
  rw [Shape.lockIn_flat]

theorem Shape.plain_width {s shape : Shape} (same : shape.flat.plainIn = s.locked.plainIn) :
    shape.width = s.width := by
  rw [← Shape.locked_width s]
  unfold Shape.width
  rw [← Shape.plainIn_widthIn shape.flat, same, Shape.plainIn_widthIn]
  unfold Shape.locked
  rw [Shape.lockIn_flat]

/-- The parts of values after the block `b` is locked. -/
def lockedTag (tag : Blk → Option Tag) (b : Blk) (s : Shape) (z : Blk) : Option Tag :=
  if z = b then some ⟨b, s, 0⟩ else tag z

/-- A value of the function's own is locked: the check describes the machine after. -/
theorem Fits.locked (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) (alive : root.alive = true) (mine : root.lent = false)
    {shape : Shape} (parts : ∀ i, shape.part i = root.shape.part i)
    (wide : shape.width = root.shape.width) (chosen : shape.Chosen (m.cells (place n))) :
    Fits frame guest origin place (lockedTag tag (place n) shape)
      (c.locked n root shape) m := by
  have soft : root.frozen = false := fits.soft_of_own known mine
  have tag_b : tag (place n) = some ⟨place n, root.shape, 0⟩ :=
    fits.roots n root known alive soft
  have root_n : (c.locked n root shape).root n = some
      { alive := true, shape := shape, srcs := root.srcs
        stale := root.stale || root.srcs.contains n } := by
    simp [Check.locked, Check.put]
  have root_other : ∀ {j : Nat}, j ≠ n → (c.locked n root shape).root j = (c.changed n).root j := by
    intro j other
    simp [Check.locked, Check.put, other]
  -- What the check says of a root after, said of what it said before.
  have root_was : ∀ {j : Nat} {now : Root}, (c.locked n root shape).root j = some now →
      ∃ was, c.root j = some was ∧ now.alive = was.alive ∧ now.lent = was.lent ∧
        now.frozen = was.frozen ∧ now.srcs = was.srcs ∧
        (now.stale = false → was.stale = false ∧ n ∉ was.srcs) ∧
        (j ≠ n → now.shape = was.shape ∧ now.param = was.param ∧
          ∀ e ∈ now.empty, e ∈ was.empty) ∧
        (j = n → now.shape = shape ∧ now.param = none ∧ now.empty = []) := by
    intro j now found
    by_cases here : j = n
    · subst here
      rw [root_n] at found
      cases found
      refine ⟨root, known, alive.symm, mine.symm, soft.symm, rfl, ?_, fun other => absurd rfl other,
        fun _ => ⟨rfl, rfl, rfl⟩⟩
      intro sound
      simp only [Bool.or_eq_false_iff, List.contains_eq_mem, decide_eq_false_iff_not] at sound
      exact sound
    · rw [root_other here] at found
      obtain ⟨was, old_root, same_alive, same_shape, same_lent, same_frozen, same_param,
        same_srcs, calm, empty⟩ := changed_root found
      exact ⟨was, old_root, same_alive, same_lent, same_frozen, same_srcs, calm,
        fun _ => ⟨same_shape, same_param, fun e among => (empty e among).2⟩,
        fun same => absurd same here⟩
  have root_now : ∀ {j : Nat} {was : Root}, c.root j = some was → j ≠ n →
      ∃ now, (c.locked n root shape).root j = some now ∧ now.alive = was.alive ∧
        now.shape = was.shape ∧ now.lent = was.lent ∧ now.frozen = was.frozen := by
    intro j was found other
    obtain ⟨now, found_now, same_alive, same_shape, same_lent, same_frozen, _⟩ :=
      changed_known (n := n) found
    exact ⟨now, (root_other other).trans found_now, same_alive, same_shape, same_lent,
      same_frozen⟩
  have live_was : ∀ {j : Nat}, (c.locked n root shape).Live j → c.Live j := by
    intro j ⟨now, found, live⟩
    obtain ⟨was, old_root, same_alive, _⟩ := root_was found
    exact ⟨was, old_root, same_alive ▸ live⟩
  have live_now : ∀ {j : Nat}, c.Live j → (c.locked n root shape).Live j := by
    intro j ⟨was, found, live⟩
    by_cases here : j = n
    · subst here
      exact ⟨_, root_n, rfl⟩
    · obtain ⟨now, found_now, same_alive, _⟩ := root_now found here
      exact ⟨now, found_now, same_alive.trans live⟩
  have same_tag : ∀ {z : Blk} {t : Tag}, tag z = some t → z ≠ place n →
      lockedTag tag (place n) shape z = some t := by
    intro z t found other
    unfold lockedTag
    rw [if_no other]
    exact found
  have deep_tag : ∀ {z : Blk} {t : Tag}, tag z = some t → t.level ≠ 0 →
      lockedTag tag (place n) shape z = some t := by
    intro z t found deep
    refine same_tag found ?_
    intro here
    rw [here, tag_b] at found
    cases found
    exact deep rfl
  have top_tag : lockedTag tag (place n) shape (place n) =
      some ⟨place n, shape, 0⟩ := by
    unfold lockedTag
    rw [if_yes rfl]
  -- A tag after is the tag before, but for the shape of the locked block, which has the
  -- parts it had.
  have tag_was : ∀ {z : Blk} {t : Tag}, lockedTag tag (place n) shape z = some t →
      ∃ t0, tag z = some t0 ∧ t0.top = t.top ∧ t0.level = t.level ∧
        (∀ i, t0.shape.part i = t.shape.part i) ∧ t0.shape.width = t.shape.width := by
    intro z t found
    unfold lockedTag at found
    by_cases here : z = place n
    · rw [if_yes here] at found
      cases found
      refine ⟨⟨place n, root.shape, 0⟩, ?_, rfl, rfl,
        fun i => (parts i).symm, wide.symm⟩
      rw [here]
      exact tag_b
    · rw [if_no here] at found
      exact ⟨t, found, rfl, rfl, fun _ => rfl, rfl⟩
  have tag_now : ∀ {z : Blk} {t0 : Tag}, tag z = some t0 →
      ∃ t, lockedTag tag (place n) shape z = some t ∧ t0.top = t.top ∧
        t0.level = t.level ∧ ∀ i, t0.shape.part i = t.shape.part i := by
    intro z t0 found
    by_cases here : z = place n
    · rw [here, tag_b] at found
      cases found
      refine ⟨⟨place n, shape, 0⟩, ?_, rfl, rfl,
        fun i => (parts i).symm⟩
      rw [here]
      exact top_tag
    · exact ⟨t0, same_tag found here, rfl, rfl, fun _ => rfl⟩
  have inside_new : ∀ {tops : List Nat} {u : Shape} {y : Blk}, n ∉ tops →
      Inside place tag c m.cells tops u y →
      Inside place (lockedTag tag (place n) shape) (c.locked n root shape) m.cells
        tops u y := by
    intro tops u y apart inside living
    obtain ⟨t, among, within⟩ := inside fun t among => live_was (living t among)
    obtain ⟨root_t, found_t, _⟩ := live_was (living t among)
    have other : t ≠ n := fun same => apart (same ▸ among)
    refine ⟨t, among, ?_⟩
    rcases within with ⟨tg, known_y, shape_y, top⟩ | ⟨view, found, frozen, under⟩
    · refine Or.inl ⟨tg, same_tag known_y ?_, shape_y, top⟩
      intro here
      rw [here, tag_b] at known_y
      cases known_y
      exact fits.apart found_t known other soft top.symm
    · obtain ⟨now, found_now, _, same_shape, _, same_frozen⟩ := root_now found other
      refine Or.inr ⟨now, found_now, same_frozen.trans frozen, ?_⟩
      rw [same_shape]
      exact under
  constructor
  case unseen =>
    intro j far
    have other : j ≠ n := by
      intro here
      rw [here] at far
      rw [fits.unseen n far] at known
      cases known
    rw [root_other other]
    dsimp only [Check.changed]
    rw [fits.unseen j far]
    rfl
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro j now found
    obtain ⟨was, old_root, _⟩ := root_was found
    exact fits.low j was old_root
  case twin =>
    intro j j' ra rb found_a found_b soft_a soft_b same
    obtain ⟨was_a, old_a, _, _, frozen_a, _⟩ := root_was found_a
    obtain ⟨was_b, old_b, _, _, frozen_b, _⟩ := root_was found_b
    exact fits.twin j j' was_a was_b old_a old_b (frozen_a.symm.trans soft_a)
      (frozen_b.symm.trans soft_b) same
  case regs =>
    intro r
    have agree := (fits.regs r).changed (c' := c.locked n root shape) (n := n)
      (keep := fun _ => false) (spares := fun _ => false) (sides := fun _ => false)
      (place' := place)
      (tag' := lockedTag tag (place n) shape) (cells' := m.cells) (Nat.le_refl _)
      (fun _ _ => rfl) fun tops u y _ apart inside =>
        inside_new (apart.elim id fun kept => Bool.noConfusion kept.1) inside
    exact agree
  case alive =>
    intro j now found
    obtain ⟨was, old_root, same_alive, _⟩ := root_was found
    rw [same_alive]
    exact fits.alive j was old_root
  case roots =>
    intro j now found live soft_j
    obtain ⟨was, old_root, same_alive, _, same_frozen, _, _, other, here⟩ := root_was found
    by_cases at_n : j = n
    · rw [(here at_n).1, at_n]
      exact top_tag
    · rw [(other at_n).1]
      exact same_tag (fits.roots j was old_root (same_alive ▸ live)
        (same_frozen.symm.trans soft_j)) (fits.apart old_root known at_n soft)
  case tops =>
    intro z t found
    obtain ⟨t0, was, top, level, _⟩ := tag_was found
    obtain ⟨live, unframed, at_top, j, living, here⟩ := fits.tops z t0 was
    exact ⟨live, unframed, fun flat => top ▸ at_top (level.trans flat), j, live_now living,
      here.trans top⟩
  case down =>
    intro z t i s found own
    obtain ⟨t0, was, top, level, parts, _⟩ := tag_was found
    obtain ⟨nodup, kids⟩ := fits.down z t0 i s was ((parts i).trans own)
    refine ⟨nodup, fun y inside => ?_⟩
    rw [← top, ← level]
    exact deep_tag (kids y inside) (Nat.succ_ne_zero _)
  case sole =>
    intro z z' t t' i i' s s' y found found' own own' inside inside'
    obtain ⟨t0, was, _, _, parts, _⟩ := tag_was found
    obtain ⟨t0', was', _, _, parts', _⟩ := tag_was found'
    exact fits.sole z z' t0 t0' i i' s s' y was was' ((parts i).trans own)
      ((parts' i').trans own') inside inside'
  case up =>
    intro y t found deep
    obtain ⟨t0, was, top, level, parts, _⟩ := tag_was found
    have same : t0 = t := by
      have now := deep_tag was (level ▸ deep)
      rw [found] at now
      exact (Option.some.inj now).symm
    subst same
    obtain ⟨x, tx, i, known_x, top_x, level_x, own, inside⟩ := fits.up y t0 was deep
    obtain ⟨tx', now_x, top', level', parts'⟩ := tag_now known_x
    exact ⟨x, tx', i, now_x, top' ▸ top_x, level' ▸ level_x, (parts' i).symm.trans own, inside⟩
  case owned =>
    intro z live unframed
    obtain ⟨t0, found⟩ := fits.owned z live unframed
    obtain ⟨t, now, _⟩ := tag_now found
    exact ⟨t, now⟩
  case srcs =>
    intro j now found s among
    obtain ⟨was, old_root, _, _, _, same_srcs, _⟩ := root_was found
    exact fits.srcs j was old_root s (same_srcs ▸ among)
  case looks =>
    intro z t i s j now found look found_root here sound y inside
    obtain ⟨t0, was, top, _, parts, _⟩ := tag_was found
    obtain ⟨was_root, old_root, _, _, _, same_srcs, calm, _⟩ := root_was found_root
    rw [same_srcs]
    exact inside_new (calm sound).2
      (fits.looks z t0 i s j was_root was ((parts i).trans look) old_root (here.trans top.symm)
        (calm sound).1 y inside)
  case sized =>
    intro z t found
    obtain ⟨t0, was, _, _, _, width⟩ := tag_was found
    rw [← width]
    exact fits.sized z t0 was
  case choice =>
    intro z t found
    unfold lockedTag at found
    by_cases here : z = place n
    · rw [if_yes here] at found
      cases found
      rw [here]
      exact chosen
    · rw [if_no here] at found
      exact fits.choice z t found
  case choices =>
    intro j now t y found frozen under
    obtain ⟨was, old_root, _, _, same_frozen, _, _, other, _⟩ := root_was found
    have at_other : j ≠ n := by
      intro at_n
      rw [at_n, known] at old_root
      cases old_root
      rw [same_frozen, soft] at frozen
      cases frozen
    rw [(other at_other).1] at under
    exact fits.choices j was t y old_root (same_frozen.symm.trans frozen) under
  case empties =>
    intro j now found live soft_j e among
    obtain ⟨was, old_root, same_alive, _, same_frozen, _, _, other, here⟩ := root_was found
    by_cases at_n : j = n
    · rw [(here at_n).2.2] at among
      cases among
    · exact fits.empties j was old_root (same_alive ▸ live) (same_frozen.symm.trans soft_j) e
        ((other at_n).2.2 e among)
  case outside => exact fits.outside
  case lents =>
    intro j now found lent soft_j
    obtain ⟨was, old_root, _, same_lent, same_frozen, _⟩ := root_was found
    exact fits.lents j was old_root (same_lent ▸ lent) (same_frozen.symm.trans soft_j)
  case guests =>
    intro z form lent
    obtain ⟨j, was, found, here, live, is_lent, same_shape, same_frozen⟩ :=
      fits.guests z form lent
    have other : j ≠ n := by
      intro at_n
      rw [at_n, known] at found
      cases found
      rw [mine] at is_lent
      cases is_lent
    obtain ⟨now, found_now, alive', shape', lent', frozen'⟩ := root_now found other
    exact ⟨j, now, found_now, here, alive'.trans live, lent'.trans is_lent,
      shape'.trans same_shape, frozen'.trans same_frozen⟩
  case named =>
    intro j now e found role
    obtain ⟨was, old_root, _, _, _, _, _, other, here⟩ := root_was found
    by_cases at_n : j = n
    · rw [(here at_n).2.1] at role
      cases role
    · rw [(other at_n).1]
      exact fits.named j was e old_root ((other at_n).2.1 ▸ role)
  case views =>
    intro j now found frozen
    obtain ⟨was, old_root, _, same_lent, same_frozen, _, _, other, _⟩ := root_was found
    have at_other : j ≠ n := by
      intro at_n
      rw [at_n, known] at old_root
      cases old_root
      rw [same_frozen, soft] at frozen
      cases frozen
    obtain ⟨lent, kinds⟩ := fits.views j was old_root (same_frozen.symm.trans frozen)
    refine ⟨same_lent.trans lent, ?_⟩
    rw [(other at_other).1]
    exact kinds
  case gazes =>
    intro j now t y e u found frozen sound under look z among
    obtain ⟨was, old_root, _, _, same_frozen, same_srcs, calm, other, _⟩ := root_was found
    have at_other : j ≠ n := by
      intro at_n
      rw [at_n, known] at old_root
      cases old_root
      rw [same_frozen, soft] at frozen
      cases frozen
    rw [(other at_other).1] at under
    rw [same_srcs]
    exact inside_new (calm sound).2 (fits.gazes j was t y e u old_root
      (same_frozen.symm.trans frozen) (calm sound).1 under look z among)
  case firms =>
    refine fits.firms_after ?_
    intro r tops u firm seen
    have old_seen : c.seen r = (c.changed n).seen r ∧ n ∉ tops := by
      have seen' : (c.changed n).seen r = .item tops u ∨ (c.changed n).seen r = .loose tops u :=
        seen
      dsimp only [Check.changed] at seen' ⊢
      cases was : c.seen r with
      | null => rw [was] at seen'; simp at seen'
      | plain => rw [was] at seen'; simp at seen'
      | gone => rw [was] at seen'; simp at seen'
      | root j => rw [was] at seen'; simp at seen'
      | item names t =>
        rw [was] at seen'
        by_cases among : n ∈ names
        · simp [among] at seen'
        · simp [among] at seen' ⊢
          rw [← seen'.1]
          exact among
      | loose names t =>
        rw [was] at seen'
        by_cases among : n ∈ names
        · simp [among] at seen'
        · simp [among] at seen' ⊢
          rw [← seen'.1]
          exact among
    refine ⟨firm, old_seen.1, rfl, ?_⟩
    intro t among root' found' alive'
    have other : t ≠ n := fun same => old_seen.2 (same ▸ among)
    obtain ⟨was, old_root, same_alive, _, _, _, _, shapes, _⟩ := root_was found'
    exact ⟨was, old_root, same_alive ▸ alive', (shapes other).1.symm, rfl, fun _ way => way⟩
  case notes =>
    -- Nothing is noted any more of the root that is locked.
    have way_was : ∀ {r j e : Nat}, ((c.locked n root shape).note r).way = some (j, e) →
        (c.note r).way = some (j, e) ∧ j ≠ n := by
      intro r j e found
      have both := Note.way_left found
      exact ⟨both.1, by simpa using both.2⟩
    have came_was : ∀ {r j e : Nat}, ((c.locked n root shape).note r).came = some (j, e) →
        (c.note r).came = some (j, e) ∧ j ≠ n := by
      intro r j e found
      have both := Note.came_left found
      exact ⟨both.1, by simpa using both.2⟩
    constructor
    · intro r j e found
      exact fits.notes.low_way r j e (way_was found).1
    · intro r j e found
      exact fits.notes.low_came r j e (came_was found).1
    · intro r j e x now found value known_j live
      obtain ⟨was, other⟩ := way_was found
      obtain ⟨old, old_root, same_alive, _, _, _, _, shapes, _⟩ := root_was known_j
      rw [(shapes other).1]
      exact fits.notes.ways r j e x old was value old_root (same_alive ▸ live)
    · intro r j e now found value known_j live
      obtain ⟨was, other⟩ := came_was found
      obtain ⟨old, old_root, same_alive, _⟩ := root_was known_j
      exact fits.notes.cames r j e old was value old_root (same_alive ▸ live)
    · intro j now e known_j live inside
      by_cases here : j = n
      · rw [here, root_n] at known_j
        cases known_j
        cases inside
      · rw [root_other here] at known_j
        obtain ⟨old, old_root, same_alive, _⟩ := changed_root known_j
        exact fits.notes.fulls j old e old_root (same_alive ▸ live)
          (changed_full known_j old_root e inside).1

end Tz.Ledger
