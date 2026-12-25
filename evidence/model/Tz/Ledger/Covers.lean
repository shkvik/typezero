import Tz.Ledger.Safety

/-!
When one state of the check may stand for another. A loop comes back to its head with other
numbers of roots and with other things in its registers, and the check has to know that the
state it holds at the head still describes the machine.

`head` covers `after` when: every register of `head` says of the value no more than `after`
says; the alive roots of the two are the same, one for one, up to their numbers; and the
looks a value of `head` holds look into no fewer roots. Then whatever `after` describes,
`head` describes too.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}

/-- Which root of the second list stands at the place of the root `a` in the first. -/
def paired (a : Nat) : List Nat → List Nat → Option Nat
  | x :: xs, b :: bs => if x = a then some b else paired a xs bs
  | _, _ => none

/-- Which root of `after` a root of `head` is: the registers that point at it tell first,
then the registers that point into its value. A root no register points at keeps its
number. -/
def Check.turned (head after : Check) (width : Nat) (a : Nat) : Nat :=
  let whole := (List.range width).findSome? fun r =>
    match head.seen r, after.seen r with
    | .root x, .root b => if x = a then some b else none
    | _, _ => none
  let inner := (List.range width).findSome? fun r =>
    match head.seen r, after.seen r with
    | .item xs _, .item bs _ => paired a xs bs
    | .loose xs _, .loose bs _ => paired a xs bs
    | _, _ => none
  whole.getD (inner.getD a)

/-- The roots `bs` are among the roots `as`, turned. -/
def coversTops (turn : Nat → Nat) (next : Nat) (as bs : List Nat) : Bool :=
  as.all (fun a => decide (a < next)) && bs.all fun b => as.any fun a => turn a == b

/-- The register of `head` is a look at one of the roots `as`, and the register of `after`
is an owner of the root `b`, which is one of them: the block of a root is a part of its own
value. Nothing is said of the way to it, so the look must not be held for firm. -/
def Check.coversOwner (head after : Check) (turn : Nat → Nat) (r : Nat) (as : List Nat)
    (s : Shape) (b : Nat) : Bool :=
  !head.firm r && coversTops turn head.next as [b] &&
    match after.root b with
    | some root => root.shape == s
    | none => false

def Check.coversSeen (head after : Check) (turn : Nat → Nat) (r : Nat) : Bool :=
  match head.seen r, after.seen r with
  | .gone, _ => true
  | .null, .null => true
  | .plain, .plain => true
  | .root a, .root b => turn a == b && decide (a < head.next)
  | .item as s, .item bs t => s == t && coversTops turn head.next as bs
  | .loose as s, .loose bs t => s == t && coversTops turn head.next as bs
  | .loose as s, .item bs t => s == t && coversTops turn head.next as bs
  | .loose as _, .null => as.all (fun a => decide (a < head.next))
  | .item as s, .root b => head.coversOwner after turn r as s b
  | .loose as s, .root b => head.coversOwner after turn r as s b
  | _, _ => false

def Check.coversRoot (head after : Check) (turn : Nat → Nat) (a : Nat) : Bool :=
  match head.root a with
  | none => true
  | some root =>
    root.alive && root.srcs.all (fun s => decide (s < head.next)) &&
      match after.root (turn a) with
      | some other =>
        other.alive && other.shape == root.shape &&
          (root.stale ||
            (!other.stale && other.srcs.all fun t => root.srcs.any fun s => turn s == t)) &&
          other.lent == root.lent && other.frozen == root.frozen &&
          other.param == root.param && root.empty.all (fun e => other.empty.contains e) &&
          root.full.all (fun e => other.full.contains e)
      | none => false

/-- Every alive root of `after` is a root of `head`. -/
def Check.coversBack (head after : Check) (turn : Nat → Nat) (b : Nat) : Bool :=
  match after.root b with
  | some other => !other.alive || (List.range head.next).any fun a => head.live a && turn a == b
  | none => true

/-- Two roots of `head` are two roots of `after`. -/
def Check.coversApart (head : Check) (turn : Nat → Nat) (a : Nat) : Bool :=
  (List.range head.next).all fun k =>
    !(head.live a && head.live k && turn a == turn k) || a == k

/-- A look the head holds for firm is held for firm. -/
def Check.coversFirm (head after : Check) (r : Nat) : Bool :=
  !head.firm r || after.firm r ||
    match head.seen r with
    | .item _ _ => false
    | .loose _ _ => false
    | _ => true

