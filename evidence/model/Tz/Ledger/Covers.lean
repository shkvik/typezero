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

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)} {origin : Nat → Option Blk}

/-- Which root of the second list stands at the place of the root `a` in the first. -/
def paired (a : Nat) : List Nat → List Nat → Option Nat
  | x :: xs, b :: bs => if x = a then some b else paired a xs bs
  | _, _ => none

/-- Which root of `after` a root of `head` is: the registers that point at it or into its
value tell. A root no register points at keeps its number. -/
def Check.turned (head after : Check) (width : Nat) (a : Nat) : Nat :=
  ((List.range width).findSome? fun r =>
    match head.seen r, after.seen r with
    | .root x, .root b => if x = a then some b else none
    | .item xs _, .item bs _ => paired a xs bs
    | .loose xs _, .loose bs _ => paired a xs bs
    | _, _ => none).getD a

/-- The roots `bs` are among the roots `as`, turned. -/
def coversTops (turn : Nat → Nat) (next : Nat) (as bs : List Nat) : Bool :=
  as.all (fun a => decide (a < next)) && bs.all fun b => as.any fun a => turn a == b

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
          other.param == root.param && root.empty.all (fun e => other.empty.contains e)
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

def Check.covers (head after : Check) (width : Nat) : Bool :=
  (List.range width).all (head.coversSeen after (head.turned after width)) &&
    (List.range head.next).all (head.coversRoot after (head.turned after width)) &&
    (List.range after.next).all (head.coversBack after (head.turned after width)) &&
    (List.range head.next).all (head.coversApart (head.turned after width))

/-- The state cut to what can be tested: the registers from `width` on hold something that
may be freed, and no root has a number the check did not give yet. -/
def Check.narrowed (c : Check) (width : Nat) : Check :=
  { seen := fun r => if r < width then c.seen r else .gone
    root := fun n => if n < c.next then c.root n else none
    next := c.next }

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
        ∀ e ∈ root.empty, e ∈ other.empty := by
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
    obtain ⟨⟨alive, low⟩, ⟨⟨⟨⟨⟨⟨alive_other, shape_other⟩, rest⟩, lent_other⟩,
      frozen_other⟩, param_other⟩, empty_other⟩⟩ := covered
    refine ⟨alive, low, other, rfl, alive_other, shape_other, ?_, lent_other,
      frozen_other, param_other, empty_other⟩
    intro sound
    rcases rest with stale | ⟨sound_other, sources⟩
    · rw [sound] at stale
      cases stale
    · exact ⟨sound_other, sources⟩

/-- What `after` describes, `head` describes too, with its roots turned. -/
theorem Fits.covered {place : Nat → Blk} {tag : Blk → Option Tag} {head after : Check}
    {m : Machine} {width : Nat} (fits : Fits frame guest origin place tag after m)
    (wide : ∀ r, width ≤ r → head.seen r = .gone)
    (trimmed : ∀ n, head.next ≤ n → head.root n = none)
    (covers : head.covers after width = true) :
    Fits frame guest origin (fun a => place (head.turned after width a)) tag head m := by
  unfold Check.covers at covers
  simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range] at covers
  obtain ⟨⟨⟨seen_ok, root_ok⟩, back_ok⟩, apart_ok⟩ := covers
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
          ∀ e ∈ root.empty, e ∈ other.empty :=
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
      (∀ b ∈ bs, ∃ a ∈ as, head.turned after width a = b) → Inside place tag after bs s x →
      Inside (fun a => place (head.turned after width a)) tag head as s x := by
    intro as bs s x mapped inside living
    obtain ⟨tg, known, shape, b, among, top⟩ := inside (by
      intro b among
      obtain ⟨a, at_a, same⟩ := mapped b among
      rw [← same]
      exact live_on (living a at_a))
    obtain ⟨a, at_a, same⟩ := mapped b among
    exact ⟨tg, known, shape, a, at_a, by rw [top, ← same]⟩
  constructor
  case unseen => exact trimmed
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro a root known
    obtain ⟨_, _, other, found, _⟩ := rooted known
    exact fits.low _ other found
  case one =>
    intro a k ra rk known_a known_k same
    obtain ⟨_, _, other_a, found_a, _⟩ := rooted known_a
    obtain ⟨_, _, other_k, found_k, _⟩ := rooted known_k
    exact single (live_of_root known_a) (live_of_root known_k)
      (fits.one _ _ other_a other_k found_a found_k same)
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
    intro a root known alive
    obtain ⟨_, _, other, found, alive_other, same_shape, _⟩ := rooted known
    rw [← same_shape]
    exact fits.roots _ other found alive_other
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
  case empties =>
    intro a root known alive e among
    obtain ⟨_, _, other, found, alive_other, _, _, _, _, _, empty⟩ := rooted known
    exact fits.empties _ other found alive_other e (empty e among)
  case outside => exact fits.outside
  case lents =>
    intro a root known lent
    obtain ⟨_, _, other, found, _, _, _, same_lent, _⟩ := rooted known
    exact fits.lents _ other found (same_lent.trans lent)
  case guests =>
    intro x shape frozen lent
    obtain ⟨b, other, found, here, alive, is_lent, same_shape, same_frozen⟩ :=
      fits.guests x shape frozen lent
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
    obtain ⟨_, _, other, found, _, _, _, _, _, same_param, _⟩ := rooted known
    exact fits.named _ other i found (same_param.trans role)

end Tz.Ledger
