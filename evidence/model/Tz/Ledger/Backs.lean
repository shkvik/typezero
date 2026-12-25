import Tz.Ledger.Calls

/-!
The caller after a call: the state the check holds by the signature describes the machine
the callee came back with.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

open Check

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {whole roots : List (Option Nat)} {params : List Param} {args : List Nat}
  {place1 : Nat → Blk}
  {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

/-- A part of a value the callee could not change is a part of the same value, of the same
shape, after the call. -/
theorem Back.kept_tag (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1) {x : Blk} {tg : Tag} {k : Nat}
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
    obtain ⟨root0, found0, alive0, shape0, _, soft0, not_read, _⟩ := passing k param role
    rw [found] at found0
    cases found0
    cases pass : param.pass with
    | own =>
      have moved : shaken roots params k = true := shaken_true.mpr ⟨param, role, Or.inl pass⟩
      rw [calm] at moved
      cases moved
    | read => exact absurd pass not_read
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
      obtain ⟨n, root_n, found_n, _, there, under⟩ := fits.tag_under tg.level known rfl
      have same := fits.one k n root root_n found found_n (here.trans there.symm) soft0
      subst same
      rw [found] at found_n
      cases found_n
      have at_top : tg.shape = root.shape ∧ x = place k := by
        rcases under_iff.mp under with both | ⟨i, u, kid, part, _⟩
        · exact both
        · have owns := Shape.part_own_owns part
          rw [shape0, leaf] at owns
          cases owns
      obtain ⟨j, root1, found1, same_place, alive1, _, shape1, soft1⟩ :=
        back.link fits passing role not_own
      have top_tag := back.exit.roots j root1 found1 alive1 soft1
      rw [same_place] at top_tag
      refine ⟨⟨place k, root1.shape, 0⟩, by rw [at_top.2]; exact top_tag, ?_, here⟩
      show root1.shape = tg.shape
      rw [at_top.1, shape0]
      exact shape1

theorem getD_slot {α : Type} {list : List (Option α)} {e : Nat} {value : α}
    (slot : list.getD e none = some value) : list[e]? = some (some value) := by
  rw [List.getD_eq_getElem?_getD] at slot
  cases found : list[e]? with
  | none => simp [found] at slot
  | some inner =>
    rw [found] at slot
    simp only [Option.getD_some] at slot
    rw [slot]

section Parts

variable {sights : List (Option (List Nat))}

/-- A part of the value of a root of the callee that is a parameter passed to be changed or
taken is a part the callee holds a tag for, and the block that was passed is the top. -/
theorem Back.given_part (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1)
    {s1 e n : Nat} {root_s : Root} {param : Param} {u : Shape} {y : Blk}
    (found_s : c1.root s1 = some root_s) (param_s : root_s.param = some e)
    (role : passed roots params n = some param) (lent : param.pass ≠ .own)
    (at_place : ∀ g s, argOrigin m args params e = some (g, s) → g = place n)
    (within1 : Within place1 tag1 c1 m1.cells s1 u y) :
    ∃ ty, tag1 y = some ty ∧ ty.shape = u ∧ ty.top = place n := by
  have named := back.exit.named s1 root_s e found_s param_s
  have same : place1 s1 = place n := at_place _ _ named
  have soft_s : root_s.frozen = false := by
    cases frozen : root_s.frozen with
    | false => rfl
    | true =>
      obtain ⟨root_n, found_n, alive_n, _, _, soft_n, _⟩ := passing n param role
      rcases back.exit.view_kind found_s frozen with framed_s | ⟨_, ty, known_y, _, deep⟩
      · rw [same] at framed_s
        exact absurd framed_s (part_out (fits.roots n root_n found_n alive_n soft_n) rfl role)
      · obtain ⟨j, root1, known1, here1, alive1, _, _, soft1⟩ :=
          back.link fits passing role lent
        have top_tag := back.exit.roots j root1 known1 alive1 soft1
        rw [here1, ← same, known_y] at top_tag
        cases top_tag
        exact absurd rfl deep
  obtain ⟨ty, known_y, shape_y, top1⟩ := within1.soft found_s soft_s
  exact ⟨ty, known_y, shape_y, top1.trans same⟩

/-- A part of the value of a root of the callee that is a parameter passed only to be read
was under the block that was passed. -/
theorem Back.seen_under (back : Back place tag m args roots params place1 tag1 c1 m1)
    {s1 : Nat} {root_s : Root} {u : Shape} {y : Blk} (found_s : c1.root s1 = some root_s)
    (quiet : Quiet place tag m roots params root_s.shape (place1 s1))
    (within1 : Within place1 tag1 c1 m1.cells s1 u y) :
    Under m.cells root_s.shape (place1 s1) u y := by
  rcases within1 with ⟨ty, known_y, _, top1⟩ | ⟨view, found_v, frozen_v, under_y⟩
  · exfalso
    obtain ⟨tt, tagged, flat⟩ := back.exit.top_tagged ty.level known_y rfl
    rw [top1] at tagged
    rcases quiet with framed | pinned
    · exact (back.exit.tops _ _ tagged).2.1 (framed _ _ .self)
    · obtain ⟨ty', _, _, known', _, deep, _⟩ := back.exit.pin_tag (pinned.kept back.kept)
      rw [tagged] at known'
      cases known'
      exact deep flat
  · rw [found_s] at found_v
    cases found_v
    exact (quiet.same back).mp under_y

/-- A part of the value of a root of the callee that is a parameter passed only to be read
was a part of the value of the root the argument was inside. -/
theorem Back.seen_part (fits : Fits frame guest origin place tag c m)
    (back : Back place tag m args roots params place1 tag1 c1 m1)
    {s1 t0 : Nat} {root_s : Root} {u : Shape} {y : Blk}
    (found_s : c1.root s1 = some root_s)
    (quiet : Quiet place tag m roots params root_s.shape (place1 s1))
    (within0 : Within place tag c m.cells t0 root_s.shape (place1 s1))
    (within1 : Within place1 tag1 c1 m1.cells s1 u y) :
    Within place tag c m.cells t0 u y :=
  fits.within_under within0 (back.seen_under found_s quiet within1)

end Parts

/-- The value of a root that is not passed to be changed or taken is what it was. -/
theorem Back.cells_kept (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1) {k : Nat} {root : Root}
    (known : c.root k = some root) (alive : root.alive = true)
    (role : passed roots params k = none) {s : Shape} {z : Blk}
    (under : Under m.cells root.shape (place k) s z) : m1.cells z = m.cells z := by
  have outer : Kept frame guest m m1 := back.outer fits passing
  cases frozen : root.frozen with
  | false =>
    obtain ⟨tz, known_z, _, top_z, _⟩ :=
      fits.forest.under (fits.roots k root known alive frozen) under
    exact back.kept.cells z (part_in fits passing known_z known top_z.symm role)
  | true =>
    rcases (fits.views k root known frozen).2 with framed | pinned
    · exact back.kept.cells z (frame_in fits (framed _ _ under).1)
    · exact outer.still s z (pinned.under under)

/-- The caller after the call: the state the check holds describes the machine; what the
registers held before the call, they hold; and a part of a value the callee could not
change is a part of it. -/
theorem Back.fits (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1)
    (gives : Option (Shape × List Nat)) (out into : Nat)
    (finished : c1.finished gives out = true) {sights : List (Option (List Nat))}
    (listed : ∀ (i n : Nat), roots[i]? = some (some n) →
      n < c.next ∧ (∃ param, passed roots params n = some param) ∧
        ∀ g s, argOrigin m args params i = some (g, s) → g = place n)
    (seeing : ∀ (e : Nat) (tops : List Nat), sights[e]? = some (some tops) →
      ∀ t ∈ tops, c.Live t)
    (clear : ∀ shape names, gives = some (shape, names) → ∀ e ∈ names, ∀ tops,
      sights[e]? = some (some tops) → ∀ t ∈ tops, passed roots params t = none)
    (viewed : ∀ (e : Nat) (g : Blk) (s : Shape), argOrigin m args params e = some (g, s) →
      roots.getD e none = none → (∀ shape names, gives = some (shape, names) → e ∈ names) →
      ∃ tops, sights[e]? = some (some tops) ∧ ∃ t ∈ tops, Within place tag c m.cells t s g) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2)))
        { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } ∧
      (∀ r, Agrees (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells
        ((c.called roots params).seen r) (m.reg r)) ∧
      ∀ {t : Nat} {s : Shape} {x : Blk} {root_t : Root}, c.root t = some root_t →
        shaken roots params t = false → Within place tag c m.cells t s x →
        Within (fun k => if k = c.next then prize m1 out else place k)
          (backTag (calleeFrame place tag m roots params) tag tag1)
          ((c.called roots params).answered into
            (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells t s x := by
  obtain ⟨won, others⟩ := finished_parts back.exit finished
  have old : ∀ {k : Nat} {root : Root}, c.root k = some root → k ≠ c.next := by
    intro k root known same
    have low := fits.known_lt known
    omega
  have same_place : ∀ {k : Nat}, k ≠ c.next →
      (if k = c.next then prize m1 out else place k) = place k := fun other => if_no other
  have after_root : ∀ {k : Nat} {after : Root},
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).root k = some after →
      (k = c.next ∧ ∃ shape names, gives = some (shape, names) ∧
          after = { alive := true, shape := shape, srcs := sources roots sights names }) ∨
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
          (gives.map fun form => (form.1, sources roots sights form.2))).root k = some after ∧
        after.alive = root.alive ∧ after.shape = root.shape ∧ after.lent = root.lent ∧
        after.frozen = root.frozen := by
    intro k root known kept
    obtain ⟨after, found, facts⟩ := called_known known kept
    refine ⟨after, ?_, facts⟩
    rw [answered_root, called_next, if_no (old known)]
    exact found
  have live_old : ∀ {k : Nat}, k ≠ c.next →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).Live k →
      c.Live k ∧ given roots params k = false := by
    intro k other ⟨after, known, alive⟩
    rcases after_root known with ⟨same, _⟩ | ⟨_, found⟩
    · exact absurd same other
    · obtain ⟨kept, root, was, same_alive, _⟩ := called_root found
      exact ⟨⟨root, was, same_alive ▸ alive⟩, kept⟩
  have live_keep : ∀ {k : Nat}, c.Live k → given roots params k = false →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).Live k := by
    intro k ⟨root, known, alive⟩ kept
    obtain ⟨after, found, same_alive, _⟩ := keep_root known kept
    exact ⟨after, found, same_alive.trans alive⟩
  have won_root : ∀ {shape : Shape} {names : List Nat}, gives = some (shape, names) →
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).root c.next =
        some { alive := true, shape := shape, srcs := sources roots sights names } := by
    intro shape names is_given
    rw [answered_root, called_next, if_yes rfl, is_given]
    rfl
  have outer : Kept frame guest m m1 := back.outer fits passing
  have exit_out : ∀ {x : Blk} {t1 : Tag}, tag1 x = some t1 →
      ¬calleeFrame place tag m roots params x :=
    fun known1 => (back.exit.tops _ _ known1).2.1
  have frame_cells : ∀ x, frame x → m1.cells x = m.cells x :=
    fun x framed => back.kept.cells x (frame_in fits framed)
  have frame_alive : ∀ x, frame x → m1.alive x = m.alive x :=
    fun x framed => back.kept.alive x (Or.inl (frame_in fits framed))
  have frame_sizes : ∀ x, frame x → m1.size x = m.size x :=
    fun x framed => back.kept.sizes x (fits.outside x framed)
  -- The block of a root the caller still holds, when the root was not passed, is in the
  -- frame of the callee.
  have root_framed : ∀ {k : Nat} {root : Root}, c.root k = some root → root.frozen = false →
      passed roots params k = none → calleeFrame place tag m roots params (place k) := by
    intro k root known soft_k role
    refine ⟨fits.low k root known, ?_⟩
    intro t known_t n param role_n
    have live : root.alive = true := by
      rw [← fits.alive k root known]
      exact (fits.tops _ t known_t).1
    have first := fits.roots k root known live soft_k
    rw [known_t] at first
    cases first
    obtain ⟨other_root, found_n, _, _, _, soft_n, _⟩ := passing n param role_n
    refine fits.apart known found_n ?_ soft_n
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
    have soft_r := back.exit.soft_of_own known_r own
    have top_tag := back.exit.roots jr rootr known_r alive_r soft_r
    cases role : passed roots params k with
    | none =>
      intro same
      cases frozen : root.frozen with
      | false => exact exit_out top_tag (same ▸ root_framed known frozen role)
      | true =>
        rcases sight_quiet fits passing (Or.inr ⟨root, known, frozen, .self⟩) known role with
          framed | pinned
        · exact exit_out top_tag (same ▸ framed _ _ .self)
        · obtain ⟨ty, _, _, known_y, _, deep, _⟩ :=
            back.exit.pin_tag (pinned.kept back.kept)
          rw [← same, top_tag] at known_y
          cases known_y
          exact deep rfl
    | some param =>
      obtain ⟨other, root1, known1, same, _, lent1, _⟩ :=
        back.link fits passing role (kept_role role kept)
      intro equal
      have one := back.exit.one jr other rootr root1 known_r known1 (equal.trans same.symm)
        soft_r
      rw [one, known1] at known_r
      cases known_r
      rw [own] at lent1
      cases lent1
  -- A root the caller holds after the call at the block of a root it held before, which it
  -- did not give away and may change, is that root.
  have same_root : ∀ {k n : Nat} {after root_n : Root},
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).root k = some after →
      c.root n = some root_n → given roots params n = false → root_n.frozen = false →
      (if k = c.next then prize m1 out else place k) = place n → k = n := by
    intro k n after root_n known found_n kept_n soft_n same
    rcases after_root known with ⟨new, shape, names, is_given, _⟩ | ⟨other, found⟩
    · rw [if_yes new] at same
      exact absurd same (prize_new is_given found_n kept_n)
    · obtain ⟨_, root, was, _⟩ := called_root found
      rw [if_no other] at same
      exact (fits.one n k root_n root found_n was same.symm soft_n).symm
  -- A part of a value the callee could not change is a part of it after the call.
  have within_kept : ∀ {t : Nat} {s : Shape} {x : Blk} {root_t : Root}, c.root t = some root_t →
      shaken roots params t = false → Within place tag c m.cells t s x →
      Within (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells t s x := by
    intro t s x root_t found_t calm within
    rcases within with ⟨tg, known, shape, top⟩ | ⟨root, found, frozen, under⟩
    · obtain ⟨now, known_now, same_shape, same_top⟩ :=
        back.kept_tag fits passing known found_t top.symm calm
      refine Or.inl ⟨now, known_now, same_shape.trans shape, ?_⟩
      try dsimp only
      rw [same_place (old found_t), same_top]
      exact top
    · obtain ⟨after, found_after, _, same_shape, _, same_frozen⟩ :=
        keep_root found (kept_of_calm calm)
      refine Or.inr ⟨after, found_after, same_frozen.trans frozen, ?_⟩
      try dsimp only
      rw [same_shape, same_place (old found)]
      exact fits.under_kept outer found frozen under
  -- A block inside values the callee could not change is inside them after the call.
  have inside_kept : ∀ (tops : List Nat) (s : Shape) (x : Blk), (∀ t ∈ tops, t < c.next) →
      (∀ t ∈ tops, shaken roots params t = false) → Inside place tag c m.cells tops s x →
      Inside (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells tops s x := by
    intro tops s x low calm inside living
    obtain ⟨t, among, within⟩ :=
      inside fun t among => (live_old (Nat.ne_of_lt (low t among)) (living t among)).1
    obtain ⟨⟨root_t, found_t, _⟩, _⟩ := live_old (Nat.ne_of_lt (low t among)) (living t among)
    exact ⟨t, among, within_kept found_t (calm t among) within⟩
  -- A root of the callee that is alive at the return is a root the caller holds after.
  have top_after : ∀ {j : Nat} {root1 : Root}, c1.root j = some root1 → root1.alive = true →
      root1.frozen = false → ∃ k, ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2))).Live k ∧
        (if k = c.next then prize m1 out else place k) = place1 j := by
    intro j root1 known1 alive1 soft1
    rcases others j root1 known1 alive1 with lent | ⟨form, is_given, is_prize⟩
    · obtain ⟨k, param, role, same, not_own⟩ := back.source known1 lent soft1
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
  -- A way through fixed parts from a root the caller still holds is there after the call.
  have firm_way : ∀ {t : Nat} {root_t : Root} {s : Shape} {x : Blk}, c.root t = some root_t →
      root_t.alive = true → given roots params t = false →
      Firm m.cells root_t.shape (place t) s x → Firm m1.cells root_t.shape (place t) s x := by
    intro t root_t s x found_t alive_t kept way
    cases role : passed roots params t with
    | none =>
      refine way.keep ?_
      intro u z i above _ w inside
      by_cases soft_t : root_t.frozen = false
      · obtain ⟨tz, known_z, _, top_z⟩ := fits.firm_tag found_t alive_t soft_t above
        rw [back.kept.cells z (part_in fits passing known_z found_t top_z.symm role)]
        exact inside
      · have frozen : root_t.frozen = true := by simpa using soft_t
        rcases (fits.views t root_t found_t frozen).2 with framed | pinned
        · rw [frame_cells z (framed _ _ above.under).1]
          exact inside
        · rw [outer.still u z (pinned.under above.under)]
          exact inside
    | some param =>
      obtain ⟨root0, found0, _, same_shape, _⟩ := passing t param role
      rw [found_t] at found0
      cases found0
      rw [same_shape] at way ⊢
      exact back.kept.firm _ _ (lentAs_of role (kept_role role kept)
        fun n other role_n same => passing.single fits n other role_n role same) s x way
  -- What is reached through fixed parts from such a root is a part of its value after.
  have firm_within : ∀ {t : Nat} {root_t : Root} {s : Shape} {x : Blk},
      c.root t = some root_t → root_t.alive = true → given roots params t = false →
      Firm m.cells root_t.shape (place t) s x →
      Within (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells t s x := by
    intro t root_t s x found_t alive_t kept way
    cases role : passed roots params t with
    | none =>
      refine within_kept found_t (calm_of_none role).2 ?_
      by_cases soft_t : root_t.frozen = false
      · obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.firm_tag found_t alive_t soft_t way
        exact Or.inl ⟨tx, known_x, shape_x, top_x⟩
      · have frozen : root_t.frozen = true := by simpa using soft_t
        exact Or.inr ⟨root_t, found_t, frozen, way.under⟩
    | some param =>
      obtain ⟨root0, found0, _, same_shape, _⟩ := passing t param role
      rw [found_t] at found0
      cases found0
      obtain ⟨j, root1, known1, same, alive1, _, shape1, soft1⟩ :=
        back.link fits passing role (kept_role role kept)
      have way1 : Firm m1.cells root1.shape (place1 j) s x := by
        rw [shape1, same, ← same_shape]
        exact firm_way found_t alive_t kept way
      obtain ⟨tx, known_x, shape_x, top_x⟩ := back.exit.firm_tag known1 alive1 soft1 way1
      refine Or.inl ⟨tx, ?_, shape_x, ?_⟩
      · rw [backTag_out (exit_out known_x)]
        exact known_x
      · try dsimp only
        rw [same_place (old found_t), top_x, same]
  -- A register that holds a look through fixed parts into roots that are not given away
  -- still points into their values.
  have firm_inside : ∀ {r : Nat} {tops : List Nat} {s : Shape} {x : Blk}, c.firm r = true →
      (c.seen r = .item tops s ∨ c.seen r = .loose tops s) → m.reg r = .ptr x →
      (∀ t ∈ tops, t < c.next) → ¬tops.any (given roots params) = true →
      Inside (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots params) tag tag1)
        ((c.called roots params).answered into
          (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells tops s x := by
    intro r tops s x firm seen value low kept living
    have living_c : ∀ t ∈ tops, c.Live t := fun t among =>
      (live_old (Nat.ne_of_lt (low t among)) (living t among)).1
    obtain ⟨t, among, root_t, found_t, way⟩ := fits.firms r tops s x firm seen value living_c
    obtain ⟨root_t', found_t', alive_t⟩ := living_c t among
    rw [found_t] at found_t'
    cases found_t'
    have kept_t : given roots params t = false := by
      cases given_t : given roots params t with
      | false => rfl
      | true => exact absurd (List.any_eq_true.mpr ⟨t, among, given_t⟩) kept
    exact ⟨t, among, firm_within found_t alive_t kept_t way⟩
  -- What the registers held before the call, they hold after it.
  have old_regs : ∀ r, Agrees (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1)
      ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))) m1.cells
      ((c.called roots params).seen r) (m.reg r) := by
    intro r
    have agree := fits.regs r
    dsimp only [Check.called]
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
      by_cases lost : (tops.any (given roots params) ||
          (tops.any (shaken roots params) && !c.firm r)) = true
      · rw [if_yes lost]
        trivial
      · rw [if_no lost]
        obtain ⟨low, x, held, inside⟩ := agree
        refine ⟨fun t among => Nat.lt_succ_of_lt (low t among), x, held, ?_⟩
        simp only [Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true', not_or, not_and,
          Bool.not_eq_false] at lost
        by_cases moved : tops.any (shaken roots params) = true
        · exact firm_inside (lost.2 moved) (Or.inl was) held low lost.1
        · exact inside_kept tops s x low (calm_of moved) inside
    | loose tops s =>
      rw [was] at agree
      try dsimp only
      by_cases lost : (tops.any (given roots params) ||
          (tops.any (shaken roots params) && !c.firm r)) = true
      · rw [if_yes lost]
        trivial
      · rw [if_no lost]
        obtain ⟨low, either⟩ := agree
        refine ⟨fun t among => Nat.lt_succ_of_lt (low t among), ?_⟩
        simp only [Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true', not_or, not_and,
          Bool.not_eq_false] at lost
        rcases either with nothing | ⟨x, held, inside⟩
        · exact Or.inl nothing
        · refine Or.inr ⟨x, held, ?_⟩
          by_cases moved : tops.any (shaken roots params) = true
          · exact firm_inside (lost.2 moved) (Or.inr was) held low lost.1
          · exact inside_kept tops s x low (calm_of moved) inside
  refine ⟨?_, old_regs, fun found_t calm within => within_kept found_t calm within⟩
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
  case twin =>
    intro k k' ra rb known_a known_b soft_a soft_b same
    try dsimp only at same
    rcases after_root known_a with ⟨new_a, sa, na, given_a, _⟩ | ⟨old_a, found_a⟩
    · rcases after_root known_b with ⟨new_b, _⟩ | ⟨old_b, found_b⟩
      · rw [new_a, new_b]
      · obtain ⟨kept, root, was, _⟩ := called_root found_b
        rw [if_yes new_a, if_no old_b] at same
        exact absurd same (prize_new given_a was kept)
    · obtain ⟨kept_a, root_a, was_a, _, _, _, frozen_a, _⟩ := called_root found_a
      rcases after_root known_b with ⟨new_b, sb, nb, given_b, _⟩ | ⟨old_b, found_b⟩
      · rw [if_no old_a, if_yes new_b] at same
        exact absurd same.symm (prize_new given_b was_a kept_a)
      · obtain ⟨_, root_b, was_b, _⟩ := called_root found_b
        rw [if_no old_a, if_no old_b] at same
        exact fits.one k k' root_a root_b was_a was_b same (frozen_a.symm.trans soft_a)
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
    · have value : (if r = into then m1.reg out else m.reg r) = m.reg r := if_no here
      rw [answered_seen, if_no here]
      show Agrees _ _ _ _ ((c.called roots params).seen r)
        (if r = into then m1.reg out else m.reg r)
      rw [value]
      exact old_regs r
  case alive =>
    intro k after known
    try dsimp only
    rcases after_root known with ⟨same, shape, names, is_given, is⟩ | ⟨other, found⟩
    · obtain ⟨jr, rootr, known_r, alive_r, _, _, is_prize, _⟩ := won shape names is_given
      rw [if_yes same, is_prize, back.exit.alive jr rootr known_r, alive_r, is]
    · obtain ⟨kept, root, was, same_alive, _⟩ := called_root found
      rw [if_no other, same_alive, ← fits.alive k root was]
      cases role : passed roots params k with
      | none =>
        cases frozen : root.frozen with
        | false => exact back.kept.alive _ (Or.inl (root_framed was frozen role))
        | true =>
          have live := fits.view_top was frozen
          rcases sight_quiet fits passing (Or.inr ⟨root, was, frozen, .self⟩) was role with
            framed | pinned
          · exact back.kept.alive _ (Or.inl (framed _ _ .self))
          · obtain ⟨ty, _, _, known_y, _⟩ := back.exit.pin_tag (pinned.kept back.kept)
            rw [live]
            exact (back.exit.tops _ ty known_y).1
      | some param =>
        exact back.kept.alive _ (Or.inr ⟨_, lentAs_of role (kept_role role kept)
          fun n other role_n same => passing.single fits n other role_n role same⟩)
  case roots =>
    intro k after known alive soft
    try dsimp only
    rcases after_root known with ⟨same, shape, names, is_given, is⟩ | ⟨other, found⟩
    · obtain ⟨jr, rootr, known_r, alive_r, own_r, shape_r, is_prize, _⟩ :=
        won shape names is_given
      have top_tag := back.exit.roots jr rootr known_r alive_r
        (back.exit.soft_of_own known_r own_r)
      rw [if_yes same, is_prize, backTag_out (exit_out top_tag), is, top_tag, shape_r]
    · obtain ⟨kept, root, was, same_alive, same_shape, _, same_frozen, _⟩ := called_root found
      have live : root.alive = true := same_alive ▸ alive
      have top_tag := fits.roots k root was live (same_frozen.symm.trans soft)
      rw [if_no other, same_shape]
      cases role : passed roots params k with
      | none =>
        rw [backTag_in (root_framed was (same_frozen.symm.trans soft) role)]
        exact top_tag
      | some param =>
        obtain ⟨j, root1, known1, same, alive1, _, shape1, soft1⟩ :=
          back.link fits passing role (kept_role role kept)
        obtain ⟨root0, found0, _, shape0, _⟩ := passing k param role
        rw [was] at found0
        cases found0
        have exit_tag := back.exit.roots j root1 known1 alive1 soft1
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
      obtain ⟨k, live, same⟩ := top_after known1 alive1 (back.exit.top_soft known known1 here)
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
      obtain ⟨i, _, picked⟩ := List.mem_flatMap.mp among
      cases slot : roots.getD i none with
      | some n =>
        rw [slot] at picked
        have here : s = n := by simpa using picked
        rw [here]
        exact Nat.lt_succ_of_lt (listed i n (getD_slot slot)).1
      | none =>
        rw [slot] at picked
        cases sight : sights.getD i none with
        | none =>
          rw [sight] at picked
          simp at picked
        | some tops =>
          rw [sight] at picked
          have among_tops : s ∈ tops := by simpa using picked
          obtain ⟨root, found_s, _⟩ := seeing i tops (getD_slot sight) s among_tops
          exact Nat.lt_succ_of_lt (fits.known_lt found_s)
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
      have is_n : k = n := same_root found found_n kept_n (fits.top_soft known found_n there)
        (here1.trans there.symm)
      subst is_n
      rcases after_root found with ⟨new, _⟩ | ⟨_, called⟩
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
      have soft1 := back.exit.top_soft known found1 there
      have has : root1.shape.hasLooks = true := under.has_looks (Shape.part_look_has look)
      rcases others j root1 found1 alive1 with lent | ⟨form, is_given, is_prize⟩
      · -- A value that holds looks is not lent for a change.
        exfalso
        obtain ⟨n, param, role, same, not_own⟩ := back.source found1 lent soft1
        obtain ⟨root_n, found_n, alive_n, shape_n, _, _, not_read, looks_n⟩ :=
          passing n param role
        obtain ⟨j2, root2, found2, same2, _, _, shape2, _⟩ :=
          back.link fits passing role not_own
        have one := back.exit.one j j2 root1 root2 found1 found2 (same.trans same2.symm) soft1
        subst one
        rw [found1] at found2
        cases found2
        obtain ⟨not_lent, _, _⟩ := looks_n (shape2 ▸ has)
        cases pass : param.pass with
        | own => exact not_own pass
        | lent => exact not_lent pass
        | read => exact not_read pass
      · -- The value that is given back: its looks look into what was passed.
        obtain ⟨shape, names⟩ := form
        obtain ⟨jr, rootr, known_r, _, _, shape_r, prize_r, _, looks_r⟩ :=
          won shape names is_given
        have one := back.exit.one j jr root1 rootr found1 known_r (is_prize.trans prize_r) soft1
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
        obtain ⟨s1, among1, within1⟩ :=
          back.exit.looks x t i s j root1 known look found1 there sound_r y inside1
            fun s1 among1 => (sources_r s1 among1).1
        obtain ⟨_, e, at_e, is_param⟩ := sources_r s1 among1
        have role1 : ∃ root_s, c1.root s1 = some root_s ∧ root_s.param = some e := by
          unfold Check.isParam at is_param
          cases value : c1.root s1 with
          | none => simp [value] at is_param
          | some root_s => exact ⟨root_s, rfl, by simpa [value] using is_param⟩
        obtain ⟨root_s, found_s, param_s⟩ := role1
        cases slot : roots.getD e none with
        | some n =>
          obtain ⟨low, ⟨param, role⟩, at_place⟩ := listed e n (getD_slot slot)
          have live_n := (live_old (Nat.ne_of_lt low)
            (living n (List.mem_flatMap.mpr ⟨e, at_e, by rw [slot]; simp⟩))).2
          obtain ⟨ty, known_y, shape_y, top⟩ :=
            back.given_part fits passing found_s param_s role (kept_role role live_n) at_place
              within1
          refine ⟨n, List.mem_flatMap.mpr ⟨e, at_e, by rw [slot]; simp⟩,
            Or.inl ⟨ty, by rw [backTag_out (exit_out known_y)]; exact known_y, shape_y, ?_⟩⟩
          try dsimp only
          rw [same_place (Nat.ne_of_lt low)]
          exact top
        | none =>
          have named := back.exit.named s1 root_s e found_s param_s
          obtain ⟨tops, sight, t0, among0, within0⟩ :=
            viewed e _ _ named slot fun shape' names' same => by
              rw [is_given] at same
              cases same
              exact at_e
          have unpassed0 := clear shape names is_given e at_e tops sight t0 among0
          obtain ⟨root0, found0, _⟩ := seeing e tops sight t0 among0
          have held := back.seen_part fits found_s
            (sight_quiet fits passing within0 found0 unpassed0) within0 within1
          exact ⟨t0, List.mem_flatMap.mpr ⟨e, at_e, by
              rw [slot, List.getD_eq_getElem?_getD, sight]
              simpa using among0⟩,
            within_kept found0 (calm_of_none unpassed0).2 held⟩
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
  case choice =>
    intro x t known
    by_cases framed : calleeFrame place tag m roots params x
    · rw [backTag_in framed] at known
      have cells : m1.cells x = m.cells x := back.kept.cells x framed
      try dsimp only
      rw [cells]
      exact fits.choice x t known
    · rw [backTag_out framed] at known
      exact back.exit.choice x t known
  case choices =>
    intro k after u y known frozen under
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at frozen
      cases frozen
    · obtain ⟨_, root, was, _, same_shape, _, same_frozen, _⟩ := called_root found
      try dsimp only at under
      rw [if_no other, same_shape] at under
      exact fits.choices_kept outer was (same_frozen.symm.trans frozen) under
  case empties =>
    intro k after known alive soft_k e among
    try dsimp only
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at among
      cases among
    · obtain ⟨kept, root, was, same_alive, _, _, same_frozen, _, _, _, empty⟩ :=
        called_root found
      obtain ⟨was_empty, calm⟩ := empty e among
      have live : root.alive = true := same_alive ▸ alive
      have soft_was : root.frozen = false := same_frozen.symm.trans soft_k
      have hollow := fits.empties k root was live soft_was e was_empty
      rw [if_no other]
      cases role : passed roots params k with
      | none =>
        have cells : m1.cells (place k) = m.cells (place k) :=
          back.kept.cells _ (root_framed was soft_was role)
        rw [cells]
        exact hollow
      | some param =>
        have moved : handed roots params k = true := handed_true.mpr ⟨param, role⟩
        rw [calm] at moved
        cases moved
  case outside =>
    intro x framed
    exact Nat.lt_of_lt_of_le (fits.outside x framed) back.kept.next
  case lents =>
    intro k after known lent soft
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at lent
      cases lent
    · obtain ⟨_, root, was, _, _, same_lent, same_frozen, _⟩ := called_root found
      try dsimp only
      rw [if_no other]
      exact fits.lents k root was (same_lent ▸ lent) (same_frozen.symm.trans soft)
  case guests =>
    intro x form lent
    obtain ⟨k, root, known, here, alive, is_lent, same_shape, same_frozen⟩ :=
      fits.guests x form lent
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
    · obtain ⟨_, root, was, _, same_shape, _, _, same_param, _⟩ := called_root found
      try dsimp only
      rw [if_no other, same_shape]
      exact fits.named k root i was (same_param ▸ role)
  case views =>
    intro k after known frozen
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at frozen
      cases frozen
    · obtain ⟨_, root, was, _, same_shape, same_lent, same_frozen, _⟩ := called_root found
      obtain ⟨lent, kinds⟩ := fits.view_kept outer was (same_frozen.symm.trans frozen)
      refine ⟨same_lent.trans lent, ?_⟩
      try dsimp only
      rw [if_no other, same_shape]
      exact kinds
  case gazes =>
    intro k after u y i s known frozen sound under look z inside
    rcases after_root known with ⟨_, shape, names, _, is⟩ | ⟨other, found⟩
    · rw [is] at frozen
      cases frozen
    · obtain ⟨_, root, was, _, same_shape, _, same_frozen, _, same_srcs, calm, _⟩ :=
        called_root found
      obtain ⟨sound_root, quiet⟩ := calm sound
      try dsimp only at under
      rw [if_no other, same_shape] at under
      rw [same_srcs]
      exact inside_kept root.srcs s z (fits.srcs k root was) quiet
        (fits.gaze_kept outer was (same_frozen.symm.trans frozen) sound_root under look z
          inside)
  case firms =>
    intro r tops s x firm seen value living
    have other : r ≠ into := by
      intro here
      simp [Check.answered, here] at firm
    have was_firm : c.firm r = true := by
      simpa [Check.answered, Check.called, other] using firm
    have value_c : m.reg r = .ptr x := by
      simpa [other] using value
    have seen_c : (c.called roots params).seen r = .item tops s ∨
        (c.called roots params).seen r = .loose tops s := by
      simpa [Check.answered, other] using seen
    have old_seen : (c.seen r = .item tops s ∨ c.seen r = .loose tops s) ∧
        ¬tops.any (given roots params) = true := by
      dsimp only [Check.called] at seen_c
      cases was : c.seen r with
      | null => simp [was] at seen_c
      | plain => simp [was] at seen_c
      | gone => simp [was] at seen_c
      | root k =>
        simp only [was] at seen_c
        by_cases gone : given roots params k = true
        · simp [gone] at seen_c
        · simp [gone] at seen_c
      | item names t =>
        simp only [was] at seen_c
        by_cases lost : (names.any (given roots params) ||
            (names.any (shaken roots params) && !c.firm r)) = true
        · simp only [if_yes lost] at seen_c
          rcases seen_c with wrong | wrong <;> cases wrong
        · simp only [if_no lost] at seen_c
          simp only [Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true', not_or, not_and,
            Bool.not_eq_false] at lost
          rcases seen_c with same | wrong
          · cases same
            exact ⟨Or.inl rfl, lost.1⟩
          · cases wrong
      | loose names t =>
        simp only [was] at seen_c
        by_cases lost : (names.any (given roots params) ||
            (names.any (shaken roots params) && !c.firm r)) = true
        · simp only [if_yes lost] at seen_c
          rcases seen_c with wrong | wrong <;> cases wrong
        · simp only [if_no lost] at seen_c
          simp only [Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true', not_or, not_and,
            Bool.not_eq_false] at lost
          rcases seen_c with wrong | same
          · cases wrong
          · cases same
            exact ⟨Or.inr rfl, lost.1⟩
    have low : ∀ t ∈ tops, t < c.next := by
      have agree := fits.regs r
      rcases old_seen.1 with item | loose
      · rw [item] at agree
        exact agree.1
      · rw [loose] at agree
        exact agree.1
    have living_c : ∀ t ∈ tops, c.Live t := fun t among =>
      (live_old (Nat.ne_of_lt (low t among)) (living t among)).1
    obtain ⟨t, among, root_t, found_t, way⟩ :=
      fits.firms r tops s x was_firm old_seen.1 value_c living_c
    obtain ⟨root_t', found_t', alive_t⟩ := living_c t among
    rw [found_t] at found_t'
    cases found_t'
    have kept_t : given roots params t = false := by
      cases given_t : given roots params t with
      | false => rfl
      | true => exact absurd (List.any_eq_true.mpr ⟨t, among, given_t⟩) old_seen.2
    obtain ⟨now, found_now, _, same_shape, _⟩ := keep_root found_t kept_t
    refine ⟨t, among, now, found_now, ?_⟩
    try dsimp only
    rw [same_shape, same_place (old found_t)]
    exact firm_way found_t alive_t kept_t way
  case notes =>
    have cells_kept := fun {k root} known alive role {s z} =>
      back.cells_kept fits passing (k := k) (root := root) known alive role (s := s) (z := z)
    have noted : ∀ {r : Nat}, r ≠ into → ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).note r =
          (c.note r).without fun k _ => handed roots params k := fun other => if_no other
    have none_at : ((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).note into = {} :=
      if_yes rfl
    have way_from : ∀ {r n i : Nat}, (((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).note r).way =
          some (n, i) → r ≠ into ∧ (c.note r).way = some (n, i) ∧
            passed roots params n = none := by
      intro r n i found
      by_cases here : r = into
      · rw [here, none_at] at found
        cases found
      · rw [noted here] at found
        obtain ⟨was, free⟩ := Note.way_left found
        exact ⟨here, was, by simpa [handed] using free⟩
    have came_from : ∀ {r n i : Nat}, (((c.called roots params).answered into
        (gives.map fun form => (form.1, sources roots sights form.2))).note r).came =
          some (n, i) → r ≠ into ∧ (c.note r).came = some (n, i) ∧
            passed roots params n = none := by
      intro r n i found
      by_cases here : r = into
      · rw [here, none_at] at found
        cases found
      · rw [noted here] at found
        obtain ⟨was, free⟩ := Note.came_left found
        exact ⟨here, was, by simpa [handed] using free⟩
    refine fits.notes.after (Nat.le_succ _) ?_ ?_ ?_ ?_ ?_ ?_
    · intro r n i found
      obtain ⟨other, was, _⟩ := way_from found
      exact ⟨was, if_no other⟩
    · intro r n i found
      obtain ⟨other, was, _⟩ := came_from found
      exact ⟨was, if_no other⟩
    · intro n after low found alive
      rcases after_root found with ⟨new, _⟩ | ⟨other, called⟩
      · exact absurd new (Nat.ne_of_lt low)
      · obtain ⟨_, root, was, same_alive, same_shape, _⟩ := called_root called
        exact ⟨root, was, same_alive ▸ alive, same_shape.symm, same_place other,
          fun i inside => (called_full called was i inside).1⟩
    · intro n after far found
      rcases after_root found with ⟨_, shape, names, _, is⟩ | ⟨_, called⟩
      · rw [is]
      · obtain ⟨_, root, was, _⟩ := called_root called
        exact (fits.no_far was far).elim
    · intro r n i x root found value known alive _ below
      obtain ⟨_, _, role⟩ := way_from found
      refine below.along ?_
      intro u y j s w _ above _ among _
      show w ∈ m1.cells y j
      rw [cells_kept known alive role above]
      exact among
    · intro n root i known alive some_note some_cell
      have role : passed roots params n = none := by
        obtain ⟨after, found, either⟩ := some_note
        rcases either with full | ⟨r, came⟩
        · rcases after_root found with ⟨_, shape, names, _, is⟩ | ⟨_, called⟩
          · rw [is] at full
            cases full
          · simpa [handed] using (called_full called known i full).2
        · exact (came_from came).2.2
      show m1.cells (place n) i ≠ []
      rw [cells_kept known alive role .self]
      exact some_cell

end Tz.Ledger
