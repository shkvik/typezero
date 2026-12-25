import Tz.Ledger.Args

/-!
The callee at its start, and what the caller may not touch after the callee is back.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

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
  {params : List Param} {args : List Nat} {whole roots : List (Option Nat)}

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

/-- The block of each parameter of the callee at its start. -/
def entryPlace (m : Machine) (args : List Nat) (params : List Param) (i : Nat) : Blk :=
  ((argOrigin m args params i).map Prod.fst).getD (0, 0)

/-- The callee at its start: the state its signature gives describes the machine, when its
roots are the blocks that are passed, and its frame is everything it may not change: what
is not passed, and what is passed only to be read. -/
theorem Fits.entered (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (fine : c.fine params args roots = true) :
    Fits (calleeFrame place tag m roots params) (lentAs place roots params)
      (argOrigin m args params) (entryPlace m args params)
      (entryTag (calleeFrame place tag m roots params) tag)
      (Check.entry params (c.present args))
      { m with reg := fun r => (args.map m.reg).getD r .null } := by
  unfold Check.fine at fine
  simp only [Bool.and_eq_true] at fine
  obtain ⟨⟨apart, away⟩, tested⟩ := fine
  have passing := passing_of fits found apart tested
  obtain ⟨same_roots, same_args, _⟩ := arguments_at found
  have facts : ∀ {i : Nat} {eroot : Root},
      (Check.entry params (c.present args)).root i = some eroot →
      ∃ param r, params[i]? = some param ∧ args[i]? = some r ∧
        eroot = arrived params (c.present args) param i ∧
        ((param.pass ≠ .read ∧ ∃ n root, roots[i]? = some (some n) ∧ c.root n = some root ∧
            root.alive = true ∧ root.shape = param.shape ∧ root.frozen = false ∧
            passed roots params n = some param ∧ m.reg r = .ptr (place n) ∧
            entryPlace m args params i = place n) ∨
          (param.pass = .read ∧ ∃ tops x, (c.sights params args)[i]? = some (some tops) ∧
            m.reg r = .ptr x ∧ entryPlace m args params i = x ∧ m.alive x = true ∧
            (∃ t ∈ tops, Within place tag c m.cells t param.shape x) ∧
            ((∀ t ∈ tops, c.Live t) ∧ Quiet place tag m roots params param.shape x) ∧
            (param.shape.hasLooks = true → ∀ t ∈ tops, c.clear t = true))) := by
    intro i eroot known
    obtain ⟨param, r, at_i, at_args, full, shape⟩ := entry_root known
    refine ⟨param, r, at_i, at_args, shape, ?_⟩
    obtain ⟨r', at_args', kinds⟩ := arg_cases found at_i
    rw [at_args] at at_args'
    cases at_args'
    rcases kinds with ⟨null, _⟩ | ⟨_, not_read, n, at_roots⟩ | ⟨_, read, _, tops, sight⟩
    · exact absurd null full
    · obtain ⟨r2, root, at_args2, known_n, alive, same_shape, _, soft, _, role, value, _⟩ :=
        arg_facts fits found apart at_i at_roots
      rw [at_args] at at_args2
      cases at_args2
      refine Or.inl ⟨not_read, n, root, at_roots, known_n, alive, same_shape, soft, role, value,
        ?_⟩
      simp [entryPlace, argOrigin_at at_i at_args value]
    · obtain ⟨x, value, alive_x, held, living, looks, node⟩ := arg_seen fits sight
      have at_sight : (c.sights params args)[i]? = some (some tops) := by
        rw [sights_at at_i at_args, sightOf_of full read sight]
      refine Or.inr ⟨read, tops, x, at_sight, value, ?_, alive_x, held, ⟨living, ?_⟩, looks⟩
      · simp [entryPlace, argOrigin_at at_i at_args value]
      · obtain ⟨t, among, within⟩ := held
        obtain ⟨root_t, found_t, alive_t⟩ := living t among
        rcases aside_at away at_i at_args (sightOf_of full read sight) t among with
          unpassed | pin
        · exact sight_quiet fits passing within found_t unpassed
        · -- The block was read through fixed parts only from a value that is lent on.
          obtain ⟨firm, still, ⟨s, seen⟩, lent, role, pass, differ⟩ := pinned_some pin
          have same_node : (tops, param.shape) = ([t], s) := by
            unfold Check.node at node
            rw [seen] at node
            dsimp only at node
            split at node
            · exact (Option.some.inj node).symm
            · cases node
          cases same_node
          obtain ⟨t', among', root', found', way⟩ :=
            fits.firms r [t] param.shape x firm (Or.inl seen) value living
          have here : t' = t := by simpa using among'
          subst here
          obtain ⟨root0, found0, _, same_shape, _⟩ := passing t' lent role
          rw [found'] at found0
          cases found0
          rw [same_shape] at way
          have not_own : lent.pass ≠ .own := by
            rw [pass]
            exact fun wrong => nomatch wrong
          rcases way.split with ⟨same, _⟩ | ⟨u, y, e, above, fixed, part, inside⟩
          · exact absurd same.symm differ
          · exact Or.inr ⟨still, place t', lent.shape, u, y, e,
              lentAs_of role not_own
                (fun n other role_n same => passing.single fits n other role_n role same),
              above, fixed, part, inside⟩
  have frozen_of : ∀ {param : Param} {i : Nat}, param.pass = .read →
      (arrived params (c.present args) param i).frozen = true := by
    intro param i read
    simp [arrived, read]
  have soft_of : ∀ {param : Param} {i : Nat}, param.pass ≠ .read →
      (arrived params (c.present args) param i).frozen = false := by
    intro param i not_read
    simp [arrived, not_read]
  -- A value that is passed to be changed or taken has a root of the callee for its top.
  have top_entry : ∀ {k : Nat} {param : Param}, passed roots params k = some param →
      ∃ i, (Check.entry params (c.present args)).root i =
          some (arrived params (c.present args) param i) ∧
        entryPlace m args params i = place k ∧ roots[i]? = some (some k) ∧
        params[i]? = some param := by
    intro k param role
    obtain ⟨i, at_roots, at_params⟩ := passed_some role
    obtain ⟨r, root, at_args, _, _, _, _, _, _, _, value, _, seen⟩ :=
      arg_facts fits found apart at_params at_roots
    refine ⟨i, entry_known at_params at_args (by rw [seen]; simp), ?_, at_roots, at_params⟩
    simp [entryPlace, argOrigin_at at_params at_args value]
  -- A part of the value of a root that is passed whole is a part of the value of the root
  -- of the callee for its parameter.
  have whole_in : ∀ {e s0 : Nat} {u : Shape} {z : Blk},
      (c.wholes args)[e]? = some (some s0) → Within place tag c m.cells s0 u z →
      (arrivedAt params (c.present args) e).isSome = true ∧
        Within (entryPlace m args params) (entryTag (calleeFrame place tag m roots params) tag)
          (Check.entry params (c.present args)) m.cells e u z := by
    intro e s0 u z at_e within
    obtain ⟨param, r, root0, at_params, at_args, seen, found0, alive0, shape0, value, kinds⟩ :=
      whole_facts fits found apart at_e
    have full : c.seen r ≠ .null := by
      rw [seen]
      simp
    have at_place : entryPlace m args params e = place s0 := by
      simp [entryPlace, argOrigin_at at_params at_args value]
    refine ⟨arrived_iff.mpr ⟨_, r, at_params, at_args, full⟩, ?_⟩
    rcases kinds with ⟨_, soft, role⟩ | read
    · obtain ⟨ty, known_y, shape_y, top⟩ := within.soft found0 soft
      refine Or.inl ⟨ty, entryTag_some.mpr ⟨part_out known_y top.symm role, known_y⟩, shape_y,
        ?_⟩
      rw [at_place]
      exact top
    · refine Or.inr ⟨arrived params (c.present args) param e,
        entry_known at_params at_args full, frozen_of read, ?_⟩
      show Under m.cells param.shape (entryPlace m args params e) u z
      rw [at_place, ← shape0]
      exact fits.within_reach within found0
  have whole_live : ∀ {e s0 : Nat}, (c.wholes args)[e]? = some (some s0) → c.Live s0 := by
    intro e s0 at_e
    obtain ⟨_, _, root0, _, _, _, found0, alive0, _⟩ := whole_facts fits found apart at_e
    exact ⟨root0, found0, alive0⟩
  constructor
  case unseen =>
    intro n far
    have far_params : params.length ≤ n := far
    simp [Check.entry, arrivedAt, List.getElem?_eq_none far_params]
  case fresh => exact fits.fresh
  case far => exact fits.far
  case low =>
    intro i eroot known
    obtain ⟨param, r, _, _, _, kinds⟩ := facts known
    rcases kinds with ⟨_, n, root, _, known_n, _, _, _, _, _, at_place⟩ |
      ⟨_, tops, x, _, _, at_place, alive_x, _⟩
    · rw [at_place]
      exact fits.low n root known_n
    · rw [at_place]
      exact fits.alive_low alive_x
  case twin =>
    intro i j ri rj known_i known_j soft_i soft_j same
    obtain ⟨param_i, _, _, _, shape_i, kinds_i⟩ := facts known_i
    obtain ⟨param_j, _, _, _, shape_j, kinds_j⟩ := facts known_j
    rcases kinds_i with ⟨_, n, root_n, at_i, known_n, _, _, soft_n, _, _, place_i⟩ | ⟨read, _⟩
    · rcases kinds_j with ⟨_, k, root_k, at_j, known_k, _, _, _, _, _, place_j⟩ | ⟨read, _⟩
      · rw [place_i, place_j] at same
        have equal := fits.one n k root_n root_k known_n known_k same soft_n
        rw [equal] at at_i
        exact distinct_at apart i j k at_i at_j
      · rw [shape_j, frozen_of read] at soft_j
        cases soft_j
    · rw [shape_i, frozen_of read] at soft_i
      cases soft_i
  case regs =>
    intro r
    dsimp only [Check.entry]
    cases here : arrivedAt params (c.present args) r with
    | some param =>
      rw [if_yes (by simp)]
      obtain ⟨a, at_r, at_args, full⟩ := arrived_some here
      have inside : r < params.length := (List.getElem?_eq_some_iff.mp at_r).1
      refine ⟨inside, ?_⟩
      obtain ⟨param', a', at_r', at_args', _, kinds⟩ := facts (entry_known at_r at_args full)
      rw [at_args] at at_args'
      cases at_args'
      rcases kinds with ⟨_, n, root, _, _, _, _, _, _, value, at_place⟩ |
        ⟨_, tops, x, _, value, at_place, _⟩
      · simp [List.getD, at_args, value, at_place]
      · simp [List.getD, at_args, value, at_place]
    | none =>
      rw [if_no (by simp)]
      show (args.map m.reg).getD r Val.null = Val.null
      by_cases inside : r < params.length
      · have at_r : params[r]? = some params[r] := List.getElem?_eq_getElem inside
        obtain ⟨a, at_args, _⟩ := arg_cases found at_r
        have null : c.seen a = .null := by
          apply Classical.byContradiction
          intro full
          rw [arrived_of at_r at_args full] at here
          cases here
        have agree := fits.regs a
        rw [null] at agree
        have value : m.reg a = .null := agree
        simp [List.getD, at_args, value]
      · have far : args.length ≤ r := by omega
        simp [List.getD, List.getElem?_eq_none far]
  case alive =>
    intro i eroot known
    obtain ⟨param, r, _, _, shape, kinds⟩ := facts known
    rw [shape]
    show m.alive (entryPlace m args params i) = true
    rcases kinds with ⟨_, n, root, _, known_n, alive, _, _, _, _, at_place⟩ |
      ⟨_, tops, x, _, _, at_place, alive_x, _⟩
    · rw [at_place, fits.alive n root known_n, alive]
    · rw [at_place]
      exact alive_x
  case roots =>
    intro i eroot known alive soft
    obtain ⟨param, r, _, _, shape, kinds⟩ := facts known
    rcases kinds with ⟨_, n, root, _, known_n, alive_n, same_shape, soft_n, role, _, at_place⟩ |
      ⟨read, _⟩
    · have top_tag := fits.roots n root known_n alive_n soft_n
      rw [at_place, shape]
      refine entryTag_some.mpr ⟨part_out top_tag rfl role, ?_⟩
      rw [top_tag, same_shape]
      rfl
    · rw [shape, frozen_of read] at soft
      cases soft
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
    obtain ⟨param, _, _, _, _, shape⟩ := entry_root known
    rw [shape] at among
    have there := (List.mem_filter.mp among).2
    obtain ⟨other, _, at_s, _⟩ := arrived_iff.mp there
    exact (List.getElem?_eq_some_iff.mp at_s).1
  case looks =>
    intro x t i s e eroot known look found_e here sound y inside
    obtain ⟨out, was⟩ := entryTag_some.mp known
    obtain ⟨param, r, at_e, _, shape, kinds⟩ := facts found_e
    obtain ⟨k0, param0, role0, top0⟩ := passed_of_out fits was out
    obtain ⟨k, root_k, found_k, alive_k, there, under⟩ := fits.tag_under t.level was rfl
    have soft_k := fits.top_soft was found_k there
    rcases kinds with ⟨_, n, root, _, known_n, alive_n, same_shape, soft_n, role, _, at_place⟩ |
      ⟨read, tops, x0, _, _, at_place, _, ⟨t1, among1, within1⟩, seeing, _⟩
    · have here_n : place n = t.top := by
        rw [← at_place]
        exact here
      have same := fits.one n k root root_k known_n found_k (here_n.trans there.symm) soft_n
      subst same
      rw [known_n] at found_k
      cases found_k
      have has : param.shape.hasLooks = true := by
        rw [← same_shape]
        exact under.has_looks (Shape.part_look_has look)
      obtain ⟨root0, known0, _, _, _, _, _, view⟩ := passing n param role
      rw [known_n] at known0
      cases known0
      obtain ⟨_, sound_root, sources⟩ := view has
      have source_alive : ∀ s0 ∈ root_k.srcs, c.Live s0 := by
        intro s0 among
        obtain ⟨j, _, at_j⟩ := sources s0 among
        exact whole_live at_j
      obtain ⟨s0, among0, within0⟩ :=
        fits.looks x t i s n root_k was look known_n here_n sound_root y inside source_alive
      obtain ⟨j, at_into, at_j⟩ := sources s0 among0
      obtain ⟨there_j, held⟩ := whole_in at_j within0
      intro _
      refine ⟨j, ?_, held⟩
      rw [shape]
      exact List.mem_filter.mpr ⟨at_into, there_j⟩
    · -- The block of a parameter that is only read is of the frame of the callee, and the
      -- top of a value the callee may change is not.
      exfalso
      have here_x : x0 = t.top := by
        rw [← at_place]
        exact here
      have top_tag := fits.roots k root_k found_k alive_k soft_k
      obtain ⟨root_0, found_0, _⟩ := passing k0 param0 role0
      have same := fits.one k k0 root_k root_0 found_k found_0 (there.trans top0) soft_k
      subst same
      rcases seeing.2 with framed | pinned
      · have at_top := framed _ _ .self
        rw [here_x, ← there] at at_top
        exact part_out top_tag rfl role0 at_top
      · obtain ⟨ty, _, _, known_y, _, deep, _⟩ := lent_pin_tag fits passing pinned
        rw [here_x, ← there, top_tag] at known_y
        cases known_y
        exact deep rfl
  case sized =>
    intro x t known
    exact fits.sized x t (entryTag_some.mp known).2
  case choice =>
    intro x t known
    exact fits.choice x t (entryTag_some.mp known).2
  case choices =>
    intro i eroot u y known frozen under
    obtain ⟨param, r, _, _, shape, kinds⟩ := facts known
    rcases kinds with ⟨not_read, _⟩ |
      ⟨read, tops, x, _, _, at_place, _, ⟨t0, among0, within0⟩, _⟩
    · rw [shape, soft_of not_read] at frozen
      cases frozen
    · rw [shape] at under
      have under0 : Under m.cells param.shape x u y := by
        rw [← at_place]
        exact under
      exact fits.within_chosen (fits.within_under within0 under0)
  case empties =>
    intro i eroot known alive _ e among
    obtain ⟨param, r, at_i, _, shape, kinds⟩ := facts known
    rw [shape] at among
    by_cases new : (param.fresh && param.pass != .read) = true
    case neg =>
      simp only [arrived, if_no new] at among
      cases among
    simp only [arrived, if_yes new, List.mem_range] at among
    simp only [Bool.and_eq_true, bne_iff_ne, ne_eq] at new
    rcases kinds with
      ⟨_, n, root, at_roots, known_n, alive_n, _, soft_n, _, _, at_place⟩ | ⟨read, _⟩
    · obtain ⟨root', known', empty⟩ := arg_hollow found at_i at_roots new.1
      rw [known_n] at known'
      cases known'
      show m.cells (entryPlace m args params i) e = []
      rw [at_place]
      exact fits.empties n root known_n alive_n soft_n e (empty e among)
    · exact absurd read new.2
  case outside =>
    intro x framed
    exact framed.1
  case lents =>
    intro i eroot known lent soft
    obtain ⟨param, r, _, _, shape, kinds⟩ := facts known
    rcases kinds with ⟨_, n, root, _, known_n, _, _, _, role, _, at_place⟩ | ⟨read, _⟩
    · rw [shape] at lent
      have not_own : param.pass ≠ .own := by
        intro own
        have wrong : (param.pass != .own) = true := lent
        rw [own] at wrong
        simp at wrong
      rw [at_place]
      exact ⟨_, lentAs_of role not_own
        fun k other role_k same => passing.single fits k other role_k role same⟩
    · rw [shape, frozen_of read] at soft
      cases soft
  case guests =>
    intro x form lent
    obtain ⟨k, param, role, here, not_own, shape⟩ := lentAs_some lent
    obtain ⟨i, known_i, same, _, _⟩ := top_entry role
    obtain ⟨_, _, _, _, _, _, not_read, _⟩ := passing k param role
    cases shape
    refine ⟨i, _, known_i, ?_, rfl, ?_, rfl, soft_of not_read⟩
    · rw [same]
      exact here.symm
    · simp [arrived, not_own]
  case named =>
    intro i eroot j known role
    obtain ⟨param, r, at_i, at_args, shape, kinds⟩ := facts known
    rw [shape] at role
    have same : i = j := Option.some.inj role
    subst same
    rw [shape]
    rcases kinds with ⟨_, n, root, _, _, _, _, _, _, value, at_place⟩ |
      ⟨_, tops, x, _, value, at_place, _⟩
    · rw [at_place]
      exact argOrigin_at at_i at_args value
    · rw [at_place]
      exact argOrigin_at at_i at_args value
  case views =>
    intro i eroot known frozen
    obtain ⟨param, r, _, _, shape, kinds⟩ := facts known
    rcases kinds with ⟨not_read, _⟩ |
      ⟨read, tops, x, _, _, at_place, _, ⟨t0, among0, within0⟩, seeing, _⟩
    · rw [shape, soft_of not_read] at frozen
      cases frozen
    · rw [shape]
      refine ⟨by simp [arrived, read], ?_⟩
      rcases seeing.2 with framed | pinned
      · refine Or.inl fun u y under => ?_
        have under0 : Under m.cells param.shape x u y := by
          rw [← at_place]
          exact under
        have held := fits.within_under within0 under0
        obtain ⟨alive_y, room⟩ := fits.within_alive held
        exact ⟨framed u y under0, alive_y, room⟩
      · refine Or.inr ?_
        show Pinned (lentAs place roots params) m.cells param.shape
          (entryPlace m args params i)
        rw [at_place]
        exact pinned
  case gazes =>
    intro i eroot u y e s known frozen sound under look z inside
    obtain ⟨param, r, at_i, _, shape, kinds⟩ := facts known
    rcases kinds with ⟨not_read, _⟩ |
      ⟨read, tops, x, at_sight, _, at_place, _, ⟨t0, among0, within0⟩, seeing, clear⟩
    · rw [shape, soft_of not_read] at frozen
      cases frozen
    · rw [shape] at under ⊢
      have under0 : Under m.cells param.shape x u y := by
        rw [← at_place]
        exact under
      have has : param.shape.hasLooks = true := under0.has_looks (Shape.part_look_has look)
      obtain ⟨root0, found0, _, sound0, sources_live⟩ := clear_some (clear has t0 among0)
      have held := fits.within_under within0 under0
      obtain ⟨s0, among_s, within_s⟩ :=
        fits.within_look held found0 sound0 look z inside sources_live
      obtain ⟨root0', found0', sources⟩ := sourcedBy_some
        ((sourced_at same_roots (sights_length same_args) tested i param at_i has).2 tops
          at_sight t0 among0)
      rw [found0] at found0'
      cases found0'
      obtain ⟨j, at_into, at_j⟩ := sources s0 among_s
      obtain ⟨there_j, held_j⟩ := whole_in at_j within_s
      intro _
      exact ⟨j, List.mem_filter.mpr ⟨at_into, there_j⟩, held_j⟩
  case firms =>
    intro r tops s x firm
    simp [Check.entry] at firm
  case notes =>
    exact {
      low_way := fun _ _ _ found => nomatch found
      low_came := fun _ _ _ found => nomatch found
      ways := fun _ _ _ _ _ found => nomatch found
      cames := fun _ _ _ _ found => nomatch found
      fulls := fun i eroot j known _ inside => by
        obtain ⟨param, r, _, _, is, _⟩ := facts known
        rw [is] at inside
        cases inside }

variable {place1 : Nat → Blk} {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

end Tz.Ledger
