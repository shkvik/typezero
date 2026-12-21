import Tz.Ledger.Paths

/-!
A call, seen from both sides.

The callee runs in a world cut out of the world of the caller: the roots that are passed
become its own roots or the blocks it was lent, with all that is under them, and every
other old block is its frame, which it never touches. When it comes back, what it was lent
is alive, what it was given is freed or kept by somebody the caller knows, and the frame is
as it was. From that the state the caller holds after the call describes the machine again.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

open Check

/-- What the callee was lent, by block: the shape of the value and whether it may only be
read. A block that is given away is not lent. -/
def lentAs (place : Nat → Blk) : List (Option Nat) → List Param → Blk → Option (Shape × Bool)
  | some n :: roots, param :: params, x =>
    if x = place n then
      if param.pass = .own then none else some (param.shape, param.pass == .read)
    else lentAs place roots params x
  | none :: roots, _ :: params, x => lentAs place roots params x
  | _, _, _ => none

/-- The frame of the callee: every old block that is no part of a value that is passed. -/
def calleeFrame (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (roots : List (Option Nat)) (params : List Param) (x : Blk) : Prop :=
  x.1 < m.next ∧ ∀ t, tag x = some t → ∀ k param, passed roots params k = some param →
    t.top ≠ place k

theorem lentAs_some {place : Nat → Blk} : ∀ {roots : List (Option Nat)} {params : List Param}
    {x : Blk} {form : Shape × Bool}, lentAs place roots params x = some form →
    ∃ k param, passed roots params k = some param ∧ x = place k ∧ param.pass ≠ .own ∧
      form = (param.shape, param.pass == .read)
  | [], _, _, _, found => by simp [lentAs] at found
  | none :: _, [], _, _, found => by simp [lentAs] at found
  | some _ :: _, [], _, _, found => by simp [lentAs] at found
  | none :: roots, param :: params, x, form, found => by
    unfold lentAs at found
    obtain ⟨k, other, role, rest⟩ := lentAs_some found
    exact ⟨k, other, by simpa [passed] using role, rest⟩
  | some n :: roots, param :: params, x, form, found => by
    unfold lentAs at found
    by_cases here : x = place n
    · rw [if_yes here] at found
      by_cases own : param.pass = .own
      · rw [if_yes own] at found
        cases found
      · rw [if_no own] at found
        cases found
        exact ⟨n, param, by simp [passed], here, own, rfl⟩
    · rw [if_no here] at found
      obtain ⟨k, other, role, same, rest⟩ := lentAs_some found
      refine ⟨k, other, ?_, same, rest⟩
      have differ : n ≠ k := fun back => here (back ▸ same)
      simp [passed, differ, role]

theorem lentAs_of {place : Nat → Blk} : ∀ {roots : List (Option Nat)} {params : List Param}
    {k : Nat} {param : Param}, passed roots params k = some param → param.pass ≠ .own →
    (∀ n other, passed roots params n = some other → place n = place k → n = k) →
    lentAs place roots params (place k) = some (param.shape, param.pass == .read)
  | [], _, _, _, role, _, _ => by simp [passed] at role
  | none :: _, [], _, _, role, _, _ => by simp [passed] at role
  | some _ :: _, [], _, _, role, _, _ => by simp [passed] at role
  | none :: roots, other :: params, k, param, role, lent, single => by
    unfold passed at role
    unfold lentAs
    refine lentAs_of role lent ?_
    intro j third role_j same
    exact single j third (by simpa [passed] using role_j) same
  | some n :: roots, other :: params, k, param, role, lent, single => by
    unfold passed at role
    unfold lentAs
    by_cases here : n = k
    · rw [if_yes here] at role
      cases role
      rw [if_yes (by rw [here]), if_no lent]
    · rw [if_no here] at role
      have apart : place k ≠ place n := by
        intro same
        exact here (single n other (by simp [passed]) same.symm)
      rw [if_no apart]
      refine lentAs_of role lent ?_
      intro j third role_j same
      refine single j third ?_ same
      by_cases first : n = j
      · exact absurd (single n other (by simp [passed]) (first ▸ same)) here
      · simp [passed, first, role_j]

theorem given_true {roots : List (Option Nat)} {params : List Param} {k : Nat} :
    given roots params k = true ↔ ∃ param, passed roots params k = some param ∧
      param.pass = .own := by
  unfold given
  cases role : passed roots params k with
  | none => simp
  | some param => simp

theorem shaken_true {roots : List (Option Nat)} {params : List Param} {k : Nat} :
    shaken roots params k = true ↔ ∃ param, passed roots params k = some param ∧
      (param.pass = .own ∨ (param.pass = .lent ∧ param.shape.owns = true)) := by
  unfold shaken
  cases role : passed roots params k with
  | none => simp
  | some param => simp

theorem handed_true {roots : List (Option Nat)} {params : List Param} {k : Nat} :
    handed roots params k = true ↔ ∃ param, passed roots params k = some param ∧
      param.pass ≠ .read := by
  unfold handed
  cases role : passed roots params k with
  | none => simp
  | some param => simp

/-- What the check asks of the roots that are passed. -/
def Passing (c : Check) (roots : List (Option Nat)) (params : List Param) : Prop :=
  ∀ k param, passed roots params k = some param →
    ∃ root, c.root k = some root ∧ root.alive = true ∧ root.shape = param.shape ∧
      (param.pass = .own → root.lent = false) ∧ (param.pass = .lent → root.frozen = false) ∧
      (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false ∧
        ∀ s ∈ root.srcs, ∃ i ∈ param.into, roots[i]? = some (some s))

section Sides

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {roots : List (Option Nat)} {params : List Param}

/-- Two roots that are passed and are one block are one root. -/
theorem Passing.single (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params) :
    ∀ n other, passed roots params n = some other → ∀ {k : Nat} {param : Param},
      passed roots params k = some param → place n = place k → n = k := by
  intro n other role_n k param role_k same
  obtain ⟨root_n, known_n, _⟩ := passing n other role_n
  obtain ⟨root_k, known_k, _⟩ := passing k param role_k
  exact fits.one n k root_n root_k known_n known_k same

/-- The frame of the caller is in the frame of the callee. -/
theorem frame_in (fits : Fits frame guest origin place tag c m) {x : Blk} (framed : frame x) :
    calleeFrame place tag m roots params x := by
  refine ⟨fits.outside x framed, ?_⟩
  intro t known
  exact absurd framed (fits.tops x t known).2.1

/-- A part of the value of a root that is not passed is in the frame of the callee. -/
theorem part_in (fits : Fits frame guest origin place tag c m) (passing : Passing c roots params)
    {x : Blk} {t : Tag} {k : Nat} {root : Root} (known : tag x = some t)
    (found : c.root k = some root) (here : place k = t.top)
    (apart : passed roots params k = none) : calleeFrame place tag m roots params x := by
  refine ⟨fits.tag_low known, ?_⟩
  intro t' known' n param role
  rw [known] at known'
  cases known'
  obtain ⟨other, found_n, _⟩ := passing n param role
  have differ : k ≠ n := by
    intro same
    rw [same, role] at apart
    cases apart
  rw [← here]
  exact fits.other found found_n differ

/-- A part of the value of a root that is passed is not in the frame of the callee. -/
theorem part_out {x : Blk} {t : Tag} {k : Nat} {param : Param} (known : tag x = some t)
    (here : place k = t.top) (role : passed roots params k = some param) :
    ¬calleeFrame place tag m roots params x :=
  fun framed => framed.2 t known k param role here.symm

/-- What the callee came back with. -/
structure Back (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (roots : List (Option Nat)) (params : List Param) (place1 : Nat → Blk)
    (tag1 : Blk → Option Tag) (c1 : Check) (m1 : Machine) : Prop where
  exit : Fits (calleeFrame place tag m roots params) (lentAs place roots params)
    (fun i => (roots.getD i none).map place) place1 tag1 c1 m1
  kept : Kept (calleeFrame place tag m roots params) (lentAs place roots params) m m1

variable {place1 : Nat → Blk} {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

/-- A root that was lent is a root of the callee at its return, alive and of the same
shape. -/
theorem Back.link (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params)
    (back : Back place tag m roots params place1 tag1 c1 m1) {k : Nat} {param : Param}
    (role : passed roots params k = some param) (lent : param.pass ≠ .own) :
    ∃ j root1, c1.root j = some root1 ∧ place1 j = place k ∧ root1.alive = true ∧
      root1.lent = true ∧ root1.shape = param.shape ∧
      root1.frozen = (param.pass == .read) :=
  back.exit.guests (place k) param.shape (param.pass == .read)
    (lentAs_of role lent fun n other role_n same => passing.single fits n other role_n role same)

/-- A root the callee holds as lent is a root the caller passed, and not as a gift. -/
theorem Back.source (back : Back place tag m roots params place1 tag1 c1 m1) {j : Nat}
    {root1 : Root} (known : c1.root j = some root1) (lent : root1.lent = true) :
    ∃ k param, passed roots params k = some param ∧ place1 j = place k ∧
      param.pass ≠ .own := by
  obtain ⟨form, is_guest⟩ := back.exit.lents j root1 known lent
  obtain ⟨k, param, role, same, not_own, _⟩ := lentAs_some is_guest
  exact ⟨k, param, role, same, not_own⟩

/-- The value of a root that was passed to be read is as it was, part by part. -/
theorem Back.read_tree (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params)
    (back : Back place tag m roots params place1 tag1 c1 m1) {k : Nat} {param : Param}
    (role : passed roots params k = some param) (read : param.pass = .read) {x : Blk}
    {t : Tag} (known : tag x = some t) (top : t.top = place k) :
    m1.cells x = m.cells x ∧ m1.alive x = m.alive x ∧
      ∃ t1, tag1 x = some t1 ∧ t1.shape = t.shape ∧ t1.top = place k := by
  have not_own : param.pass ≠ .own := by
    rw [read]
    exact fun wrong => nomatch wrong
  obtain ⟨root, found, alive, shape, _⟩ := passing k param role
  have lent := lentAs_of (place := place) role not_own
    fun n other role_n same => passing.single fits n other role_n role same
  rw [read] at lent
  obtain ⟨n, root_n, found_n, _, here, under⟩ := fits.tag_under t.level known rfl
  have same := fits.one n k root_n root found_n found (here.trans top)
  subst same
  rw [found] at found_n
  cases found_n
  rw [shape] at under
  obtain ⟨cells, living⟩ := back.kept.still (place n) param.shape lent t.shape x under
  refine ⟨cells, living, ?_⟩
  have moved : Under m1.cells param.shape (place n) t.shape x :=
    under.same fun u y above => (back.kept.still (place n) param.shape lent u y above).1
  obtain ⟨j, root1, found1, there, alive1, _, shape1, _⟩ := back.link fits passing role not_own
  rw [← there, ← shape1] at moved
  obtain ⟨t1, known1, same_shape, same_top⟩ := back.exit.under_root found1 alive1 moved
  exact ⟨t1, known1, same_shape, same_top.trans there⟩

/-- What the callee holds as a part of a value it was passed to read was a part of that
value before the call. -/
theorem Back.read_back (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params)
    (back : Back place tag m roots params place1 tag1 c1 m1) {k : Nat} {param : Param}
    (role : passed roots params k = some param) (read : param.pass = .read) {x : Blk}
    {t1 : Tag} (known1 : tag1 x = some t1) (top : t1.top = place k) :
    m1.cells x = m.cells x ∧ ∃ t, tag x = some t ∧ t.shape = t1.shape ∧ t.top = place k := by
  have not_own : param.pass ≠ .own := by
    rw [read]
    exact fun wrong => nomatch wrong
  obtain ⟨root, found, alive, shape, _⟩ := passing k param role
  have lent := lentAs_of (place := place) role not_own
    fun n other role_n same => passing.single fits n other role_n role same
  rw [read] at lent
  obtain ⟨j, root1, found1, there, alive1, _, shape1, _⟩ := back.link fits passing role not_own
  obtain ⟨j', root', found', _, here', under⟩ := back.exit.tag_under t1.level known1 rfl
  have same := back.exit.one j' j root' root1 found' found1 (here'.trans (top.trans there.symm))
  subst same
  rw [found1] at found'
  cases found'
  rw [there, shape1] at under
  have before : Under m.cells param.shape (place k) t1.shape x :=
    under.back fun u y above => (back.kept.still (place k) param.shape lent u y above).1
  rw [← shape] at before
  obtain ⟨t, known, same_shape, same_top⟩ := fits.under_root found alive before
  rw [shape] at before
  exact ⟨(back.kept.still (place k) param.shape lent t1.shape x before).1, t, known, same_shape,
    same_top⟩

/-- The block the callee gives back. -/
def prize (m1 : Machine) (out : Nat) : Blk :=
  match m1.reg out with
  | .ptr b => b
  | _ => (0, 0)

/-- What the test of the return says: what is given back is an alive root of the callee's
own, of the shape the signature says, whose looks look into parameters the signature names;
and every other alive root of the callee is lent. -/
theorem finished_parts {inner : Blk → Prop} {lent : Blk → Option (Shape × Bool)}
    {source : Nat → Option Blk} {gives : Option (Shape × List Nat)} {out : Nat}
    (exit : Fits inner lent source place1 tag1 c1 m1)
    (finished : c1.finished gives out = true) :
    (∀ shape names, gives = some (shape, names) → ∃ jr rootr, c1.root jr = some rootr ∧
        rootr.alive = true ∧ rootr.lent = false ∧ rootr.shape = shape ∧
        prize m1 out = place1 jr ∧ m1.reg out = .ptr (place1 jr) ∧
        (shape.hasLooks = true → rootr.stale = false ∧
          ∀ s ∈ rootr.srcs, c1.Live s ∧ ∃ i ∈ names, c1.isParam s i = true)) ∧
      ∀ j root1, c1.root j = some root1 → root1.alive = true →
        root1.lent = true ∨ ∃ form, gives = some form ∧ place1 j = prize m1 out := by
  cases gives with
  | none =>
    refine ⟨fun shape names wrong => (nomatch wrong), ?_⟩
    intro j root1 known alive
    have low := exit.known_lt known
    have one := List.all_eq_true.mp finished j (List.mem_range.mpr low)
    exact Or.inl (by simpa [known, alive] using one)
  | some form =>
    obtain ⟨shape, names⟩ := form
    unfold Check.finished at finished
    cases mine : c1.mine out with
    | none => simp [mine] at finished
    | some pair =>
      obtain ⟨jr, rootr⟩ := pair
      simp only [mine, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
        List.mem_range, Bool.or_eq_true] at finished
      obtain ⟨⟨same_shape, looks⟩, others⟩ := finished
      obtain ⟨found, own⟩ := mine_some mine
      obtain ⟨seen, known, alive⟩ := owner_some found
      have agree := exit.regs out
      rw [seen] at agree
      have value : m1.reg out = .ptr (place1 jr) := agree.2
      have won : prize m1 out = place1 jr := by
        unfold prize
        rw [value]
      constructor
      · intro wanted listed is_wanted
        cases is_wanted
        refine ⟨jr, rootr, known, alive, own, same_shape, won, value, ?_⟩
        intro has
        rcases looks with plain | both
        · rw [has] at plain
          cases plain
        · simp only [Bool.not_eq_true', List.any_eq_true] at both
          refine ⟨both.1, fun s among => ?_⟩
          obtain ⟨live, i, at_i, is⟩ := both.2 s among
          exact ⟨live_iff.mp live, i, at_i, is⟩
      · intro j root1 known_j alive_j
        rcases others j (exit.known_lt known_j) with same | rest
        · exact Or.inr ⟨_, rfl, by rw [same, won]⟩
        · exact Or.inl (by simpa [known_j, alive_j] using rest)

theorem kept_role {k : Nat} {param : Param} (role : passed roots params k = some param)
    (kept : given roots params k = false) : param.pass ≠ .own := by
  intro own
  have gone : given roots params k = true := given_true.mpr ⟨param, role, own⟩
  rw [kept] at gone
  cases gone

theorem calm_of_none {k : Nat} (role : passed roots params k = none) :
    given roots params k = false ∧ shaken roots params k = false := by
  constructor
  · cases value : given roots params k with
    | false => rfl
    | true =>
      obtain ⟨param, found, _⟩ := given_true.mp value
      rw [role] at found
      cases found
  · cases value : shaken roots params k with
    | false => rfl
    | true =>
      obtain ⟨param, found, _⟩ := shaken_true.mp value
      rw [role] at found
      cases found

theorem kept_of_calm {k : Nat} (calm : shaken roots params k = false) :
    given roots params k = false := by
  cases value : given roots params k with
  | false => rfl
  | true =>
    obtain ⟨param, role, own⟩ := given_true.mp value
    have moved : shaken roots params k = true := shaken_true.mpr ⟨param, role, Or.inl own⟩
    rw [calm] at moved
    cases moved

theorem called_root {k : Nat} {after : Root}
    (known : (c.called roots params).root k = some after) :
    given roots params k = false ∧ ∃ root, c.root k = some root ∧ after.alive = root.alive ∧
      after.shape = root.shape ∧ after.lent = root.lent ∧ after.frozen = root.frozen ∧
      after.param = root.param ∧ after.srcs = root.srcs ∧
      (after.stale = false →
        root.stale = false ∧ ∀ s ∈ root.srcs, shaken roots params s = false) ∧
      ∀ e ∈ after.empty, e ∈ root.empty ∧ handed roots params k = false := by
  dsimp only [Check.called] at known
  by_cases gone : given roots params k = true
  · rw [if_yes gone] at known
    cases known
  · rw [if_no gone] at known
    have kept : given roots params k = false := by
      cases value : given roots params k with
      | false => rfl
      | true => exact absurd value gone
    cases was : c.root k with
    | none =>
      rw [was] at known
      cases known
    | some root =>
      rw [was] at known
      refine ⟨kept, root, rfl, ?_⟩
      have shape := Option.some.inj known
      rw [← shape]
      refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
      · intro sound
        have both : (root.stale || root.srcs.any (shaken roots params)) = false := sound
        simp only [Bool.or_eq_false_iff] at both
        refine ⟨both.1, fun s among => ?_⟩
        cases value : shaken roots params s with
        | false => rfl
        | true =>
          have any : root.srcs.any (shaken roots params) = true :=
            List.any_eq_true.mpr ⟨s, among, value⟩
          rw [both.2] at any
          cases any
      · intro e among
        have inside : e ∈ (if handed roots params k = true then [] else root.empty) := among
        by_cases moved : handed roots params k = true
        · rw [if_yes moved] at inside
          cases inside
        · rw [if_no moved] at inside
          refine ⟨inside, ?_⟩
          cases value : handed roots params k with
          | false => rfl
          | true => exact absurd value moved

theorem called_known {k : Nat} {root : Root} (known : c.root k = some root)
    (kept : given roots params k = false) :
    ∃ after, (c.called roots params).root k = some after ∧ after.alive = root.alive ∧
      after.shape = root.shape ∧ after.lent = root.lent ∧ after.frozen = root.frozen := by
  refine ⟨
    { root with
      stale := root.stale || root.srcs.any (shaken roots params)
      empty := if handed roots params k then [] else root.empty }, ?_, rfl, rfl, rfl, rfl⟩
  dsimp only [Check.called]
  rw [if_no (by simp [kept]), known]
  rfl

theorem answered_root (b : Check) (into : Nat) (gives : Option (Shape × List Nat)) (k : Nat) :
    (b.answered into gives).root k =
      if k = b.next then
        gives.map fun form => ({ alive := true, shape := form.1, srcs := form.2 } : Root)
      else b.root k := rfl

theorem answered_seen (b : Check) (into : Nat) (gives : Option (Shape × List Nat)) (r : Nat) :
    (b.answered into gives).seen r =
      if r = into then
        match gives with
        | some _ => .root b.next
        | none => .gone
      else b.seen r := rfl

theorem called_next (c : Check) (roots : List (Option Nat)) (params : List Param) :
    (c.called roots params).next = c.next := rfl

open Classical in
/-- The parts of values the caller knows after the call: in the frame of the callee they
are what they were, and elsewhere they are what the callee left. -/
noncomputable def backTag (inner : Blk → Prop) (tag tag1 : Blk → Option Tag) (x : Blk) :
    Option Tag :=
  if inner x then tag x else tag1 x

open Classical in
theorem backTag_in {inner : Blk → Prop} {tag tag1 : Blk → Option Tag} {x : Blk}
    (framed : inner x) : backTag inner tag tag1 x = tag x := by
  unfold backTag
  rw [if_yes framed]

open Classical in
theorem backTag_out {inner : Blk → Prop} {tag tag1 : Blk → Option Tag} {x : Blk}
    (apart : ¬inner x) : backTag inner tag tag1 x = tag1 x := by
  unfold backTag
  rw [if_no apart]

end Sides

end Tz.Ledger
