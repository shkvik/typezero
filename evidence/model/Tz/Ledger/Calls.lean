import Tz.Ledger.Paths

/-!
A call, seen from both sides.

The callee runs in a world cut out of the world of the caller: the roots that are passed to
be changed or taken become its own roots or the blocks it was lent, with all that is under
them, and every other old block is its frame, which it never changes. What is passed only
to be read is of that frame: the callee gets the address of a block and reads what is under
it. When the callee comes back, what it was lent is alive, what it was given is freed or
kept by somebody the caller knows, and the frame is as it was. From that the state the
caller holds after the call describes the machine again.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

open Check

/-- What the callee was lent for a change, by block: the shape of the value. A block that
is given away is not lent. -/
def lentAs (place : Nat → Blk) : List (Option Nat) → List Param → Blk → Option Shape
  | some n :: roots, param :: params, x =>
    if x = place n then
      if param.pass = .own then none else some param.shape
    else lentAs place roots params x
  | none :: roots, _ :: params, x => lentAs place roots params x
  | _, _, _ => none

/-- The frame of the callee: every old block that is no part of a value that is passed to
be changed or taken. -/
def calleeFrame (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (roots : List (Option Nat)) (params : List Param) (x : Blk) : Prop :=
  x.1 < m.next ∧ ∀ t, tag x = some t → ∀ k param, passed roots params k = some param →
    t.top ≠ place k

theorem lentAs_some {place : Nat → Blk} : ∀ {roots : List (Option Nat)} {params : List Param}
    {x : Blk} {form : Shape}, lentAs place roots params x = some form →
    ∃ k param, passed roots params k = some param ∧ x = place k ∧ param.pass ≠ .own ∧
      form = param.shape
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
    lentAs place roots params (place k) = some param.shape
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
    handed roots params k = true ↔ ∃ param, passed roots params k = some param := by
  unfold handed
  cases role : passed roots params k with
  | none => simp
  | some param => simp

/-- What the check asks of the roots that are passed to be changed or taken. `whole` are
the roots that are passed whole, by argument. -/
def Passing (c : Check) (whole roots : List (Option Nat)) (params : List Param) : Prop :=
  ∀ k param, passed roots params k = some param →
    ∃ root, c.root k = some root ∧ root.alive = true ∧ root.shape = param.shape ∧
      (param.pass = .own → root.lent = false) ∧ root.frozen = false ∧ param.pass ≠ .read ∧
      (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false ∧
        ∀ s ∈ root.srcs, ∃ i ∈ param.into, whole[i]? = some (some s))

section Sides

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {whole roots : List (Option Nat)} {params : List Param} {args : List Nat}

/-- Two roots that are passed and are one block are one root. -/
theorem Passing.single (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params) :
    ∀ n other, passed roots params n = some other → ∀ {k : Nat} {param : Param},
      passed roots params k = some param → place n = place k → n = k := by
  intro n other role_n k param role_k same
  obtain ⟨root_n, known_n, _, _, _, soft_n, _⟩ := passing n other role_n
  obtain ⟨root_k, known_k, _⟩ := passing k param role_k
  exact fits.one n k root_n root_k known_n known_k same soft_n

/-- The frame of the caller is in the frame of the callee. -/
theorem frame_in (fits : Fits frame guest origin place tag c m) {x : Blk} (framed : frame x) :
    calleeFrame place tag m roots params x := by
  refine ⟨fits.outside x framed, ?_⟩
  intro t known
  exact absurd framed (fits.tops x t known).2.1

/-- A part of the value of a root that is not passed is in the frame of the callee. -/
theorem part_in (fits : Fits frame guest origin place tag c m) (passing : Passing c whole roots params)
    {x : Blk} {t : Tag} {k : Nat} {root : Root} (known : tag x = some t)
    (found : c.root k = some root) (here : place k = t.top)
    (apart : passed roots params k = none) : calleeFrame place tag m roots params x := by
  refine ⟨fits.tag_low known, ?_⟩
  intro t' known' n param role
  rw [known] at known'
  cases known'
  obtain ⟨other, found_n, _, _, _, soft_n, _⟩ := passing n param role
  have differ : k ≠ n := by
    intro same
    rw [same, role] at apart
    cases apart
  rw [← here]
  exact fits.apart found found_n differ soft_n

/-- A part of the value of a root that is passed is not in the frame of the callee. -/
theorem part_out {x : Blk} {t : Tag} {k : Nat} {param : Param} (known : tag x = some t)
    (here : place k = t.top) (role : passed roots params k = some param) :
    ¬calleeFrame place tag m roots params x :=
  fun framed => framed.2 t known k param role here.symm

/-- What is passed only to be read is out of the callee's reach. Every block under it is of
the frame of the callee. Or the block sits in a fixed part inside a value that is lent to
the callee, and every part of it is fixed all the way down: the callee can change nothing
in it. -/
def Quiet (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine)
    (roots : List (Option Nat)) (params : List Param) (s : Shape) (x : Blk) : Prop :=
  (∀ u z, Under m.cells s x u z → calleeFrame place tag m roots params z) ∨
    Pinned (lentAs place roots params) m.cells s x

/-- A root the function was lent is not given on: it is lent on, if it is passed at all. -/
theorem Passing.lent_on (passing : Passing c whole roots params) {k : Nat} {root : Root}
    {param : Param} (known : c.root k = some root) (lent : root.lent = true)
    (role : passed roots params k = some param) : param.pass ≠ .own := by
  intro own
  obtain ⟨root0, known0, _, _, mine, _⟩ := passing k param role
  rw [known] at known0
  cases known0
  rw [mine own] at lent
  cases lent

/-- A block that sits in a fixed part inside a value the caller was lent, when the caller
lends the value on: it sits so inside a value the callee is lent. -/
theorem pinned_on (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params) {s : Shape} {y : Blk}
    (pinned : Pinned guest m.cells s y) :
    (∃ k root ty, c.root k = some root ∧ passed roots params k = none ∧ tag y = some ty ∧
        ty.top = place k ∧ ty.shape = s) ∨
      Pinned (lentAs place roots params) m.cells s y := by
  obtain ⟨k, root, t, x, i, found, alive, soft, lent, _, way, fixed, part, inside⟩ :=
    fits.pin_root pinned
  cases role : passed roots params k with
  | none =>
    obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.under_root found alive soft way.under
    have kid := (fits.down x tx i s known_x (shape_x ▸ part)).2 y inside
    exact Or.inl ⟨k, root, _, found, role, kid, top_x, rfl⟩
  | some param =>
    obtain ⟨root0, found0, _, same_shape, _⟩ := passing k param role
    rw [found] at found0
    cases found0
    rw [same_shape] at way
    exact Or.inr ⟨pinned.1, place k, param.shape, t, x, i,
      lentAs_of role (passing.lent_on found lent role)
        (fun n other role_n same => passing.single fits n other role_n role same),
      way, fixed, part, inside⟩

/-- A block that sits in a fixed part inside a value that is lent to the callee is, for the
caller, a part of that value, deeper than its top. -/
theorem lent_pin_tag (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params) {s : Shape} {y : Blk}
    (pinned : Pinned (lentAs place roots params) m.cells s y) :
    ∃ ty k param, tag y = some ty ∧ ty.shape = s ∧ ty.level ≠ 0 ∧
      passed roots params k = some param ∧ ty.top = place k := by
  obtain ⟨_, g, form, t, x, i, lent, way, fixed, part, inside⟩ := pinned
  obtain ⟨k, param, role, here, _, shape⟩ := lentAs_some lent
  obtain ⟨root, found, alive, same_shape, _, soft, _⟩ := passing k param role
  rw [here, shape, ← same_shape] at way
  obtain ⟨tx, known_x, shape_x, top_x⟩ := fits.under_root found alive soft way.under
  have kid := (fits.down x tx i s known_x (shape_x ▸ part)).2 y inside
  exact ⟨_, k, param, kid, rfl, Nat.succ_ne_zero _, role, top_x⟩

/-- A part of the value of a root that is not passed to be changed or taken is out of the
callee's reach. -/
theorem sight_quiet (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params) {t : Nat} {s : Shape} {x : Blk} {root : Root}
    (within : Within place tag c m.cells t s x) (found : c.root t = some root)
    (unpassed : passed roots params t = none) : Quiet place tag m roots params s x := by
  rcases within with ⟨tg, known, shape, top⟩ | ⟨view, found_v, frozen, under⟩
  · refine Or.inl fun u z below => ?_
    subst shape
    obtain ⟨tz, known_z, _, top_z, _⟩ := fits.forest.under known below
    exact part_in fits passing known_z found (top.symm.trans top_z.symm) unpassed
  · rcases (fits.views t view found_v frozen).2 with framed | pinned
    · exact Or.inl fun u z below => frame_in fits (framed u z (under.trans below)).1
    · rcases pinned_on fits passing (pinned.under under) with
        ⟨k, root_k, ty, found_k, role, known_x, top_x, shape_x⟩ | lent_on
      · refine Or.inl fun u z below => ?_
        subst shape_x
        obtain ⟨tz, known_z, _, top_z, _⟩ := fits.forest.under known_x below
        exact part_in fits passing known_z found_k (top_x.symm.trans top_z.symm) role
      · exact Or.inr lent_on

/-- The block each parameter of the callee is: what the register of the argument holds,
with the shape the signature says. -/
def argOrigin (m : Machine) (args : List Nat) (params : List Param) (i : Nat) :
    Option (Blk × Shape) :=
  match args[i]?, params[i]? with
  | some r, some param =>
    match m.reg r with
    | .ptr b => some (b, param.shape)
    | _ => none
  | _, _ => none

/-- What the callee came back with. -/
structure Back (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine) (args : List Nat)
    (roots : List (Option Nat)) (params : List Param) (place1 : Nat → Blk)
    (tag1 : Blk → Option Tag) (c1 : Check) (m1 : Machine) : Prop where
  exit : Fits (calleeFrame place tag m roots params) (lentAs place roots params)
    (argOrigin m args params) place1 tag1 c1 m1
  kept : Kept (calleeFrame place tag m roots params) (lentAs place roots params) m m1

variable {place1 : Nat → Blk} {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

/-- A root that was lent is a root of the callee at its return, alive and of the same
shape. -/
theorem Back.link (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1) {k : Nat} {param : Param}
    (role : passed roots params k = some param) (lent : param.pass ≠ .own) :
    ∃ j root1, c1.root j = some root1 ∧ place1 j = place k ∧ root1.alive = true ∧
      root1.lent = true ∧ root1.shape = param.shape ∧ root1.frozen = false :=
  back.exit.guests (place k) param.shape
    (lentAs_of role lent fun n other role_n same => passing.single fits n other role_n role same)

/-- A root the callee holds as lent for a change is a root the caller passed, and not as a
gift. -/
theorem Back.source (back : Back place tag m args roots params place1 tag1 c1 m1) {j : Nat}
    {root1 : Root} (known : c1.root j = some root1) (lent : root1.lent = true)
    (soft : root1.frozen = false) :
    ∃ k param, passed roots params k = some param ∧ place1 j = place k ∧
      param.pass ≠ .own := by
  obtain ⟨form, is_guest⟩ := back.exit.lents j root1 known lent soft
  obtain ⟨k, param, role, same, not_own, _⟩ := lentAs_some is_guest
  exact ⟨k, param, role, same, not_own⟩

/-- What the caller may not touch, the callee did not touch. -/
theorem Back.outer (fits : Fits frame guest origin place tag c m)
    (passing : Passing c whole roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1) : Kept frame guest m m1 := by
  constructor
  case next => exact back.kept.next
  case alive =>
    intro x quiet
    rcases quiet with framed | ⟨shape, lent⟩
    · exact back.kept.alive x (Or.inl (frame_in fits framed))
    · obtain ⟨k, root, known, here, alive, is_lent, _, soft⟩ := fits.guests x shape lent
      rw [← here]
      cases role : passed roots params k with
      | none =>
        exact back.kept.alive _ (Or.inl (part_in fits passing
          (fits.roots k root known alive soft) known rfl role))
      | some param =>
        exact back.kept.alive _ (Or.inr ⟨_, lentAs_of role (passing.lent_on known is_lent role)
          fun n other role_n same => passing.single fits n other role_n role same⟩)
  case cells =>
    intro x framed
    exact back.kept.cells x (frame_in fits framed)
  case sizes => exact back.kept.sizes
  case fixed =>
    intro x form lent s y i way fixed_i z inside
    obtain ⟨k, root, known, here, alive, is_lent, shape, soft⟩ := fits.guests x form lent
    rw [← here, ← shape] at way
    cases role : passed roots params k with
    | none =>
      obtain ⟨ty, known_y, _, top_y⟩ := fits.firm_tag known alive soft way
      rw [back.kept.cells y (part_in fits passing known_y known top_y.symm role)]
      exact inside
    | some param =>
      obtain ⟨root0, known0, _, same_shape, _⟩ := passing k param role
      rw [known] at known0
      cases known0
      rw [same_shape] at way
      exact back.kept.fixed _ _ (lentAs_of role (passing.lent_on known is_lent role)
        fun n other role_n same => passing.single fits n other role_n role same) s y i way
        fixed_i z inside
  case still =>
    intro s z pinned
    rcases pinned_on fits passing pinned with
      ⟨k, root, ty, found, role, known_z, top, _⟩ | lent_on
    · exact back.kept.cells z (part_in fits passing known_z found top.symm role)
    · exact back.kept.still s z lent_on

/-- The cells of what is passed only to be read are what they were when the callee comes
back. -/
theorem Quiet.cells (back : Back place tag m args roots params place1 tag1 c1 m1) {s : Shape}
    {x : Blk} (quiet : Quiet place tag m roots params s x) {u : Shape} {z : Blk}
    (under : Under m.cells s x u z) : m1.cells z = m.cells z := by
  rcases quiet with framed | pinned
  · exact back.kept.cells z (framed u z under)
  · exact back.kept.still u z (pinned.under under)

/-- What is under what is passed only to be read is the same when the callee comes back. -/
theorem Quiet.same (back : Back place tag m args roots params place1 tag1 c1 m1) {s : Shape}
    {x : Blk} (quiet : Quiet place tag m roots params s x) {u : Shape} {z : Blk} :
    Under m1.cells s x u z ↔ Under m.cells s x u z :=
  ⟨fun under => under.back fun _ _ above => quiet.cells back above,
    fun under => under.same fun _ _ above => quiet.cells back above⟩

/-- The block the callee gives back. -/
def prize (m1 : Machine) (out : Nat) : Blk :=
  match m1.reg out with
  | .ptr b => b
  | _ => (0, 0)

/-- What the test of the return says: what is given back is an alive root of the callee's
own, of the shape the signature says, whose looks look into parameters the signature names;
and every other alive root of the callee is lent. -/
theorem finished_parts {inner : Blk → Prop} {lent : Blk → Option Shape}
    {source : Nat → Option (Blk × Shape)} {gives : Option (Shape × List Nat)} {out : Nat}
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

theorem called_full {k : Nat} {after root : Root}
    (known : (c.called roots params).root k = some after) (was : c.root k = some root) :
    ∀ i ∈ after.full, i ∈ root.full ∧ handed roots params k = false := by
  dsimp only [Check.called] at known
  by_cases gone : given roots params k = true
  · rw [if_yes gone] at known
    cases known
  · rw [if_no gone, was] at known
    rw [← Option.some.inj known]
    intro i among
    have inside : i ∈ (if handed roots params k = true then [] else root.full) := among
    by_cases moved : handed roots params k = true
    · rw [if_yes moved] at inside
      cases inside
    · rw [if_no moved] at inside
      exact ⟨inside, by simpa using moved⟩

theorem called_known {k : Nat} {root : Root} (known : c.root k = some root)
    (kept : given roots params k = false) :
    ∃ after, (c.called roots params).root k = some after ∧ after.alive = root.alive ∧
      after.shape = root.shape ∧ after.lent = root.lent ∧ after.frozen = root.frozen := by
  refine ⟨
    { root with
      stale := root.stale || root.srcs.any (shaken roots params)
      empty := if handed roots params k then [] else root.empty
      full := if handed roots params k then [] else root.full }, ?_, rfl, rfl, rfl, rfl⟩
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
