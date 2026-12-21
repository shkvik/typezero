import Tz.Ledger.Calls

/-!
The caller after a call: the state the check holds by the signature describes the machine
the callee came back with.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

open Check

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {roots : List (Option Nat)} {params : List Param} {place1 : Nat → Blk}
  {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

/-- A part of a value the callee could not change is a part of the same value, of the same
shape, after the call. -/
theorem Back.kept_tag (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params)
    (back : Back place tag m roots params place1 tag1 c1 m1) {x : Blk} {tg : Tag} {k : Nat}
    {root : Root} (known : tag x = some tg) (found : c.root k = some root)
    (here : place k = tg.top) (calm : shaken roots params k = false) :
    ∃ now, backTag (calleeFrame place tag m roots params) tag tag1 x = some now ∧
      now.shape = tg.shape ∧ now.top = tg.top := by
  cases role : passed roots params k with
  | none =>
    refine ⟨tg, ?_, rfl, rfl⟩
    rw [backTag_in (part_in fits passing known found here role)]
    exact known
  | some param =>
    have out := part_out (m := m) known here role
    rw [backTag_out out]
    cases pass : param.pass with
    | own =>
      have moved : shaken roots params k = true := shaken_true.mpr ⟨param, role, Or.inl pass⟩
      rw [calm] at moved
      cases moved
    | read =>
      obtain ⟨_, _, t1, known1, shape1, top1⟩ :=
        back.read_tree fits passing role pass known here.symm
      exact ⟨t1, known1, shape1, top1.trans here⟩
    | lent =>
      have leaf : param.shape.owns = false := by
        cases value : param.shape.owns with
        | false => rfl
        | true =>
          have moved : shaken roots params k = true :=
            shaken_true.mpr ⟨param, role, Or.inr ⟨pass, value⟩⟩
          rw [calm] at moved
          cases moved
      have not_own : param.pass ≠ .own := by
        rw [pass]
        exact fun wrong => nomatch wrong
      obtain ⟨root0, found0, alive0, shape0, _⟩ := passing k param role
      rw [found] at found0
      cases found0
      obtain ⟨n, root_n, found_n, _, there, under⟩ := fits.tag_under tg.level known rfl
      have same := fits.one n k root_n root found_n found (there.trans here.symm)
      subst same
      rw [found] at found_n
      cases found_n
      have at_top : tg.shape = root.shape ∧ x = place n := by
        rcases under_iff.mp under with both | ⟨i, u, kid, part, _⟩
        · exact both
        · have owns := Shape.part_own_owns part
          rw [shape0, leaf] at owns
          cases owns
      obtain ⟨j, root1, found1, same_place, alive1, _, shape1, _⟩ :=
        back.link fits passing role not_own
      have top_tag := back.exit.roots j root1 found1 alive1
      rw [same_place] at top_tag
      refine ⟨⟨place n, root1.shape, 0⟩, by rw [at_top.2]; exact top_tag, ?_, here⟩
      show root1.shape = tg.shape
      rw [at_top.1, shape0]
      exact shape1

/-- The caller after the call. -/
theorem Back.fits (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params)
    (back : Back place tag m roots params place1 tag1 c1 m1)
    (gives : Option (Shape × List Nat)) (out into : Nat)
    (finished : c1.finished gives out = true)
    (listed : ∀ (i n : Nat), roots[i]? = some (some n) → n < c.next) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1)
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2)))
      { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  obtain ⟨won, others⟩ := finished_parts back.exit finished
  have old : ∀ {k : Nat} {root : Root}, c.root k = some root → k ≠ c.next := by
    intro k root known same
    have low := fits.known_lt known
    omega
  have same_place : ∀ {k : Nat}, k ≠ c.next →
      (if k = c.next then prize m1 out else place k) = place k := fun other => if_no other
  have after_root : ∀ {k : Nat} {after : Root},
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2))).root k = some after →
      (k = c.next ∧ ∃ shape names, gives = some (shape, names) ∧
          after = { alive := true, shape := shape, srcs := sources roots names }) ∨
        (k ≠ c.next ∧ (c.called roots params).root k = some after) := by
    intro k after known
    by_cases same : k = c.next
    · rw [answered_root, called_next, if_yes same] at known
      cases gives with
      | none => cases known
      | some form =>
        exact Or.inl ⟨same, form.1, form.2, rfl, (Option.some.inj known).symm⟩
    · rw [answered_root, called_next, if_no same] at known
      exact Or.inr ⟨same, known⟩
  have keep_root : ∀ {k : Nat} {root : Root}, c.root k = some root →
      given roots params k = false →
      ∃ after, ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots form.2))).root k = some after ∧
        after.alive = root.alive ∧ after.shape = root.shape ∧ after.lent = root.lent ∧
        after.frozen = root.frozen := by
    intro k root known kept
    obtain ⟨after, found, facts⟩ := called_known known kept
    refine ⟨after, ?_, facts⟩
    rw [answered_root, called_next, if_no (old known)]
    exact found
  have live_old : ∀ {k : Nat}, k ≠ c.next →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2))).Live k →
      c.Live k ∧ given roots params k = false := by
    intro k other ⟨after, known, alive⟩
    rcases after_root known with ⟨same, _⟩ | ⟨_, found⟩
    · exact absurd same other
    · obtain ⟨kept, root, was, same_alive, _⟩ := called_root found
      exact ⟨⟨root, was, same_alive ▸ alive⟩, kept⟩
  have live_keep : ∀ {k : Nat}, c.Live k → given roots params k = false →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2))).Live k := by
    intro k ⟨root, known, alive⟩ kept
    obtain ⟨after, found, same_alive, _⟩ := keep_root known kept
    exact ⟨after, found, same_alive.trans alive⟩
  have won_root : ∀ {shape : Shape} {names : List Nat}, gives = some (shape, names) →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2))).root c.next =
        some { alive := true, shape := shape, srcs := sources roots names } := by
    intro shape names is_given
    rw [answered_root, called_next, if_yes rfl, is_given]
    rfl
  have exit_out : ∀ {x : Blk} {t1 : Tag}, tag1 x = some t1 →
      ¬calleeFrame place tag m roots params x :=
    fun known1 => (back.exit.tops _ _ known1).2.1
  -- The block of a root the caller still holds, when the root was not passed, is in the
  -- frame of the callee.
  have root_framed : ∀ {k : Nat} {root : Root}, c.root k = some root →
      passed roots params k = none → calleeFrame place tag m roots params (place k) := by
    intro k root known role
    refine ⟨fits.low k root known, ?_⟩
    intro t known_t n param role_n
    have live : root.alive = true := by
      rw [← fits.alive k root known]
      exact (fits.tops _ t known_t).1
    have first := fits.roots k root known live
    rw [known_t] at first
    cases first
    obtain ⟨other_root, found_n, _⟩ := passing n param role_n
    refine fits.other known found_n ?_
    intro same
    rw [same, role_n] at role
    cases role
  -- The block that is given back is no root the caller still holds.
  have prize_new : ∀ {form : Shape × List Nat}, gives = some form →
      ∀ {k : Nat} {root : Root}, c.root k = some root → given roots params k = false →
      prize m1 out ≠ place k := by
    intro form is_given k root known kept
    obtain ⟨jr, rootr, known_r, alive_r, own, _, is_prize, _⟩ := won form.1 form.2 is_given
    rw [is_prize]
    have top_tag := back.exit.roots jr rootr known_r alive_r
    cases role : passed roots params k with
    | none =>
      intro same
      exact exit_out top_tag (same ▸ root_framed known role)
    | some param =>
      obtain ⟨other, root1, known1, same, _, lent1, _⟩ :=
        back.link fits passing role (kept_role role kept)
      intro equal
      have one := back.exit.one jr other rootr root1 known_r known1 (equal.trans same.symm)
      rw [one, known1] at known_r
      cases known_r
      rw [own] at lent1
      cases lent1
  have moved_one : ∀ k k' ra rb,
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2))).root k = some ra →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots form.2))).root k' = some rb →
      (if k = c.next then prize m1 out else place k) =
        (if k' = c.next then prize m1 out else place k') → k = k' := by
    intro k k' ra rb known_a known_b same
    rcases after_root known_a with ⟨new_a, sa, na, given_a, _⟩ | ⟨old_a, found_a⟩
    · rcases after_root known_b with ⟨new_b, _⟩ | ⟨old_b, found_b⟩
      · rw [new_a, new_b]
      · obtain ⟨kept, root, was, _⟩ := called_root found_b
        rw [if_yes new_a, if_no old_b] at same
        exact absurd same (prize_new given_a was kept)
    · obtain ⟨kept_a, root_a, was_a, _⟩ := called_root found_a
      rcases after_root known_b with ⟨new_b, sb, nb, given_b, _⟩ | ⟨old_b, found_b⟩
      · rw [if_no old_a, if_yes new_b] at same
        exact absurd same.symm (prize_new given_b was_a kept_a)
      · obtain ⟨_, root_b, was_b, _⟩ := called_root found_b
        rw [if_no old_a, if_no old_b] at same
        exact fits.one k k' root_a root_b was_a was_b same
  -- A block inside values the callee could not change is inside them after the call.
  have inside_kept : ∀ (tops : List Nat) (s : Shape) (x : Blk), (∀ t ∈ tops, t < c.next) →
      (∀ t ∈ tops, shaken roots params t = false) → Inside place tag c tops s x →
      Inside (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots form.2))) tops s x := by
    intro tops s x low calm inside living
    obtain ⟨tg, known, shape, t, among, top⟩ :=
      inside fun t among => (live_old (Nat.ne_of_lt (low t among)) (living t among)).1
    obtain ⟨⟨root_t, found_t, _⟩, _⟩ := live_old (Nat.ne_of_lt (low t among)) (living t among)
    obtain ⟨now, known_now, same_shape, same_top⟩ :=
      back.kept_tag fits passing known found_t top.symm (calm t among)
    refine ⟨now, known_now, same_shape.trans shape, t, among, ?_⟩
    try dsimp only
    rw [same_place (Nat.ne_of_lt (low t among)), same_top]
    exact top
  -- A root of the callee that is alive at the return is a root the caller holds after.
  have top_after : ∀ {j : Nat} {root1 : Root}, c1.root j = some root1 → root1.alive = true →
      ∃ k, ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots form.2))).Live k ∧
        (if k = c.next then prize m1 out else place k) = place1 j := by
    intro j root1 known1 alive1
    rcases others j root1 known1 alive1 with lent | ⟨form, is_given, is_prize⟩
    · obtain ⟨k, param, role, same, not_own⟩ := back.source known1 lent
      obtain ⟨root, known, alive0, _⟩ := passing k param role
      have kept : given roots params k = false := by
        cases value : given roots params k with
        | false => rfl
        | true =>
          obtain ⟨other, found, own⟩ := given_true.mp value
          rw [role] at found
          cases found
          exact absurd own not_own
      refine ⟨k, live_keep ⟨root, known, alive0⟩ kept, ?_⟩
      rw [same_place (old known)]
      exact same.symm
    · exact ⟨c.next, ⟨_, won_root (shape := form.1) (names := form.2) is_given, rfl⟩,
        by rw [if_yes rfl]; exact is_prize.symm⟩
  have calm_of : ∀ {tops : List Nat}, ¬tops.any (shaken roots params) = true →
      ∀ t ∈ tops, shaken roots params t = false := by
    intro tops still t among
    cases value : shaken roots params t with
    | false => rfl
    | true => exact absurd (List.any_eq_true.mpr ⟨t, among, value⟩) still
  have kept_of_lent : ∀ {k : Nat} {param : Param}, passed roots params k = some param →
      param.pass ≠ .own → given roots params k = false := by
    intro k param role not_own
    cases value : given roots params k with
    | false => rfl
    | true =>
      obtain ⟨other, found, own⟩ := given_true.mp value
      rw [role] at found
      cases found
      exact absurd own not_own
  have slot_of : ∀ {e n : Nat}, roots.getD e none = some n → roots[e]? = some (some n) := by
    intro e n slot
    rw [List.getD_eq_getElem?_getD] at slot
    cases value : roots[e]? with
    | none => simp [value] at slot
    | some inner =>
      rw [value] at slot
      simp only [Option.getD_some] at slot
      rw [slot]
  constructor
  case unseen =>
    intro k far
    have far_old : c.next + 1 ≤ k := far
    rw [answered_root, called_next, if_no (by omega)]
    dsimp only [Check.called]
    by_cases gone : given roots params k = true
    · rw [if_yes gone]
    · rw [if_no gone, fits.unseen k (by omega)]
      rfl
  case fresh => exact back.exit.fresh
  case far => exact back.exit.far
  case low =>
    intro k after known
    try dsimp only
    rcases after_root known with ⟨same, shape, names, is_given, _⟩ | ⟨other, found⟩
    · obtain ⟨jr, rootr, known_r, _, _, _, is_prize, _⟩ := won shape names is_given
      rw [if_yes same, is_prize]
      exact back.exit.low jr rootr known_r
    · obtain ⟨_, root, was, _⟩ := called_root found
      rw [if_no other]
      exact Nat.lt_of_lt_of_le (fits.low k root was) back.kept.next
  case one => exact moved_one
  case regs =>
    intro r
    by_cases here : r = into
    · rw [answered_seen, called_next, if_yes here]
      rcases Option.eq_none_or_eq_some gives with nothing | ⟨form, given_back⟩
      · rw [nothing]
        trivial
      · obtain ⟨jr, rootr, _, _, _, _, is_prize, value, _⟩ := won form.1 form.2 given_back
        rw [given_back]
        refine ⟨Nat.lt_succ_self _, ?_⟩
        try dsimp only
        rw [if_yes here, if_yes rfl, is_prize]
        exact value
    · have agree := fits.regs r
      have value : (if r = into then m1.reg out else m.reg r) = m.reg r := if_no here
      rw [answered_seen, if_no here]
      dsimp only [Check.called]
      rw [value]
      cases was : c.seen r with
      | null =>
        rw [was] at agree
        exact agree
      | plain =>
        rw [was] at agree
        exact agree
      | gone => trivial
      | root k =>
        rw [was] at agree
        try dsimp only
        by_cases gone : given roots params k = true
        · rw [if_yes gone]
          trivial
        · rw [if_no gone]
          refine ⟨Nat.lt_succ_of_lt agree.1, ?_⟩
          try dsimp only
          rw [same_place (Nat.ne_of_lt agree.1)]
          exact agree.2
      | item tops s =>
        rw [was] at agree
        try dsimp only
        by_cases moved : tops.any (shaken roots params) = true
        · rw [if_yes moved]
          trivial
        · rw [if_no moved]
          obtain ⟨low, x, held, inside⟩ := agree
          exact ⟨fun t among => Nat.lt_succ_of_lt (low t among), x, held,
            inside_kept tops s x low (calm_of moved) inside⟩
      | loose tops s =>
        rw [was] at agree
        try dsimp only
        by_cases moved : tops.any (shaken roots params) = true
        · rw [if_yes moved]
          trivial
        · rw [if_no moved]
          obtain ⟨low, either⟩ := agree
          refine ⟨fun t among => Nat.lt_succ_of_lt (low t among), ?_⟩
          rcases either with nothing | ⟨x, held, inside⟩
          · exact Or.inl nothing
          · exact Or.inr ⟨x, held, inside_kept tops s x low (calm_of moved) inside⟩
  case alive =>
    intro k after known
    try dsimp only
    rcases after_root known with ⟨same, shape, names, is_given, is⟩ | ⟨other, found⟩
    · obtain ⟨jr, rootr, known_r, alive_r, _, _, is_prize, _⟩ := won shape names is_given
      rw [if_yes same, is_prize, back.exit.alive jr rootr known_r, alive_r, is]
    · obtain ⟨kept, root, was, same_alive, _⟩ := called_root found
      rw [if_no other, same_alive, ← fits.alive k root was]
      cases role : passed roots params k with
      | none => exact back.kept.alive _ (Or.inl (root_framed was role))
      | some param =>
        exact back.kept.alive _ (Or.inr ⟨_, lentAs_of role (kept_role role kept)
          fun n other role_n same => passing.single fits n other role_n role same⟩)
  case roots =>
    intro k after known alive
    try dsimp only
    rcases after_root known with ⟨same, shape, names, is_given, is⟩ | ⟨other, found⟩
    · obtain ⟨jr, rootr, known_r, alive_r, _, shape_r, is_prize, _⟩ := won shape names is_given
      have top_tag := back.exit.roots jr rootr known_r alive_r
      rw [if_yes same, is_prize, backTag_out (exit_out top_tag), is, top_tag, shape_r]
    · obtain ⟨kept, root, was, same_alive, same_shape, _⟩ := called_root found
      have live : root.alive = true := same_alive ▸ alive
      have top_tag := fits.roots k root was live
      rw [if_no other, same_shape]
      cases role : passed roots params k with
      | none =>
        rw [backTag_in (root_framed was role)]
        exact top_tag
      | some param =>
        obtain ⟨j, root1, known1, same, alive1, _, shape1, _⟩ :=
          back.link fits passing role (kept_role role kept)
        obtain ⟨root0, found0, _, shape0, _⟩ := passing k param role
        rw [was] at found0
        cases found0
        have exit_tag := back.exit.roots j root1 known1 alive1
        rw [same] at exit_tag
        rw [backTag_out (part_out top_tag rfl role), exit_tag, shape1, shape0]
  case tops =>
    intro x t known
    by_cases framed : calleeFrame place tag m roots params x
    · rw [backTag_in framed] at known
      obtain ⟨alive, unframed, at_top, k, live, here⟩ := fits.tops x t known
      obtain ⟨root, found, _⟩ := id live
      have kept : given roots params k = false := by
        cases value : given roots params k with
        | false => rfl
        | true =>
          obtain ⟨param, role, _⟩ := given_true.mp value
          exact absurd here.symm (framed.2 t known k param role)
      refine ⟨(back.kept.alive x (Or.inl framed)).trans alive, unframed, at_top, k,
        live_keep live kept, ?_⟩
      try dsimp only
      rw [same_place (old found)]
      exact here
    · rw [backTag_out framed] at known
      obtain ⟨alive, _, at_top, j, ⟨root1, known1, alive1⟩, here⟩ := back.exit.tops x t known
      obtain ⟨k, live, same⟩ := top_after known1 alive1
      exact ⟨alive, fun inner => framed (frame_in fits inner), at_top, k, live,
        same.trans here⟩
  case down =>
    intro x t i s known own
    by_cases framed : calleeFrame place tag m roots params x
    · rw [backTag_in framed] at known
      obtain ⟨nodup, kids⟩ := fits.down x t i s known own
      have cells : m1.cells x = m.cells x := back.kept.cells x framed
      try dsimp only
      rw [cells]
      refine ⟨nodup, fun y inside => ?_⟩
      have kid := kids y inside
      have inner : calleeFrame place tag m roots params y := by
        refine ⟨fits.far x i y inside, ?_⟩
        intro t' known' k param role
        rw [kid] at known'
        cases known'
        exact framed.2 t known k param role
      rw [backTag_in inner]
      exact kid
    · rw [backTag_out framed] at known
      obtain ⟨nodup, kids⟩ := back.exit.down x t i s known own
      refine ⟨nodup, fun y inside => ?_⟩
      rw [backTag_out (exit_out (kids y inside))]
      exact kids y inside
  case sole =>
    intro x x' t t' i i' s s' y known known' own own' inside inside'
    have inside1 : y ∈ m1.cells x i := inside
    have inside1' : y ∈ m1.cells x' i' := inside'
    by_cases framed : calleeFrame place tag m roots params x
    · rw [backTag_in framed] at known
      have cells : m1.cells x = m.cells x := back.kept.cells x framed
      rw [cells] at inside1
      have kid := (fits.down x t i s known own).2 y inside1
      have inner : calleeFrame place tag m roots params y := by
        refine ⟨fits.far x i y inside1, ?_⟩
        intro t0 known0 k param role
        rw [kid] at known0
        cases known0
        exact framed.2 t known k param role
      by_cases framed' : calleeFrame place tag m roots params x'
      · rw [backTag_in framed'] at known'
        have cells' : m1.cells x' = m.cells x' := back.kept.cells x' framed'
        rw [cells'] at inside1'
        exact fits.sole x x' t t' i i' s s' y known known' own own' inside1 inside1'
      · rw [backTag_out framed'] at known'
        exact absurd inner (exit_out ((back.exit.down x' t' i' s' known' own').2 y inside1'))
    · rw [backTag_out framed] at known
      have kid := (back.exit.down x t i s known own).2 y inside1
      by_cases framed' : calleeFrame place tag m roots params x'
      · rw [backTag_in framed'] at known'
        have cells' : m1.cells x' = m.cells x' := back.kept.cells x' framed'
        rw [cells'] at inside1'
        have kid' := (fits.down x' t' i' s' known' own').2 y inside1'
        have inner : calleeFrame place tag m roots params y := by
          refine ⟨fits.far x' i' y inside1', ?_⟩
          intro t0 known0 k param role
          rw [kid'] at known0
          cases known0
          exact framed'.2 t' known' k param role
        exact absurd inner (exit_out kid)
      · rw [backTag_out framed'] at known'
        exact back.exit.sole x x' t t' i i' s s' y known known' own own' inside1 inside1'
  case up =>
    intro y t known deep
    by_cases framed : calleeFrame place tag m roots params y
    · rw [backTag_in framed] at known
      obtain ⟨x, tx, i, known_x, top, level, own, inside⟩ := fits.up y t known deep
      have inner : calleeFrame place tag m roots params x := by
        refine ⟨fits.tag_low known_x, ?_⟩
        intro t0 known0 k param role
        rw [known_x] at known0
        cases known0
        rw [top]
        exact framed.2 t known k param role
      refine ⟨x, tx, i, by rw [backTag_in inner]; exact known_x, top, level, own, ?_⟩
      have cells : m1.cells x = m.cells x := back.kept.cells x inner
      try dsimp only
      rw [cells]
      exact inside
    · rw [backTag_out framed] at known
      obtain ⟨x, tx, i, known_x, top, level, own, inside⟩ := back.exit.up y t known deep
      exact ⟨x, tx, i, by rw [backTag_out (exit_out known_x)]; exact known_x, top, level, own,
        inside⟩
  case owned =>
    intro x alive unframed
    have alive1 : m1.alive x = true := alive
    by_cases framed : calleeFrame place tag m roots params x
    · have was : m.alive x = true := (back.kept.alive x (Or.inl framed)).symm.trans alive1
      obtain ⟨t, known⟩ := fits.owned x was unframed
      exact ⟨t, by rw [backTag_in framed]; exact known⟩
    · obtain ⟨t, known⟩ := back.exit.owned x alive1 framed
      exact ⟨t, by rw [backTag_out framed]; exact known⟩
  case srcs =>
    intro k after known s among
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨_, found⟩
    · rw [is] at among
      obtain ⟨i, _, picked⟩ := List.mem_filterMap.mp among
      exact Nat.lt_succ_of_lt (listed i s (slot_of picked))
    · obtain ⟨_, root, was, _, _, _, _, _, same_srcs, _⟩ := called_root found
      rw [same_srcs] at among
      exact Nat.lt_succ_of_lt (fits.srcs k root was s among)
  case looks =>
    intro x t i s k after known look found here sound y inside
    have inside1 : y ∈ m1.cells x i := inside
    have here1 : (if k = c.next then prize m1 out else place k) = t.top := here
    by_cases framed : calleeFrame place tag m roots params x
    · rw [backTag_in framed] at known
      obtain ⟨n, root_n, found_n, _, there⟩ := fits.top known
      have kept_n : given roots params n = false := by
        cases value : given roots params n with
        | false => rfl
        | true =>
          obtain ⟨param, role, _⟩ := given_true.mp value
          exact absurd there.symm (framed.2 t known n param role)
      obtain ⟨after_n, found_after, _⟩ := keep_root found_n kept_n
      have is_n : k = n := moved_one k n after after_n found found_after
        (by rw [same_place (old found_n)]; exact here1.trans there.symm)
      subst is_n
      rw [found_after] at found
      cases found
      rcases after_root found_after with ⟨new, _⟩ | ⟨_, called⟩
      · exact absurd new (old found_n)
      · obtain ⟨_, root, was, _, _, _, _, _, same_srcs, calm, _⟩ := called_root called
        rw [found_n] at was
        cases was
        obtain ⟨sound_root, quiet⟩ := calm sound
        have cells : m1.cells x = m.cells x := back.kept.cells x framed
        rw [cells] at inside1
        rw [same_srcs]
        exact inside_kept root_n.srcs s y (fits.srcs k root_n found_n) quiet
          (fits.looks x t i s k root_n known look found_n there sound_root y inside1)
    · rw [backTag_out framed] at known
      obtain ⟨j, root1, found1, alive1, there, under⟩ := back.exit.tag_under t.level known rfl
      have has : root1.shape.hasLooks = true := under.has_looks (Shape.part_look_has look)
      rcases others j root1 found1 alive1 with lent | ⟨form, is_given, is_prize⟩
      · -- A value that was passed to be read: it is as it was.
        obtain ⟨n, param, role, same, not_own⟩ := back.source found1 lent
        obtain ⟨root_n, found_n, alive_n, shape_n, _, _, looks_n⟩ := passing n param role
        obtain ⟨j2, root2, found2, same2, _, _, shape2, _⟩ :=
          back.link fits passing role not_own
        have one := back.exit.one j j2 root1 root2 found1 found2 (same.trans same2.symm)
        subst one
        rw [found1] at found2
        cases found2
        obtain ⟨not_lent, _, _⟩ := looks_n (shape2 ▸ has)
        have read : param.pass = .read := by
          cases pass : param.pass with
          | own => exact absurd pass not_own
          | lent => exact absurd pass not_lent
          | read => rfl
        obtain ⟨cells, t0, known0, shape0, top0⟩ :=
          back.read_back fits passing role read known (there.symm.trans same)
        obtain ⟨after_n, found_after, _⟩ := keep_root found_n (kept_of_lent role not_own)
        have is_n : k = n := moved_one k n after after_n found found_after
          (by rw [same_place (old found_n)]; exact here1.trans (there.symm.trans same))
        subst is_n
        rw [found_after] at found
        cases found
        rcases after_root found_after with ⟨new, _⟩ | ⟨_, called⟩
        · exact absurd new (old found_n)
        · obtain ⟨_, root, was, _, _, _, _, _, same_srcs, calm, _⟩ := called_root called
          rw [found_n] at was
          cases was
          obtain ⟨sound_root, quiet⟩ := calm sound
          rw [cells] at inside1
          rw [same_srcs]
          exact inside_kept root_n.srcs s y (fits.srcs k root_n found_n) quiet
            (fits.looks x t0 i s k root_n known0 (shape0 ▸ look) found_n top0.symm sound_root y
              inside1)
      · -- The value that is given back: its looks look into what was passed.
        obtain ⟨shape, names⟩ := form
        obtain ⟨jr, rootr, known_r, _, _, shape_r, prize_r, _, looks_r⟩ :=
          won shape names is_given
        have one := back.exit.one j jr root1 rootr found1 known_r (is_prize.trans prize_r)
        subst one
        rw [found1] at known_r
        cases known_r
        obtain ⟨sound_r, sources_r⟩ := looks_r (shape_r ▸ has)
        have is_new : k = c.next := by
          apply Classical.byContradiction
          intro other
          rcases after_root found with ⟨new, _⟩ | ⟨_, called⟩
          · exact other new
          · obtain ⟨kept, root, was, _⟩ := called_root called
            rw [same_place other] at here1
            exact prize_new is_given was kept (is_prize.symm.trans (there.trans here1.symm))
        subst is_new
        rw [won_root is_given] at found
        cases found
        intro living
        obtain ⟨ty, known_y, shape_y, s1, among1, top1⟩ :=
          back.exit.looks x t i s j root1 known look found1 there sound_r y inside1
            fun s1 among1 => (sources_r s1 among1).1
        obtain ⟨_, e, at_e, is_param⟩ := sources_r s1 among1
        have role1 : ∃ root_s, c1.root s1 = some root_s ∧ root_s.param = some e := by
          unfold Check.isParam at is_param
          cases value : c1.root s1 with
          | none => simp [value] at is_param
          | some root_s => exact ⟨root_s, rfl, by simpa [value] using is_param⟩
        obtain ⟨root_s, found_s, param_s⟩ := role1
        have named := back.exit.named s1 root_s e found_s param_s
        cases slot : roots.getD e none with
        | none =>
          rw [slot] at named
          cases named
        | some n =>
          rw [slot] at named
          have same : place n = place1 s1 := Option.some.inj named
          have low := listed e n (slot_of slot)
          refine ⟨ty, by rw [backTag_out (exit_out known_y)]; exact known_y, shape_y, n,
            List.mem_filterMap.mpr ⟨e, at_e, slot⟩, ?_⟩
          try dsimp only
          rw [same_place (Nat.ne_of_lt low), top1]
          exact same.symm
  case sized =>
    intro x t known
    by_cases framed : calleeFrame place tag m roots params x
    · rw [backTag_in framed] at known
      have same : m1.size x = m.size x := back.kept.sizes x framed.1
      try dsimp only
      rw [same]
      exact fits.sized x t known
    · rw [backTag_out framed] at known
      exact back.exit.sized x t known
  case empties =>
    intro k after known alive e among
    try dsimp only
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at among
      cases among
    · obtain ⟨kept, root, was, same_alive, _, _, _, _, _, _, empty⟩ := called_root found
      obtain ⟨was_empty, calm⟩ := empty e among
      have live : root.alive = true := same_alive ▸ alive
      have hollow := fits.empties k root was live e was_empty
      have top_tag := fits.roots k root was live
      rw [if_no other]
      cases role : passed roots params k with
      | none =>
        have cells : m1.cells (place k) = m.cells (place k) :=
          back.kept.cells _ (root_framed was role)
        rw [cells]
        exact hollow
      | some param =>
        have read : param.pass = .read := by
          apply Classical.byContradiction
          intro not_read
          have moved : handed roots params k = true := handed_true.mpr ⟨param, role, not_read⟩
          rw [calm] at moved
          cases moved
        obtain ⟨cells, _⟩ := back.read_tree fits passing role read top_tag rfl
        rw [cells]
        exact hollow
  case outside =>
    intro x framed
    exact Nat.lt_of_lt_of_le (fits.outside x framed) back.kept.next
  case lents =>
    intro k after known lent
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at lent
      cases lent
    · obtain ⟨_, root, was, _, _, same_lent, _⟩ := called_root found
      try dsimp only
      rw [if_no other]
      exact fits.lents k root was (same_lent ▸ lent)
  case guests =>
    intro x form frozen lent
    obtain ⟨k, root, known, here, alive, is_lent, same_shape, same_frozen⟩ :=
      fits.guests x form frozen lent
    have kept : given roots params k = false := by
      cases value : given roots params k with
      | false => rfl
      | true =>
        obtain ⟨param, role, own⟩ := given_true.mp value
        obtain ⟨root0, known0, _, _, mine, _⟩ := passing k param role
        rw [known] at known0
        cases known0
        rw [mine own] at is_lent
        cases is_lent
    obtain ⟨after, found, same_alive, shape', lent', frozen'⟩ := keep_root known kept
    refine ⟨k, after, found, ?_, same_alive.trans alive, lent'.trans is_lent,
      shape'.trans same_shape, frozen'.trans same_frozen⟩
    try dsimp only
    rw [same_place (old known)]
    exact here
  case named =>
    intro k after i known role
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at role
      cases role
    · obtain ⟨_, root, was, _, _, _, _, same_param, _⟩ := called_root found
      try dsimp only
      rw [if_no other]
      exact fits.named k root i was (same_param ▸ role)

end Tz.Ledger