/-- The root the pair speaks of has a number the check gave. -/
def nextOf (next : Nat) : Option (Nat × Nat) → Bool
  | some (n, _) => decide (n < next)
  | none => true

/-- What the head says of a part of the block of a root, `after` says too, of the root that
stands for it. -/
def coversSpot (turn : Nat → Nat) (next : Nat) : Option (Nat × Nat) → Option (Nat × Nat) → Bool
  | none, _ => true
  | some (n, i), some (k, j) => decide (n < next) && turn n == k && i == j
  | some _, none => false

/-- What one state says of a register, the other says too, or the register holds nothing
there. -/
def Check.bears (after : Check) (turn : Nat → Nat) (next r : Nat)
    (mine other : Option (Nat × Nat)) : Bool :=
  coversSpot turn next mine other || (after.seen r == .null && nextOf next mine)

/-- What the head notes of a register, `after` notes too, or the register holds nothing. -/
def Check.coversNote (head after : Check) (turn : Nat → Nat) (r : Nat) : Bool :=
  after.bears turn head.next r (head.note r).way (after.note r).way &&
    after.bears turn head.next r (head.note r).came (after.note r).came

/-- What the check knows without the parts that hold something and without the notes. -/
def Check.bald (c : Check) : Check :=
  c.refilled (fun _ _ => []) fun _ => {}

/-- The first state with only those notes and full parts that the other one bears out. -/
def Check.meet (c other : Check) (width : Nat) : Check :=
  c.refilled
    (fun a full =>
      match other.root (c.turned other width a) with
      | some root => full.filter root.full.contains
      | none => [])
    fun r =>
      { way :=
          if other.bears (c.turned other width) c.next r (c.note r).way (other.note r).way then
            (c.note r).way
          else none
        came :=
          if other.bears (c.turned other width) c.next r (c.note r).came (other.note r).came then
            (c.note r).came
          else none }

/-- The other state bears out every note and every full part of the first. -/
def Check.borne (c other : Check) (width : Nat) : Bool :=
  (List.range width).all (c.coversNote other (c.turned other width)) &&
    (List.range c.next).all fun a =>
      match c.root a, other.root (c.turned other width a) with
      | some root, some known => root.full.all known.full.contains
      | some root, none => root.full.isEmpty
      | none, _ => true

def Check.covers (head after : Check) (width : Nat) : Bool :=
  (List.range width).all (head.coversSeen after (head.turned after width)) &&
    (List.range head.next).all (head.coversRoot after (head.turned after width)) &&
    (List.range after.next).all (head.coversBack after (head.turned after width)) &&
    (List.range head.next).all (head.coversApart (head.turned after width)) &&
    (List.range width).all (head.coversFirm after) &&
    (List.range width).all (head.coversNote after (head.turned after width))

/-- The state cut to what can be tested: the registers from `width` on hold something that
may be freed, and no root has a number the check did not give yet. -/
def Check.narrowed (c : Check) (width : Nat) : Check :=
  { seen := fun r => if r < width then c.seen r else .gone
    root := fun n => if n < c.next then c.root n else none
    next := c.next
    firm := c.firm
    note := fun r => if r < width then c.note r else {} }

theorem coversTops_some {turn : Nat → Nat} {next : Nat} {as bs : List Nat}
    (covered : coversTops turn next as bs = true) :
    (∀ a ∈ as, a < next) ∧ ∀ b ∈ bs, ∃ a ∈ as, turn a = b := by
  unfold coversTops at covered
  simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq, List.any_eq_true,
    beq_iff_eq] at covered
  exact covered

