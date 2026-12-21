import Tz.Ledger.Args

/-!
The callee at its start, and what the caller may not touch after the callee is back.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

open Check

open Classical in
/-- The parts of values the callee knows at its start: what is not of its frame. -/
noncomputable def entryTag (inner : Blk → Prop) (tag : Blk → Option Tag) (x : Blk) :
    Option Tag :=
  if inner x then none else tag x

open Classical in
theorem entryTag_some {inner : Blk → Prop} {tag : Blk → Option Tag} {x : Blk} {t : Tag} :
    entryTag inner tag x = some t ↔ ¬inner x ∧ tag x = some t := by
  unfold entryTag
  by_cases framed : inner x
  · rw [if_yes framed]
    constructor
    · intro wrong
      cases wrong
    · intro both
      exact absurd framed both.1
  · rw [if_no framed]
    exact ⟨fun known => ⟨framed, known⟩, fun both => both.2⟩

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {params : List Param} {args : List Nat} {roots : List (Option Nat)}

/-- A part of a value that is not in the frame of the callee is a part of a value that is
passed. -/
theorem passed_of_out (fits : Fits frame guest origin place tag c m) {x : Blk} {t : Tag}
    (known : tag x = some t) (out : ¬calleeFrame place tag m roots params x) :
    ∃ k param, passed roots params k = some param ∧ t.top = place k := by
  apply Classical.byContradiction
  intro absent
  apply out
  refine ⟨fits.tag_low known, ?_⟩
  intro t' known' k param role same
  rw [known] at known'
  cases known'
  exact absent ⟨k, param, role, same⟩

/-- The callee at its start: the state its signature gives describes the machine, when its
roots are the blocks that are passed and its frame is everything else. -/
theorem Fits.entered (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    (tested : c.sourced roots roots params = true) :
    Fits (calleeFrame place tag m roots params) (lentAs place roots params)
      (fun i => (roots.getD i none).map place) (fun i => place ((roots.getD i none).getD 0))
      (entryTag (calleeFrame place tag m roots params) tag)
      (Check.entry params (roots.map Option.isSome))
      { m with reg := fun r => (args.map m.reg).getD r .null } := by
  have passing := passing_of fits found apart tested
  obtain ⟨_, same_args, _⟩ := arguments_at found
  have facts : ∀ {i : Nat} {eroot : Root},
      (Check.entry params (roots.map Option.isSome)).root i = some eroot →
      ∃ param n r root, params[i]? = some param ∧
        eroot = arrived params (roots.map Option.isSome) param i ∧
        (roots.getD i none).getD 0 = n ∧ roots[i]? = some (some n) ∧ args[i]? = some r ∧
        c.root n = some root ∧ root.alive = true ∧ root.shape = param.shape ∧
        passed roots params n = some param ∧ m.reg r = .ptr (place n) := by
    intro i eroot known
    obtain ⟨param, n, at_i, at_roots, shape⟩ := entry_root known
    obtain ⟨r, root, at_args, known_n, alive, same_shape, _, _, _, role, value⟩ :=
      arg_facts fits found apart at_i at_roots
    exact ⟨param, n, r, root, at_i, shape, getD_at at_roots, at_roots, at_args, known_n, alive,
      same_shape, role, value⟩
  -- A value that is passed has a root of the callee for its top.
  have top_entry : ∀ {k : Nat} {param : Param}, passed roots params k = some param →
      ∃ i, (Check.entry params (roots.map Option.isSome)).root i =
          some (arrived params (roots.map Option.isSome) param i) ∧
        place ((roots.getD i none).getD 0) = place k ∧ roots[i]? = some (some k) ∧
        params[i]? = some param := by
    intro k param role
    obtain ⟨i, at_roots, at_params⟩ := passed_some role
    exact ⟨i, entry_known at_params at_roots, by rw [getD_at at_roots], at_roots, at_params⟩
  constructor
  case unseen =>
    intro n far
    have far_params : params.length ≤ n := far
    simp [Check.entry, arrivedAt, List.getElem?_eq_none far_params]
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro i eroot known
    obtain ⟨_, n, _, root, _, _, at_place, _, _, known_n, _⟩ := facts known
    try dsimp only
    rw [at_place]
    exact fits.low n root known_n
  case one =>
    intro i j ri rj known_i known_j same
    obtain ⟨_, n, _, root_n, _, _, place_i, at_i, _, known_n, _⟩ := facts known_i
    obtain ⟨_, k, _, root_k, _, _, place_j, at_j, _, known_k, _⟩ := facts known_j
    try dsimp only at same
    rw [place_i, place_j] at same
    have equal := fits.one n k root_n root_k known_n known_k same
    rw [equal] at at_i
    exact distinct_at apart i j k at_i at_j
  case regs =>
    intro r
    dsimp only [Check.entry]
    cases here : arrivedAt params (roots.map Option.isSome) r with
    | some param =>
      rw [if_yes (by simp)]
      have known : (Check.entry params (roots.map Option.isSome)).root r =
          some (arrived params (roots.map Option.isSome) param r) := by
        dsimp only [Check.entry]
        rw [here]
        rfl
      obtain ⟨_, n, a, root, _, _, at_place, at_roots, at_args, _, _, _, _, value⟩ :=
        facts known
      have inside : r < params.length := by
        obtain ⟨same_roots, _, _⟩ := arguments_at found
        have low := (List.getElem?_eq_some_iff.mp at_roots).1
        omega
      refine ⟨inside, ?_⟩
      simp [List.getD, at_args, at_roots, value]
    | none =>
      rw [if_no (by simp)]
      show (args.map m.reg).getD r Val.null = Val.null
      by_cases inside : r < params.length
      · have at_r : params[r]? = some params[r] := List.getElem?_eq_getElem inside
        obtain ⟨_, _, each⟩ := arguments_at found
        obtain ⟨slot, a, at_slot, at_args, one⟩ := each r params[r] at_r
        cases slot with
        | none =>
          obtain ⟨b, at_b, value⟩ := arg_absent fits found at_r at_slot
          simp [List.getD, at_b, value]
        | some n =>
          have wrong : arrivedAt params (roots.map Option.isSome) r = some params[r] := by
            simp [arrivedAt, at_r, at_slot]
          rw [here] at wrong
          cases wrong
      · have far : args.length ≤ r := by omega
        simp [List.getD, List.getElem?_eq_none far]
  case alive =>
    intro i eroot known
    obtain ⟨_, n, _, root, _, shape, at_place, _, _, known_n, alive, _⟩ := facts known
    try dsimp only
    rw [at_place, fits.alive n root known_n, alive, shape]
    rfl
  case roots =>
    intro i eroot known alive
    obtain ⟨param, n, _, root, _, shape, at_place, _, _, known_n, alive_n, same_shape, role, _⟩ :=
      facts known
    have top_tag := fits.roots n root known_n alive_n
    try dsimp only
    rw [at_place, shape]
    refine entryTag_some.mpr ⟨part_out top_tag rfl role, ?_⟩
    rw [top_tag, same_shape]
    rfl
  case tops =>
    intro x t known
    obtain ⟨out, was⟩ := entryTag_some.mp known
    obtain ⟨alive, _, at_top, _⟩ := fits.tops x t was
    obtain ⟨k, param, role, top⟩ := passed_of_out fits was out
    obtain ⟨i, known_i, same, _⟩ := top_entry role
    exact ⟨alive, out, at_top, i, ⟨_, known_i, rfl⟩, same.trans top.symm⟩
  case down =>
    intro x t i s known own
    obtain ⟨out, was⟩ := entryTag_some.mp known
    obtain ⟨nodup, kids⟩ := fits.down x t i s was own
    refine ⟨nodup, fun y inside => ?_⟩
    obtain ⟨k, param, role, top⟩ := passed_of_out fits was out
    exact entryTag_some.mpr ⟨part_out (kids y inside) top.symm role, kids y inside⟩
  case sole =>
    intro x x' t t' i i' s s' y known known' own own' inside inside'
    exact fits.sole x x' t t' i i' s s' y (entryTag_some.mp known).2 (entryTag_some.mp known').2
      own own' inside inside'
  case up =>
    intro y t known deep
    obtain ⟨out, was⟩ := entryTag_some.mp known
    obtain ⟨x, tx, i, known_x, top, level, own, inside⟩ := fits.up y t was deep
    obtain ⟨k, param, role, top_y⟩ := passed_of_out fits was out
    exact ⟨x, tx, i, entryTag_some.mpr ⟨part_out known_x (top.trans top_y).symm role, known_x⟩,
      top, level, own, inside⟩
  case owned =>
    intro x alive unframed
    have alive_x : m.alive x = true := alive
    have not_outer : ¬frame x := fun framed => unframed (frame_in fits framed)
    obtain ⟨t, known⟩ := fits.owned x alive_x not_outer
    exact ⟨t, entryTag_some.mpr ⟨unframed, known⟩⟩
  case srcs =>
    intro i eroot known s among
    obtain ⟨param, _, _, _, shape⟩ := entry_root known
    rw [shape] at among
    have there := (List.mem_filter.mp among).2
    obtain ⟨other, _, at_s, _⟩ := arrived_iff.mp there
    exact (List.getElem?_eq_some_iff.mp at_s).1
  case looks =>
    intro x t i s e eroot known look found_e here sound y inside
    obtain ⟨out, was⟩ := entryTag_some.mp known
    obtain ⟨param, n, _, root, at_e, shape, at_place, at_roots, _, known_n, alive_n, same_shape,
      role, _⟩ := facts found_e
    try dsimp only at here
    rw [at_place] at here
    obtain ⟨k, root_k, found_k, _, there, under⟩ := fits.tag_under t.level was rfl
    have same := fits.one k n root_k root found_k known_n (there.trans here.symm)
    subst same
    rw [known_n] at found_k
    cases found_k
    have has : param.shape.hasLooks = true := by
      rw [← same_shape]
      exact under.has_looks (Shape.part_look_has look)
    obtain ⟨root0, known0, _, _, _, _, view⟩ := passing k param role
    rw [known_n] at known0
    cases known0
    obtain ⟨_, sound_root, sources⟩ := view has
    have source_alive : ∀ s0 ∈ root.srcs, c.Live s0 := by
      intro s0 among
      obtain ⟨j, _, at_j⟩ := sources s0 among
      obtain ⟨same_roots, _, _⟩ := arguments_at found
      have inside_j : j < params.length := by
        have low := (List.getElem?_eq_some_iff.mp at_j).1
        omega
      obtain ⟨_, root_s, _, known_s, alive_s, _⟩ := arg_facts fits found apart
        (List.getElem?_eq_getElem inside_j) at_j
      exact ⟨root_s, known_s, alive_s⟩
    obtain ⟨ty, known_y, shape_y, s0, among0, top0⟩ :=
      fits.looks x t i s k root was look known_n here sound_root y inside source_alive
    obtain ⟨j, at_into, at_j⟩ := sources s0 among0
    obtain ⟨same_roots, _, _⟩ := arguments_at found
    have inside_j : j < params.length := by
      have low := (List.getElem?_eq_some_iff.mp at_j).1
      omega
    have at_params : params[j]? = some params[j] := List.getElem?_eq_getElem inside_j
    have role_j := passed_at apart at_j at_params
    intro _
    refine ⟨ty, entryTag_some.mpr ⟨part_out known_y top0.symm role_j, known_y⟩, shape_y, j, ?_,
      ?_⟩
    · rw [shape]
      exact List.mem_filter.mpr ⟨at_into, arrived_iff.mpr ⟨_, s0, at_params, at_j⟩⟩
    · try dsimp only
      rw [getD_at at_j]
      exact top0
  case sized =>
    intro x t known
    exact fits.sized x t (entryTag_some.mp known).2
  case empties =>
    intro i eroot known alive e among
    obtain ⟨param, _, _, _, shape⟩ := entry_root known
    rw [shape] at among
    cases among
  case outside =>
    intro x framed
    exact framed.1
  case lents =>
    intro i eroot known lent
    obtain ⟨param, n, _, _, _, shape, at_place, _, _, _, _, _, role, _⟩ := facts known
    rw [shape] at lent
    have not_own : param.pass ≠ .own := by
      intro own
      have wrong : (param.pass != .own) = true := lent
      rw [own] at wrong
      simp at wrong
    try dsimp only
    rw [at_place]
    exact ⟨_, lentAs_of role not_own
      fun k other role_k same => passing.single fits k other role_k role same⟩
  case guests =>
    intro x form frozen lent
    obtain ⟨k, param, role, here, not_own, shape⟩ := lentAs_some lent
    obtain ⟨i, at_roots, at_params⟩ := passed_some role
    cases shape
    refine ⟨i, _, entry_known at_params at_roots, ?_, rfl, ?_, rfl, rfl⟩
    · try dsimp only
      rw [getD_at at_roots]
      exact here.symm
    · simp [arrived, not_own]
  case named =>
    intro i eroot j known role
    obtain ⟨param, n, _, at_roots, shape⟩ := entry_root known
    rw [shape] at role
    have same : i = j := Option.some.inj role
    subst same
    try dsimp only
    rw [getD_some at_roots]
    rfl

variable {place1 : Nat → Blk} {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

/-- What the caller may not touch, the callee did not touch. -/
theorem Back.outer (fits : Fits frame guest origin place tag c m)
    (passing : Passing c roots params)
    (back : Back place tag m roots params place1 tag1 c1 m1) : Kept frame guest m m1 := by
  have lent_role : ∀ {k : Nat} {root : Root} {param : Param}, c.root k = some root →
      root.lent = true → passed roots params k = some param → param.pass ≠ .own := by
    intro k root param known is_lent role own
    obtain ⟨root0, known0, _, _, mine, _⟩ := passing k param role
    rw [known] at known0
    cases known0
    rw [mine own] at is_lent
    cases is_lent
  constructor
  case next => exact back.kept.next
  case alive =>
    intro x quiet
    rcases quiet with framed | ⟨⟨shape, frozen⟩, lent⟩
    · exact back.kept.alive x (Or.inl (frame_in fits framed))
    · obtain ⟨k, root, known, here, alive, is_lent, _⟩ := fits.guests x shape frozen lent
      rw [← here]
      cases role : passed roots params k with
      | none =>
        exact back.kept.alive _ (Or.inl (part_in fits passing (fits.roots k root known alive)
          known rfl role))
      | some param =>
        exact back.kept.alive _ (Or.inr ⟨_, lentAs_of role (lent_role known is_lent role)
          fun n other role_n same => passing.single fits n other role_n role same⟩)
  case cells =>
    intro x framed
    exact back.kept.cells x (frame_in fits framed)
  case sizes => exact back.kept.sizes
  case still =>
    intro g s lent t y under
    obtain ⟨k, root, ty, known, here, alive, is_lent, is_frozen, known_y, top⟩ :=
      fits.guest_under lent under
    obtain ⟨_, root', found', there, _, _, shape', _⟩ := fits.guests g s true lent
    have same := fits.one k _ root root' known found' (here.trans there.symm)
    subst same
    rw [known] at found'
    cases found'
    cases role : passed roots params k with
    | none =>
      have framed := part_in fits passing known_y known (here.trans top.symm) role
      exact ⟨back.kept.cells y framed, back.kept.alive y (Or.inl framed)⟩
    | some param =>
      have not_own := lent_role known is_lent role
      have lent_as := lentAs_of (place := place) role not_own
        fun n other role_n same => passing.single fits n other role_n role same
      obtain ⟨root0, known0, _, shape0, _, soft, _⟩ := passing k param role
      rw [known] at known0
      cases known0
      cases pass : param.pass with
      | own => exact absurd pass not_own
      | lent =>
        rw [soft pass] at is_frozen
        cases is_frozen
      | read =>
        rw [pass] at lent_as
        rw [← here, ← shape', shape0] at under
        exact back.kept.still (place k) param.shape lent_as t y under

end Tz.Ledger