theorem coversRoot_some {head after : Check} {turn : Nat → Nat} {a : Nat} {root : Root}
    (covered : head.coversRoot after turn a = true) (known : head.root a = some root) :
    root.alive = true ∧ (∀ s ∈ root.srcs, s < head.next) ∧
      ∃ other, after.root (turn a) = some other ∧ other.alive = true ∧
        other.shape = root.shape ∧
        (root.stale = false →
          other.stale = false ∧ ∀ t ∈ other.srcs, ∃ s ∈ root.srcs, turn s = t) ∧
        other.lent = root.lent ∧ other.frozen = root.frozen ∧ other.param = root.param ∧
        (∀ e ∈ root.empty, e ∈ other.empty) ∧ ∀ e ∈ root.full, e ∈ other.full := by
  unfold Check.coversRoot at covered
  rw [known] at covered
  dsimp only at covered
  cases found : after.root (turn a) with
  | none =>
    rw [found] at covered
    simp at covered
  | some other =>
    rw [found] at covered
    simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq, beq_iff_eq,
      Bool.or_eq_true, List.any_eq_true, Bool.not_eq_true', List.contains_eq_mem] at covered
    obtain ⟨⟨alive, low⟩, ⟨⟨⟨⟨⟨⟨⟨alive_other, shape_other⟩, rest⟩, lent_other⟩,
      frozen_other⟩, param_other⟩, empty_other⟩, full_other⟩⟩ := covered
    refine ⟨alive, low, other, rfl, alive_other, shape_other, ?_, lent_other,
      frozen_other, param_other, empty_other, full_other⟩
    intro sound
    rcases rest with stale | ⟨sound_other, sources⟩
    · rw [sound] at stale
      cases stale
    · exact ⟨sound_other, sources⟩

theorem coversSpot_some {turn : Nat → Nat} {next n i : Nat} {other : Option (Nat × Nat)}
    (covered : coversSpot turn next (some (n, i)) other = true) :
    n < next ∧ other = some (turn n, i) := by
  cases other with
  | none => simp [coversSpot] at covered
  | some pair =>
    obtain ⟨k, j⟩ := pair
    simp only [coversSpot, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at covered
    obtain ⟨⟨low, same⟩, part⟩ := covered
    exact ⟨low, by rw [same, part]⟩

/-- One side of `coversNote`: the other state notes the same, or it knows that there is
nothing. -/
theorem coversSpot_or {turn : Nat → Nat} {next n i : Nat} {other : Option (Nat × Nat)}
    {empty : Bool} (covered : (coversSpot turn next (some (n, i)) other ||
      (empty && nextOf next (some (n, i)))) = true) :
    n < next ∧ (other = some (turn n, i) ∨ empty = true) := by
  simp only [Bool.or_eq_true, Bool.and_eq_true] at covered
  rcases covered with same | ⟨nothing, low⟩
  · exact ⟨(coversSpot_some same).1, Or.inl (coversSpot_some same).2⟩
  · exact ⟨by simpa [nextOf] using low, Or.inr nothing⟩

theorem coversOwner_some {head after : Check} {turn : Nat → Nat} {r b : Nat}
    {as : List Nat} {s : Shape} (covered : head.coversOwner after turn r as s b = true) :
    head.firm r = false ∧ (∀ a ∈ as, a < head.next) ∧
      (∀ k ∈ [b], ∃ a ∈ as, turn a = k) ∧
      ∃ root, after.root b = some root ∧ root.shape = s := by
  unfold Check.coversOwner at covered
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at covered
  obtain ⟨⟨loose, tops⟩, whole⟩ := covered
  obtain ⟨low, mapped⟩ := coversTops_some tops
  refine ⟨loose, low, mapped, ?_⟩
  cases known : after.root b with
  | none => simp [known] at whole
  | some root =>
    rw [known] at whole
    exact ⟨root, rfl, beq_iff_eq.mp whole⟩

/-- The block of a root is inside the value of that root. -/
theorem Fits.inside_self {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check}
    {m : Machine} (fits : Fits frame guest origin place tag c m) {n : Nat} {root : Root}
    (known : c.root n = some root) :
    Inside place tag c m.cells [n] root.shape (place n) := by
  intro living
  obtain ⟨other, found, alive⟩ := living n (by simp)
  rw [known] at found
  cases found
  refine ⟨n, by simp, ?_⟩
  cases frozen : root.frozen with
  | false => exact Or.inl ⟨_, fits.roots n root known alive frozen, rfl, rfl⟩
  | true => exact Or.inr ⟨root, known, frozen, .self⟩

/-- What `after` describes, `head` describes too, with its roots turned. -/
theorem Fits.covered {place : Nat → Blk} {tag : Blk → Option Tag} {head after : Check}
    {m : Machine} {width : Nat} (fits : Fits frame guest origin place tag after m)
    (wide : ∀ r, width ≤ r → head.seen r = .gone)
    (bare : ∀ r, width ≤ r → head.note r = {})
    (trimmed : ∀ n, head.next ≤ n → head.root n = none)
    (covers : head.covers after width = true) :
    Fits frame guest origin (fun a => place (head.turned after width a)) tag head m := by
  unfold Check.covers at covers
  simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range] at covers
  obtain ⟨⟨⟨⟨⟨seen_ok, root_ok⟩, back_ok⟩, apart_ok⟩, firm_ok⟩, note_ok⟩ := covers
  have low_of : ∀ {a : Nat} {root : Root}, head.root a = some root → a < head.next := by
    intro a root known
    apply Nat.lt_of_not_le
    intro far
    rw [trimmed a far] at known
    cases known
  have rooted : ∀ {a : Nat} {root : Root}, head.root a = some root →
      root.alive = true ∧ (∀ s ∈ root.srcs, s < head.next) ∧
        ∃ other, after.root (head.turned after width a) = some other ∧ other.alive = true ∧
          other.shape = root.shape ∧
          (root.stale = false → other.stale = false ∧
            ∀ t ∈ other.srcs, ∃ s ∈ root.srcs, head.turned after width s = t) ∧
          other.lent = root.lent ∧ other.frozen = root.frozen ∧ other.param = root.param ∧
          (∀ e ∈ root.empty, e ∈ other.empty) ∧ ∀ e ∈ root.full, e ∈ other.full :=
    fun known => coversRoot_some (root_ok _ (low_of known)) known
  have live_on : ∀ {a : Nat}, head.Live a → after.Live (head.turned after width a) := by
    intro a ⟨root, known, _⟩
    obtain ⟨_, _, other, found, alive, _⟩ := rooted known
    exact ⟨other, found, alive⟩
  have back : ∀ {b : Nat}, after.Live b →
      ∃ a, head.Live a ∧ head.turned after width a = b := by
    intro b ⟨other, found, alive⟩
    have test := back_ok b (fits.known_lt found)
    unfold Check.coversBack at test
    rw [found] at test
    simp only [alive, Bool.not_true, Bool.false_or, List.any_eq_true, List.mem_range,
      Bool.and_eq_true, beq_iff_eq] at test
    obtain ⟨a, _, live, same⟩ := test
    exact ⟨a, live_iff.mp live, same⟩
  have single : ∀ {a k : Nat}, head.Live a → head.Live k →
      head.turned after width a = head.turned after width k → a = k := by
    intro a k live_a live_k same
    obtain ⟨root_a, known_a, _⟩ := id live_a
    obtain ⟨root_k, known_k, _⟩ := id live_k
    have test := apart_ok a (low_of known_a)
    unfold Check.coversApart at test
    simp only [List.all_eq_true, List.mem_range] at test
    have one := test k (low_of known_k)
    simp only [live_iff.mpr live_a, live_iff.mpr live_k, same, Bool.and_self, beq_self_eq_true,
      Bool.not_true, Bool.false_or, beq_iff_eq] at one
    exact one
  have live_of_root : ∀ {a : Nat} {root : Root}, head.root a = some root → head.Live a :=
    fun known => ⟨_, known, (rooted known).1⟩
  -- A block inside the value of roots of `after` is inside the value of the roots of
  -- `head` that stand for them.
  have inside_on : ∀ {as bs : List Nat} {s : Shape} {x : Blk},
      (∀ b ∈ bs, ∃ a ∈ as, head.turned after width a = b) →
      Inside place tag after m.cells bs s x →
      Inside (fun a => place (head.turned after width a)) tag head m.cells as s x := by
    intro as bs s x mapped inside living
    obtain ⟨b, among, within⟩ := inside (by
      intro b among
      obtain ⟨a, at_a, same⟩ := mapped b among
      rw [← same]
      exact live_on (living a at_a))
    obtain ⟨a, at_a, same⟩ := mapped b among
    refine ⟨a, at_a, ?_⟩
    rcases within with ⟨tg, known, shape, top⟩ | ⟨other, found, frozen, under⟩
    · exact Or.inl ⟨tg, known, shape, by rw [top, ← same]⟩
    · obtain ⟨root, known_a, _⟩ := living a at_a
      obtain ⟨_, _, other', found', _, same_shape, _, _, same_frozen, _⟩ := rooted known_a
      rw [same, found] at found'
      cases found'
      refine Or.inr ⟨root, known_a, same_frozen.symm.trans frozen, ?_⟩
      rw [← same_shape]
      try dsimp only
      rw [same]
      exact under
  constructor
  case unseen => exact trimmed
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro a root known
    obtain ⟨_, _, other, found, _⟩ := rooted known
    exact fits.low _ other found
  case twin =>
    intro a k ra rk known_a known_k soft_a soft_k same
    obtain ⟨_, _, other_a, found_a, _, _, _, _, frozen_a, _⟩ := rooted known_a
    obtain ⟨_, _, other_k, found_k, _, _, _, _, frozen_k, _⟩ := rooted known_k
    exact single (live_of_root known_a) (live_of_root known_k)
      (fits.twin _ _ other_a other_k found_a found_k (frozen_a.trans soft_a)
        (frozen_k.trans soft_k) same)
  case regs =>
    intro r
    by_cases inside : r < width
    · have test := seen_ok r inside
      have agree := fits.regs r
      unfold Check.coversSeen at test
      cases head_seen : head.seen r with
      | gone => trivial
      | null =>
        cases after_seen : after.seen r with
        | null =>
          rw [after_seen] at agree
          exact agree
        | _ => simp [head_seen, after_seen] at test
      | plain =>
        cases after_seen : after.seen r with
        | plain =>
          rw [after_seen] at agree
          exact agree
        | _ => simp [head_seen, after_seen] at test
      | root a =>
        cases after_seen : after.seen r with
        | root b =>
          simp only [head_seen, after_seen, Bool.and_eq_true, beq_iff_eq,
            decide_eq_true_eq] at test
          rw [after_seen] at agree
          refine ⟨test.2, ?_⟩
          try dsimp only
          rw [test.1]
          exact agree.2
        | _ => simp [head_seen, after_seen] at test
      | item as s =>
        cases after_seen : after.seen r with
        | item bs t =>
          simp only [head_seen, after_seen, Bool.and_eq_true, beq_iff_eq] at test
          obtain ⟨low, mapped⟩ := coversTops_some test.2
          rw [after_seen] at agree
          obtain ⟨_, x, value, among⟩ := agree
          exact ⟨low, x, value, inside_on mapped (test.1 ▸ among)⟩
        | root b =>
          simp only [head_seen, after_seen] at test
          obtain ⟨_, low, mapped, root, known, shape⟩ := coversOwner_some test
          rw [after_seen] at agree
          exact ⟨low, _, agree.2, inside_on mapped (shape ▸ fits.inside_self known)⟩
        | _ => simp [head_seen, after_seen] at test
      | loose as s =>
        cases after_seen : after.seen r with
        | loose bs t =>
          simp only [head_seen, after_seen, Bool.and_eq_true, beq_iff_eq] at test
          obtain ⟨low, mapped⟩ := coversTops_some test.2
          rw [after_seen] at agree
          obtain ⟨_, either⟩ := agree
          refine ⟨low, ?_⟩
          rcases either with nothing | ⟨x, value, among⟩
          · exact Or.inl nothing
          · exact Or.inr ⟨x, value, inside_on mapped (test.1 ▸ among)⟩
        | item bs t =>
          simp only [head_seen, after_seen, Bool.and_eq_true, beq_iff_eq] at test
          obtain ⟨low, mapped⟩ := coversTops_some test.2
          rw [after_seen] at agree
          obtain ⟨_, x, value, among⟩ := agree
          exact ⟨low, Or.inr ⟨x, value, inside_on mapped (test.1 ▸ among)⟩⟩
        | null =>
          simp only [head_seen, after_seen, List.all_eq_true, decide_eq_true_eq] at test
          rw [after_seen] at agree
          exact ⟨test, Or.inl agree⟩
        | root b =>
          simp only [head_seen, after_seen] at test
          obtain ⟨_, low, mapped, root, known, shape⟩ := coversOwner_some test
          rw [after_seen] at agree
          exact ⟨low, Or.inr ⟨_, agree.2, inside_on mapped (shape ▸ fits.inside_self known)⟩⟩
        | _ => simp [head_seen, after_seen] at test
    · rw [wide r (Nat.le_of_not_lt inside)]
      trivial
  case alive =>
    intro a root known
    obtain ⟨alive, _, other, found, alive_other, _⟩ := rooted known
    rw [alive]
    try dsimp only
    rw [fits.alive _ other found]
    exact alive_other
  case roots =>
    intro a root known alive soft
    obtain ⟨_, _, other, found, alive_other, same_shape, _, _, same_frozen, _⟩ := rooted known
    rw [← same_shape]
    exact fits.roots _ other found alive_other (same_frozen.trans soft)
  case tops =>
    intro x t known
    obtain ⟨alive, unframed, at_top, b, live, here⟩ := fits.tops x t known
    obtain ⟨a, live_a, same⟩ := back live
    exact ⟨alive, unframed, at_top, a, live_a, by rw [← here, ← same]⟩
  case down => exact fits.down
  case sole => exact fits.sole
  case up => exact fits.up
  case owned => exact fits.owned
  case srcs =>
    intro a root known
    exact (rooted known).2.1
  case looks =>
    intro x t i s a root known look found here sound y inside
    obtain ⟨_, _, other, found_other, _, _, more, _⟩ := rooted found
    obtain ⟨sound_other, mapped⟩ := more sound
    exact inside_on mapped
      (fits.looks x t i s _ other known look found_other here sound_other y inside)
  case sized => exact fits.sized
  case choice => exact fits.choice
  case choices =>
    intro a root t y known frozen under
    obtain ⟨_, _, other, found, _, same_shape, _, _, same_frozen, _⟩ := rooted known
    rw [← same_shape] at under
    exact fits.choices _ other t y found (same_frozen.trans frozen) under
  case empties =>
    intro a root known alive soft_a e among
    obtain ⟨_, _, other, found, alive_other, _, _, _, same_frozen, _, empty, _⟩ := rooted known
    exact fits.empties _ other found alive_other (same_frozen.trans soft_a) e (empty e among)
  case outside => exact fits.outside
  case lents =>
    intro a root known lent soft
    obtain ⟨_, _, other, found, _, _, _, same_lent, same_frozen, _⟩ := rooted known
    exact fits.lents _ other found (same_lent.trans lent) (same_frozen.trans soft)
  case guests =>
    intro x shape lent
    obtain ⟨b, other, found, here, alive, is_lent, same_shape, same_frozen⟩ :=
      fits.guests x shape lent
    obtain ⟨a, ⟨root, known, live⟩, same⟩ := back ⟨other, found, alive⟩
    obtain ⟨_, _, other', found', _, shape', _, lent', frozen', _⟩ := rooted known
    rw [same, found] at found'
    cases found'
    refine ⟨a, root, known, ?_, live, lent'.symm.trans is_lent, shape'.symm.trans same_shape,
      frozen'.symm.trans same_frozen⟩
    try dsimp only
    rw [same]
    exact here
  case named =>
    intro a root i known role
    obtain ⟨_, _, other, found, _, same_shape, _, _, _, same_param, _⟩ := rooted known
    rw [← same_shape]
    exact fits.named _ other i found (same_param.trans role)
  case views =>
    intro a root known frozen
    obtain ⟨_, _, other, found, _, same_shape, _, same_lent, same_frozen, _⟩ := rooted known
    obtain ⟨lent, kinds⟩ := fits.views _ other found (same_frozen.trans frozen)
    refine ⟨same_lent.symm.trans lent, ?_⟩
    rw [← same_shape]
    exact kinds
  case gazes =>
    intro a root t y i s known frozen sound under look z inside
    obtain ⟨_, _, other, found, _, same_shape, more, _, same_frozen, _⟩ := rooted known
    obtain ⟨sound_other, mapped⟩ := more sound
    rw [← same_shape] at under
    exact inside_on mapped
      (fits.gazes _ other t y i s found (same_frozen.trans frozen) sound_other under look z
        inside)
  case firms =>
    intro r tops s x firm seen value live
    have inside : r < width := by
      apply Nat.lt_of_not_le
      intro far
      rw [wide r far] at seen
      rcases seen with wrong | wrong <;> cases wrong
    have firm_after : after.firm r = true := by
      have test := firm_ok r inside
      unfold Check.coversFirm at test
      rcases seen with item | loose
      · simpa [firm, item] using test
      · simpa [firm, loose] using test
    have test := seen_ok r inside
    have agree := fits.regs r
    unfold Check.coversSeen at test
    have found_after : ∃ bs, (after.seen r = .item bs s ∨ after.seen r = .loose bs s) ∧
        ∀ b ∈ bs, ∃ a ∈ tops, head.turned after width a = b := by
      rcases seen with item | loose
      · cases after_seen : after.seen r with
        | item bs t =>
          simp only [item, after_seen, Bool.and_eq_true, beq_iff_eq] at test
          obtain ⟨_, mapped⟩ := coversTops_some test.2
          exact ⟨bs, Or.inl (by rw [test.1]), mapped⟩
        | root b =>
          simp only [item, after_seen] at test
          rw [(coversOwner_some test).1] at firm
          cases firm
        | _ => simp [item, after_seen] at test
      · cases after_seen : after.seen r with
        | loose bs t =>
          simp only [loose, after_seen, Bool.and_eq_true, beq_iff_eq] at test
          obtain ⟨_, mapped⟩ := coversTops_some test.2
          exact ⟨bs, Or.inr (by rw [test.1]), mapped⟩
        | item bs t =>
          simp only [loose, after_seen, Bool.and_eq_true, beq_iff_eq] at test
          obtain ⟨_, mapped⟩ := coversTops_some test.2
          exact ⟨bs, Or.inl (by rw [test.1]), mapped⟩
        | null =>
          rw [after_seen] at agree
          rw [value] at agree
          cases agree
        | root b =>
          simp only [loose, after_seen] at test
          rw [(coversOwner_some test).1] at firm
          cases firm
        | _ => simp [loose, after_seen] at test
    obtain ⟨bs, seen_after, mapped⟩ := found_after
    have live_after : ∀ b ∈ bs, after.Live b := by
      intro b among
      obtain ⟨a, at_a, same⟩ := mapped b among
      rw [← same]
      exact live_on (live a at_a)
    obtain ⟨b, among, other, found, way⟩ :=
      fits.firms r bs s x firm_after seen_after value live_after
    obtain ⟨a, at_a, same⟩ := mapped b among
    obtain ⟨root, known_a, _⟩ := live a at_a
    obtain ⟨_, _, other', found', _, same_shape, _⟩ := rooted known_a
    rw [same, found] at found'
    cases found'
    refine ⟨a, at_a, root, known_a, ?_⟩
    rw [← same_shape]
    try dsimp only
    rw [same]
    exact way
  case notes =>
    have noted : ∀ {r n i}, (head.note r).way = some (n, i) ∨ (head.note r).came = some (n, i) →
        r < width := by
      intro r n i found
      apply Nat.lt_of_not_le
      intro far
      rw [bare r far] at found
      rcases found with wrong | wrong <;> cases wrong
    have empty_reg : ∀ r, (after.seen r == .null) = true → m.reg r = .null := by
      intro r nothing
      have agree := fits.regs r
      rw [beq_iff_eq.mp nothing] at agree
      exact agree
    have ways_on : ∀ {r n i}, (head.note r).way = some (n, i) → n < head.next ∧
        ((after.note r).way = some (head.turned after width n, i) ∨ m.reg r = .null) := by
      intro r n i found
      have test := note_ok r (noted (Or.inl found))
      unfold Check.coversNote Check.bears at test
      rw [Bool.and_eq_true, found] at test
      obtain ⟨low, either⟩ := coversSpot_or test.1
      exact ⟨low, either.imp id (empty_reg r)⟩
    have cames_on : ∀ {r n i}, (head.note r).came = some (n, i) → n < head.next ∧
        ((after.note r).came = some (head.turned after width n, i) ∨ m.reg r = .null) := by
      intro r n i found
      have test := note_ok r (noted (Or.inr found))
      unfold Check.coversNote Check.bears at test
      rw [Bool.and_eq_true, found] at test
      obtain ⟨low, either⟩ := coversSpot_or test.2
      exact ⟨low, either.imp id (empty_reg r)⟩
    exact {
      low_way := fun r n i found => (ways_on found).1
      low_came := fun r n i found => (cames_on found).1
      ways := fun r n i x root found value known alive => by
        obtain ⟨_, _, other, found_other, alive_other, same_shape, _⟩ := rooted known
        rcases (ways_on found).2 with noted_other | nothing
        · rw [← same_shape]
          exact fits.notes.ways r _ i x other noted_other value found_other alive_other
        · rw [nothing] at value
          cases value
      cames := fun r n i root found some_value known alive => by
        obtain ⟨_, _, other, found_other, alive_other, _⟩ := rooted known
        rcases (cames_on found).2 with noted_other | nothing
        · exact fits.notes.cames r _ i other noted_other some_value found_other alive_other
        · exact absurd nothing some_value
      fulls := fun n root i known alive inside => by
        obtain ⟨_, _, other, found_other, alive_other, _, _, _, _, _, _, full⟩ := rooted known
        exact fits.notes.fulls _ other i found_other alive_other (full i inside) }

end Tz.Ledger
