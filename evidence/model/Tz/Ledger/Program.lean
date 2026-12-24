import Tz.Ledger.Enters
import Tz.Ledger.Wide

/-!
The whole program. Every function is judged alone, against its signature; a call is judged
by the signature of the callee. The claim: when every function passes, the program makes no
memory error and leaves no block alive, however deep its calls go.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

open Check

/-- Writing into a register the value it holds changes nothing. -/
theorem set_same (machine : Machine) (old : Nat → Val) (into : Nat) (value : Val) :
    ({ machine with reg := fun x => if x = into then value else old x } : Machine).set into value =
      { machine with reg := fun x => if x = into then value else old x } := by
  unfold Machine.set
  congr 1
  funext x
  by_cases here : x = into <;> simp [here]

section Results

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
  {params : List Param} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
  {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}

/-- What the test of a call says, part by part. -/
theorem fine_parts (fine : c.fine params args roots = true) :
    distinct roots = true ∧ c.aside roots params params args = true ∧
      c.sourced (c.wholes args) roots (c.sights params args) params = true := by
  unfold Check.fine at fine
  simp only [Bool.and_eq_true] at fine
  exact ⟨fine.1.1, fine.1.2, fine.2⟩

/-- The roots an argument that is only read is inside are alive. -/
theorem seeing_of (fits : Fits frame guest origin place tag c m) :
    ∀ (e : Nat) (tops : List Nat), (c.sights params args)[e]? = some (some tops) →
      ∀ t ∈ tops, c.Live t := by
  intro e tops at_e t among
  obtain ⟨param, r, _, _, sight_of⟩ := sights_some at_e
  obtain ⟨_, _, sight⟩ := sightOf_some sight_of
  obtain ⟨_, _, _, _, living, _⟩ := arg_seen fits sight
  exact living t among

/-- Roots none of which is among those passed to be changed or taken. -/
theorem unpassed_at {tops : List Nat} (free : unpassed roots tops = true) :
    ∀ t ∈ tops, passed roots params t = none := by
  intro t among
  unfold Check.unpassed at free
  have one : (!roots.contains (some t)) = true := List.all_eq_true.mp free t among
  cases role : passed roots params t with
  | none => rfl
  | some param =>
    obtain ⟨i, at_roots, _⟩ := passed_some role
    have inside : some t ∈ roots := List.mem_of_getElem? at_roots
    simp [inside] at one

/-- The block of a parameter that is only read is inside the value of one of the roots the
check noted for it. -/
theorem viewed_of (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) :
    ∀ (e : Nat) (g : Blk) (s : Shape), argOrigin m args params e = some (g, s) →
      roots.getD e none = none →
      ∃ tops, (c.sights params args)[e]? = some (some tops) ∧
        ∃ t ∈ tops, Within place tag c m.cells t s g := by
  intro e g s origin_is slot
  obtain ⟨r, param, at_args, at_params, value, shape⟩ := argOrigin_some origin_is
  obtain ⟨r', at_args', kinds⟩ := arg_cases found at_params
  rw [at_args] at at_args'
  cases at_args'
  rcases kinds with ⟨null, _⟩ | ⟨_, _, n, at_roots⟩ | ⟨full, read, _, tops, sight⟩
  · have agree := fits.regs r
    rw [null] at agree
    have hollow : m.reg r = .null := agree
    rw [hollow] at value
    cases value
  · rw [getD_some at_roots] at slot
    cases slot
  · obtain ⟨x, value_x, _, held, _⟩ := arg_seen fits sight
    rw [value] at value_x
    cases value_x
    refine ⟨tops, ?_, ?_⟩
    · rw [sights_at at_params at_args, sightOf_of full read sight]
    · rw [shape]
      exact held

/-- The call leaves what the check says of a register that is passed only to be read. -/
theorem called_seen {r : Nat} {param : Param} {tops : List Nat}
    (sight : c.sight param r = some tops)
    (unpassed : ∀ t ∈ tops, passed roots params t = none) :
    (c.called roots params).seen r = c.seen r := by
  obtain ⟨node, _⟩ := sight_some sight
  dsimp only [Check.called]
  unfold Check.node at node
  cases seen : c.seen r with
  | root k =>
    rw [seen] at node
    dsimp only at node
    have among : k ∈ tops := by
      cases known : c.root k with
      | none => simp [known] at node
      | some root =>
        rw [known] at node
        dsimp only at node
        by_cases alive : root.alive = true
        · rw [if_yes alive] at node
          simp only [Option.some.injEq, Prod.mk.injEq] at node
          rw [← node.1]
          simp
        · rw [if_no alive] at node
          cases node
    dsimp only
    rw [if_no (by rw [(calm_of_none (unpassed k among)).1]; exact Bool.false_ne_true)]
  | item names s =>
    rw [seen] at node
    dsimp only at node
    by_cases all : names.all c.live = true
    · rw [if_yes all] at node
      simp only [Option.some.injEq, Prod.mk.injEq] at node
      dsimp only
      have still : ¬(names.any (given roots params) ||
          (names.any (shaken roots params) && !c.firm r)) = true := by
        intro moved
        simp only [Bool.or_eq_true, Bool.and_eq_true] at moved
        rcases moved with gone | ⟨shook, _⟩
        · obtain ⟨t, among, value⟩ := List.any_eq_true.mp gone
          rw [(calm_of_none (unpassed t (node.1 ▸ among))).1] at value
          cases value
        · obtain ⟨t, among, value⟩ := List.any_eq_true.mp shook
          rw [(calm_of_none (unpassed t (node.1 ▸ among))).2] at value
          cases value
      rw [if_no still]
    · rw [if_no all] at node
      cases node
  | null => rfl
  | plain => rfl
  | loose names s =>
    rw [seen] at node
    simp at node
  | gone => rfl

theorem isParam_some {j i : Nat} (role : c1.isParam j i = true) :
    ∃ root, c1.root j = some root ∧ root.param = some i := by
  unfold Check.isParam at role
  cases known : c1.root j with
  | none => simp [known] at role
  | some root => exact ⟨root, rfl, by simpa [known] using role⟩

theorem lookAt_some {sights : List (Option (List Nat))} {i : Nat} {said : Seen}
    (found : c.lookAt roots sights args i = some said) :
    (∃ n, roots[i]? = some (some n) ∧ said = .root n) ∨
      (roots.getD i none = none ∧
        ∃ tops r, sights[i]? = some (some tops) ∧ args[i]? = some r ∧
          unpassed roots tops = true ∧ said = c.seen r) := by
  unfold Check.lookAt at found
  have rest : (match sights[i]?, args[i]? with
      | some (some tops), some r => if unpassed roots tops then some (c.seen r) else none
      | _, _ => none) = some said →
      ∃ tops r, sights[i]? = some (some tops) ∧ args[i]? = some r ∧
        unpassed roots tops = true ∧ said = c.seen r := by
    intro more
    cases at_sight : sights[i]? with
    | none => simp [at_sight] at more
    | some slot =>
      cases slot with
      | none => simp [at_sight] at more
      | some tops =>
        cases at_args : args[i]? with
        | none => simp [at_sight, at_args] at more
        | some r =>
          simp only [at_sight, at_args] at more
          by_cases free : unpassed roots tops = true
          · rw [if_yes free] at more
            exact ⟨tops, r, rfl, rfl, free, (Option.some.inj more).symm⟩
          · rw [if_no free] at more
            cases more
  cases at_slot : roots[i]? with
  | none =>
    rw [at_slot] at found
    exact Or.inr ⟨by simp [List.getD, at_slot], rest found⟩
  | some slot =>
    cases slot with
    | none =>
      rw [at_slot] at found
      exact Or.inr ⟨by simp [List.getD, at_slot], rest found⟩
    | some n =>
      rw [at_slot] at found
      exact Or.inl ⟨n, rfl, (Option.some.inj found).symm⟩

theorem topsAt_some {sights : List (Option (List Nat))} {i : Nat} {tops : List Nat}
    (found : topsAt roots sights i = some tops) :
    (∃ n, roots[i]? = some (some n) ∧ tops = [n]) ∨
      (roots.getD i none = none ∧ sights[i]? = some (some tops) ∧
        unpassed roots tops = true) := by
  unfold Check.topsAt at found
  have rest : (match sights[i]? with
      | some (some tops) => if unpassed roots tops then some tops else none
      | _ => none) = some tops →
      sights[i]? = some (some tops) ∧ unpassed roots tops = true := by
    intro more
    cases at_sight : sights[i]? with
    | none => simp [at_sight] at more
    | some slot =>
      cases slot with
      | none => simp [at_sight] at more
      | some names =>
        simp only [at_sight] at more
        by_cases free : unpassed roots names = true
        · rw [if_yes free] at more
          cases more
          exact ⟨rfl, free⟩
        · rw [if_no free] at more
          cases more
  cases at_slot : roots[i]? with
  | none =>
    rw [at_slot] at found
    exact Or.inr ⟨by simp [List.getD, at_slot], rest found⟩
  | some slot =>
    cases slot with
    | none =>
      rw [at_slot] at found
      exact Or.inr ⟨by simp [List.getD, at_slot], rest found⟩
    | some n =>
      rw [at_slot] at found
      exact Or.inl ⟨n, rfl, (Option.some.inj found).symm⟩

/-- Every root of the value of a parameter is one of the roots of the values of them all, and
there are no others. -/
theorem topsOf_some {sights : List (Option (List Nat))} :
    ∀ {names tops : List Nat}, topsOf roots sights names = some tops →
      (∀ i ∈ names, ∃ part, topsAt roots sights i = some part ∧ ∀ t ∈ part, t ∈ tops) ∧
        ∀ t ∈ tops, ∃ i part, topsAt roots sights i = some part ∧ t ∈ part
  | [], tops, found => by
    cases found
    exact ⟨fun i among => by simp at among, fun t among => by simp at among⟩
  | e :: rest, tops, found => by
    unfold Check.topsOf at found
    cases first : topsAt roots sights e with
    | none => simp [first] at found
    | some part =>
      cases later : topsOf roots sights rest with
      | none => simp [first, later] at found
      | some more =>
        simp only [first, later, Option.some.injEq] at found
        subst found
        obtain ⟨each, back⟩ := topsOf_some later
        constructor
        · intro i among
          rcases List.mem_cons.mp among with here | there
          · rw [here]
            exact ⟨part, first, fun t inside => List.mem_append_left _ inside⟩
          · obtain ⟨one, at_one, all⟩ := each i there
            refine ⟨one, at_one, fun t inside => ?_⟩
            by_cases known : t ∈ part
            · exact List.mem_append_left _ known
            · exact List.mem_append_right _
                (List.mem_filter.mpr ⟨all t inside, by simpa using known⟩)
        · intro t among
          rcases List.mem_append.mp among with here | there
          · exact ⟨e, part, first, here⟩
          · exact back t (List.mem_filter.mp there).1

/-- What the check notes of a look a callee gives back, it notes of an argument that is only
read, and of a root that is not passed to be changed or taken. -/
theorem noteOf_some {names : List Nat} {n j : Nat}
    (found : (c.noteOf roots params args names).way = some (n, j)) :
    ∃ i r param, names = [i] ∧ args[i]? = some r ∧ params[i]? = some param ∧
      param.pass = .read ∧ (c.note r).way = some (n, j) ∧ passed roots params n = none ∧
      ∃ root, c.root n = some root ∧ root.frozen = false := by
  unfold Check.noteOf at found
  cases names with
  | nil => cases found
  | cons i rest =>
    cases rest with
    | cons _ _ => cases found
    | nil =>
      cases at_params : params[i]? with
      | none => simp [at_params] at found
      | some param =>
        cases at_args : args[i]? with
        | none => simp [at_params, at_args] at found
        | some r =>
          simp only [at_params, at_args] at found
          by_cases read : (param.pass == .read) = true
          · rw [if_yes read] at found
            obtain ⟨left, soft⟩ := softWay_some found
            obtain ⟨was, free⟩ := Note.way_left left
            exact ⟨i, r, param, rfl, at_args, at_params, by simpa using read, was,
              by simpa [handed] using free, soft⟩
          · rw [if_no read] at found
            cases found

theorem noteOf_came {names : List Nat} : (c.noteOf roots params args names).came = none := by
  unfold Check.noteOf
  split
  · split
    · split <;> rfl
    · rfl
  · rfl

/-- What is noted of a look a callee gives back is true of it: what it points at is under
the block that was passed only to be read. -/
theorem Back.note_at (fits : Fits frame guest origin place tag c m)
    (passing : Passing c (c.wholes args) roots params)
    (back : Back place tag m args roots params place1 tag1 c1 m1) {names : List Nat}
    {said : Seen} {v : Val} {into : Nat} {new : Blk}
    (reached : ∀ i r param, names = [i] → args[i]? = some r → params[i]? = some param →
      param.pass = .read → ∀ y, v = .ptr y → ∃ x0 s t, m.reg r = .ptr x0 ∧
        Within place tag c m.cells t param.shape x0 ∧ Under m.cells param.shape x0 s y) :
    NoteAt (fun k => if k = c.next then new else place k)
      (((c.called roots params).answered into none).set into said)
      { m1 with reg := fun x => if x = into then v else m.reg x } into
      (c.noteOf roots params args names) := by
  constructor
  · intro n j found
    obtain ⟨_, _, _, _, _, _, _, _, _, root, known, _⟩ := noteOf_some found
    exact Nat.lt_succ_of_lt (fits.known_lt known)
  · intro n j found
    rw [noteOf_came] at found
    cases found
  · intro n j y after found value known alive
    obtain ⟨i, r, param, one, at_args, at_params, read, way, role, root, was, soft⟩ :=
      noteOf_some found
    have other : n ≠ c.next := Nat.ne_of_lt (fits.known_lt was)
    have held : (c.called roots params).root n = some after := by
      have known' : ((c.called roots params).answered into none).root n = some after := known
      rw [answered_root, called_next, if_no other] at known'
      exact known'
    obtain ⟨_, root', was', same_alive, same_shape, _⟩ := called_root held
    rw [was] at was'
    cases was'
    have live : root.alive = true := same_alive ▸ alive
    have value' : v = .ptr y := by simpa using value
    obtain ⟨x0, s, t, value_r, within, under⟩ :=
      reached i r param one at_args at_params read y value'
    have below_x := fits.notes.ways r n j x0 root way value_r was live
    obtain ⟨t', under_x⟩ := below_x.under
    have shape_x := fits.one_shape within was live soft under_x
    obtain ⟨tx, known_x, shape_tx, _⟩ := fits.under_root was live soft under_x
    have below_y := below_x.deeper fits was live soft known_x
      ((shape_x.trans shape_tx.symm) ▸ under)
    rw [same_shape]
    try dsimp only
    rw [if_no other]
    refine below_y.along fun u z i' _ w _ above _ inside _ => ?_
    show w ∈ m1.cells z i'
    rw [back.cells_kept fits passing was live role above]
    exact inside
  · intro n j _ found
    rw [noteOf_came] at found
    cases found

/-- The callee is back: whatever it gives, the state the check holds after the call
describes the machine. -/
theorem Back.answer (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (fine : c.fine params args roots = true)
    (back : Back place tag m args roots params place1 tag1 c1 m1) (gives : Gives) (out into : Nat)
    (done : c1.returns gives out = true) {after : Check}
    (called : c.replied roots (c.sights params args) args params into gives = some after) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1) after
      { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  obtain ⟨apart, away, tested⟩ := fine_parts fine
  have passing := passing_of fits found apart tested
  have listed := listed_of (m := m) fits found apart
  have seeing := seeing_of (params := params) (args := args) fits
  have viewed := viewed_of fits found
  have no_names : ∀ (shape : Shape) (names : List Nat),
      (none : Option (Shape × List Nat)) = some (shape, names) → ∀ e ∈ names, ∀ tops,
      (c.sights params args)[e]? = some (some tops) → ∀ t ∈ tops,
      passed roots params t = none := fun _ _ wrong => nomatch wrong
  unfold Check.returns at done
  simp only [Bool.and_eq_true] at done
  obtain ⟨finished, extra⟩ := done
  cases gives with
  | nothing =>
    cases called
    exact (back.fits fits passing none out into finished listed seeing no_names
      fun e g s at_e slot _ => viewed e g s at_e slot).1
  | fresh shape names =>
    by_cases free : names.all (apartAt roots (c.sights params args)) = true
    · simp only [Check.replied, free, ite_true, Option.some.injEq] at called
      subst called
      refine (back.fits fits passing (some (shape, names)) out into finished listed seeing ?_
        fun e g s at_e slot _ => viewed e g s at_e slot).1
      intro shape' names' same e among tops at_sight
      cases same
      have one := List.all_eq_true.mp free e among
      unfold Check.apartAt at one
      rw [at_sight] at one
      exact unpassed_at one
    · simp [Check.replied, free] at called
  | look i =>
    obtain ⟨base, old_regs, _⟩ :=
      back.fits fits passing none out into finished listed seeing no_names
        fun e g s at_e slot _ => viewed e g s at_e slot
    unfold Check.replied at called
    obtain ⟨said, at_look, same⟩ := Option.map_eq_some_iff.mp called
    subst same
    cases seen : c1.seen out with
    | root j =>
      simp only [seen] at extra
      have agree := back.exit.regs out
      rw [seen] at agree
      obtain ⟨root1, known1, role1⟩ := isParam_some extra
      have named := back.exit.named j root1 i known1 role1
      obtain ⟨r, param, at_args, at_params, value_r, _⟩ := argOrigin_some named
      have whole : Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
          (backTag (calleeFrame place tag m roots params) tag tag1)
          (((c.called roots params).answered into none).set into said)
          { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := ?whole
      refine whole.remarked into (back.note_at fits passing ?_)
      · intro i' r' param' one at_args' at_params' read y value
        cases one
        rw [at_args] at at_args'
        cases at_args'
        rw [at_params] at at_params'
        cases at_params'
        have here : place1 j = y := by
          rw [agree.2] at value
          cases value
          rfl
        obtain ⟨r2, at_args2, kinds⟩ := arg_cases found at_params
        rw [at_args] at at_args2
        cases at_args2
        rcases kinds with ⟨null, _⟩ | ⟨_, other, _⟩ | ⟨_, _, _, tops, sight⟩
        · have agree_r := fits.regs r
          rw [null] at agree_r
          rw [show m.reg r = .null from agree_r] at value_r
          cases value_r
        · exact absurd read other
        · obtain ⟨x, value_x, _, ⟨t, _, held⟩, _⟩ := arg_seen fits sight
          rw [value_r] at value_x
          cases value_x
          refine ⟨_, param.shape, t, value_r, held, ?_⟩
          rw [← here]
          exact Under.self
      rw [← set_same m1 m.reg into (m1.reg out)]
      refine base.set into ?_
      rcases lookAt_some at_look with
        ⟨n, at_i, is⟩ | ⟨_, tops, r', at_sight, at_args', free, is⟩
      · subst is
        obtain ⟨low, _, at_place⟩ := listed i n at_i
        refine ⟨Nat.lt_succ_of_lt low, ?_⟩
        try dsimp only
        rw [if_no (Nat.ne_of_lt low), agree.2, at_place _ _ named]
      · subst is
        rw [at_args] at at_args'
        cases at_args'
        obtain ⟨param', r'', at_params', at_args'', sight_of⟩ := sights_some at_sight
        rw [at_args] at at_args''
        cases at_args''
        obtain ⟨_, _, sight⟩ := sightOf_some sight_of
        have kept := old_regs r
        rw [called_seen sight (unpassed_at free)] at kept
        have value : m1.reg out = m.reg r := by rw [agree.2, value_r]
        rw [value]
        exact kept
    | null => simp [seen] at extra
    | plain => simp [seen] at extra
    | item tops s => simp [seen] at extra
    | loose tops s => simp [seen] at extra
    | gone => simp [seen] at extra
  | item names shape =>
    obtain ⟨base, _, within_kept⟩ :=
      back.fits fits passing none out into finished listed seeing no_names
        fun e g s at_e slot _ => viewed e g s at_e slot
    unfold Check.replied at called
    obtain ⟨tops, at_tops, same⟩ := Option.map_eq_some_iff.mp called
    subst same
    obtain ⟨parts, sources⟩ := topsOf_some at_tops
    have low_all : ∀ t ∈ tops, t < c.next + 1 := by
      intro t among
      obtain ⟨e, part, at_part, inside⟩ := sources t among
      rcases topsAt_some at_part with ⟨n, at_e, is⟩ | ⟨_, at_sight, _⟩
      · subst is
        have here : t = n := by simpa using inside
        rw [here]
        exact Nat.lt_succ_of_lt (listed e n at_e).1
      · obtain ⟨root', found', _⟩ := seeing e part at_sight t inside
        exact Nat.lt_succ_of_lt (fits.known_lt found')
    cases node : c1.node out with
    | none => simp [node] at extra
    | some pair =>
      obtain ⟨tops1, s⟩ := pair
      simp only [node, Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at extra
      obtain ⟨same_shape, each⟩ := extra
      obtain ⟨x, value, _, ⟨t0, among0, within1⟩, _⟩ := back.exit.node node
      obtain ⟨i, among_i, role⟩ := List.any_eq_true.mp (each t0 among0)
      obtain ⟨root0, known0, role0⟩ := isParam_some role
      have named := back.exit.named t0 root0 i known0 role0
      obtain ⟨r0, param0, at_args0, at_params0, value0, shape0⟩ := argOrigin_some named
      -- The callee looks into the value of this parameter, so something was passed for it.
      have present : i ∈ names.filter fun i => !c.absent args i := by
        refine List.mem_filter.mpr ⟨among_i, ?_⟩
        cases gone : c.absent args i with
        | false => rfl
        | true =>
          unfold Check.absent at gone
          rw [at_args0] at gone
          have empty : c.seen r0 = .null := by simpa using gone
          have agrees := fits.regs r0
          rw [empty] at agrees
          have hollow : m.reg r0 = .null := agrees
          rw [value0] at hollow
          cases hollow
      obtain ⟨part, at_part, all_in⟩ := parts i present
      have single : ∀ i', names = [i'] → i' = i := by
        intro i' one
        rw [one] at among_i
        exact (List.mem_singleton.mp among_i).symm
      rcases topsAt_some at_part with ⟨n, at_i, is⟩ | ⟨slot, at_sight, free⟩
      · subst is
        have among_n : n ∈ tops := all_in n (by simp)
        obtain ⟨low, ⟨param, role⟩, at_place⟩ := listed i n at_i
        have whole : Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
            (backTag (calleeFrame place tag m roots params) tag tag1)
            (((c.called roots params).answered into none).set into (.item tops shape))
            { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := ?whole1
        refine whole.remarked into (back.note_at fits passing ?_)
        · intro i' r' param' one _ at_params' read
          rw [single i' one] at at_params'
          obtain ⟨_, _, kinds⟩ := arg_cases found at_params'
          rw [at_i] at kinds
          rcases kinds with ⟨_, none⟩ | ⟨_, other, _⟩ | ⟨_, _, none, _⟩
          · cases none
          · exact absurd read other
          · cases none
        rw [← set_same m1 m.reg into (m1.reg out)]
        refine base.set into ⟨low_all, x, value, fun living => ?_⟩
        -- The root is alive after the call: it was lent, not given.
        obtain ⟨after_n, found_after, _⟩ := living n among_n
        rw [answered_root, called_next, if_no (Nat.ne_of_lt low)] at found_after
        obtain ⟨kept_n, _⟩ := called_root found_after
        obtain ⟨ty, known_y, shape_y, top⟩ :=
          back.given_part fits passing known0 role0 role (kept_role role kept_n) at_place
            within1
        refine ⟨n, among_n, Or.inl ⟨ty, ?_, shape_y.trans same_shape, ?_⟩⟩
        · rw [backTag_out (back.exit.tops x ty known_y).2.1]
          exact known_y
        · try dsimp only
          rw [if_no (Nat.ne_of_lt low)]
          exact top
      · obtain ⟨tops', sight, t, among_t, within0⟩ := viewed i _ _ named slot
        rw [at_sight] at sight
        cases sight
        have unpassed := unpassed_at (params := params) free t among_t
        obtain ⟨root_t, found_t, _⟩ := seeing i part at_sight t among_t
        have quiet := sight_quiet fits passing within0 found_t unpassed
        have held := back.seen_part fits known0 quiet within0 within1
        have whole : Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
            (backTag (calleeFrame place tag m roots params) tag tag1)
            (((c.called roots params).answered into none).set into (.item tops shape))
            { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := ?whole2
        refine whole.remarked into (back.note_at fits passing ?_)
        · intro i' r' param' one at_args' at_params' _ y value_y
          rw [single i' one] at at_args' at_params'
          rw [at_args0] at at_args'
          cases at_args'
          rw [at_params0] at at_params'
          cases at_params'
          rw [value] at value_y
          cases value_y
          exact ⟨place1 t0, s, t, value0, shape0 ▸ within0,
            shape0 ▸ back.seen_under known0 quiet within1⟩
        rw [← set_same m1 m.reg into (m1.reg out)]
        refine base.set into ⟨low_all, x, value, fun _ => ⟨t, all_in t among_t, ?_⟩⟩
        have moved := within_kept found_t (calm_of_none unpassed).2 held
        rw [← same_shape]
        exact moved

end Results

/-- The callee is back with nothing where its signature lets it give nothing. -/
theorem Back.nothing {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    {params : List Param} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
    {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}
    (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (fine : c.fine params args roots = true)
    (back : Back place tag m args roots params place1 tag1 c1 m1) (out into : Nat)
    (hollow : c1.seen out = .null) (settled : c1.settled = true) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1)
      (((c.called roots params).answered into none).set into .null)
      { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  obtain ⟨apart, away, tested⟩ := fine_parts fine
  have passing := passing_of fits found apart tested
  have base := (back.fits fits passing none out into settled (listed_of fits found apart)
    (seeing_of fits) (fun _ _ wrong => nomatch wrong)
    fun e g s at_e slot _ => viewed_of fits found e g s at_e slot).1
  have agree := back.exit.regs out
  rw [hollow] at agree
  have value : m1.reg out = .null := agree
  rw [← set_same m1 m.reg into (m1.reg out)]
  exact base.set into (s := .null) value

/-- The roots a call by the signature leaves are the roots `called` says, and the new root
is no root that may only be read. -/
theorem replied_root {c : Check} {roots : List (Option Nat)}
    {sights : List (Option (List Nat))} {args : List Nat} {params : List Param} {into : Nat}
    {gives : Gives} {after : Check}
    (called : c.replied roots sights args params into gives = some after) :
    (∀ k, k ≠ c.next → after.root k = (c.called roots params).root k) ∧
      ∀ now, after.root c.next = some now → now.frozen = false := by
  have base : ∀ form k, k ≠ c.next → ((c.called roots params).answered into form).root k =
      (c.called roots params).root k := by
    intro form k other
    rw [answered_root, called_next, if_no other]
  have new : ∀ form now, ((c.called roots params).answered into form).root c.next = some now →
      now.frozen = false := by
    intro form now known
    rw [answered_root, called_next, if_yes rfl] at known
    cases form with
    | none => cases known
    | some pair =>
      have is := Option.some.inj known
      rw [← is]
  cases gives with
  | nothing =>
    cases called
    exact ⟨base none, new none⟩
  | fresh shape names =>
    by_cases free : names.all (apartAt roots sights) = true
    · simp only [Check.replied, free, ite_true, Option.some.injEq] at called
      subst called
      exact ⟨base _, new _⟩
    · simp [Check.replied, free] at called
  | look i =>
    unfold Check.replied at called
    obtain ⟨_, _, same⟩ := Option.map_eq_some_iff.mp called
    subst same
    exact ⟨base none, new none⟩
  | item i shape =>
    unfold Check.replied at called
    obtain ⟨_, _, same⟩ := Option.map_eq_some_iff.mp called
    subst same
    exact ⟨base none, new none⟩

/-- What a call without blocks lent out of values leaves as it was: a root that is not
given away stays a root at its block, and the value of a root that is not passed to be
changed or taken is in the frame of the callee. -/
theorem Back.stays {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    {params : List Param} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
    {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}
    (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (fine : c.fine params args roots = true)
    (back : Back place tag m args roots params place1 tag1 c1 m1) (out : Nat) {after : Check}
    (same : (∀ k, k ≠ c.next → after.root k = (c.called roots params).root k) ∧
      ∀ now, after.root c.next = some now → now.frozen = false) :
    Stays place tag c m params args (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1) after m1 := by
  obtain ⟨apart, away, tested⟩ := fine_parts fine
  obtain ⟨same, fresh⟩ := same
  have passing := passing_of fits found apart tested
  -- A root that is passed is pointed at by the argument it is passed with.
  have pointed : ∀ {k : Nat} {param : Param}, passed roots params k = some param →
      ∃ (i a : Nat), args[i]? = some a ∧ params[i]? = some param ∧ c.seen a = .root k := by
    intro k param role
    obtain ⟨i, at_roots, at_params⟩ := passed_some role
    obtain ⟨_, _, each⟩ := arguments_at found
    obtain ⟨slot, a, at_slot, at_args, one⟩ := each i param at_params
    rw [at_roots] at at_slot
    cases at_slot
    obtain ⟨_, _, root, owner, _⟩ := argument_some one
    exact ⟨i, a, at_args, at_params, (owner_some owner).1⟩
  constructor
  case roots =>
    intro k root known alive not_given
    have other : k ≠ c.next := Nat.ne_of_lt (fits.known_lt known)
    have kept : given roots params k = false := by
      cases value : given roots params k with
      | false => rfl
      | true =>
        obtain ⟨param, role, own⟩ := given_true.mp value
        obtain ⟨i, a, at_args, at_params, seen⟩ := pointed role
        exact absurd own (not_given i a param at_args at_params seen)
    obtain ⟨now, found_now, same_alive, same_shape, _, same_frozen⟩ := called_known known kept
    refine ⟨⟨now, (same k other).trans found_now, same_alive.trans alive, same_shape,
      same_frozen⟩, ?_⟩
    rw [if_no other]
  case values =>
    intro k root known alive untouched x t top
    have role : passed roots params k = none := by
      cases value : passed roots params k with
      | none => rfl
      | some param =>
        obtain ⟨i, a, at_args, _, seen⟩ := pointed value
        have none := untouched a (List.mem_of_getElem? at_args)
        rw [seen] at none
        simp [Seen.points] at none
    constructor
    · intro tagged
      have framed := part_in fits passing tagged known top.symm role
      refine ⟨?_, back.kept.cells x framed⟩
      rw [backTag_in framed]
      exact tagged
    · intro marked
      by_cases framed : calleeFrame place tag m roots params x
      · rw [backTag_in framed] at marked
        exact marked
      · rw [backTag_out framed] at marked
        obtain ⟨_, _, _, j, ⟨root_j, found_j, alive_j⟩, here_j⟩ := back.exit.tops x t marked
        have top_tag := back.exit.roots j root_j found_j alive_j
          (back.exit.top_soft marked found_j here_j)
        rw [here_j, top] at top_tag
        have out_k := (back.exit.tops _ _ top_tag).2.1
        cases frozen : root.frozen with
        | false =>
          exact absurd (part_in fits passing (fits.roots k root known alive frozen) known rfl
            role) out_k
        | true =>
          rcases sight_quiet fits passing (Or.inr ⟨root, known, frozen, .self⟩) known role with
            framed | pinned
          · exact absurd (framed _ _ .self) out_k
          · obtain ⟨ty, _, _, known_y, _, deep, _⟩ :=
              back.exit.pin_tag (pinned.kept back.kept)
            rw [top_tag] at known_y
            cases known_y
            exact absurd rfl deep
  case absent =>
    intro k low empty
    rw [same k (Nat.ne_of_lt low)]
    dsimp only [Check.called]
    by_cases gone : given roots params k = true
    · rw [if_yes gone]
    · rw [if_no gone, empty]
      rfl
  case views =>
    intro k now known frozen
    have other : k ≠ c.next := by
      intro new
      rw [new] at known
      rw [fresh now known] at frozen
      cases frozen
    rw [same k other] at known
    obtain ⟨_, root, was, _, same_shape, _, same_frozen, _⟩ := called_root known
    exact ⟨root, was, same_frozen.symm.trans frozen, same_shape.symm, if_no other⟩

/-- The callee is back: with what its signature says, or with nothing where the signature
lets it give nothing. -/
theorem Back.either {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    {sig : Signature} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
    {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}
    (fits : Fits frame guest origin place tag c m)
    (found : c.arguments sig.params args = some roots)
    (fine : c.fine sig.params args roots = true)
    (back : Back place tag m args roots sig.params place1 tag1 c1 m1) (out into : Nat)
    (done : c1.returnsOf sig out = true) {after : Check}
    (called : c.replied roots (c.sights sig.params args) args sig.params into sig.gives =
      some after) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots sig.params) tag tag1) after
        { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } ∨
      ∃ empty, c.callNothingFlat sig args into = some empty ∧
        ((∀ k, k ≠ c.next → empty.root k = (c.called roots sig.params).root k) ∧
          ∀ now, empty.root c.next = some now → now.frozen = false) ∧
        Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
          (backTag (calleeFrame place tag m roots sig.params) tag tag1) empty
          { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  unfold Check.returnsOf at done
  rcases Bool.or_eq_true_iff.mp done with usual | nothing
  · exact Or.inl (back.answer fits found fine sig.gives out into usual called)
  · simp only [Bool.and_eq_true, beq_iff_eq] at nothing
    obtain ⟨⟨may, hollow⟩, settled⟩ := nothing
    refine Or.inr ⟨((c.called roots sig.params).answered into none).set into .null, ?_, ⟨?_, ?_⟩,
      back.nothing fits found fine out into hollow settled⟩
    · simp [Check.callNothingFlat, may, found, fine]
    · intro k other
      show ((c.called roots sig.params).answered into none).root k = _
      rw [answered_root, called_next, if_no other]
    · intro now known
      have empty : ((c.called roots sig.params).answered into none).root c.next = none := by
        rw [answered_root, called_next, if_yes rfl]
        rfl
      have known' : ((c.called roots sig.params).answered into none).root c.next = some now :=
        known
      rw [empty] at known'
      cases known'

/-- The code of a function that passes from a state ends well when it is run with a
machine that state describes, whether the function is nested code or a graph of blocks. -/
theorem Function.good {frame : Blk → Prop} {guest : Blk → Option Shape}
    {origin : Nat → Option (Blk × Shape)} {sigs : Nat → Option Signature} {calls : Calls}
    (good : CallsGood sigs calls) (function : Function) {present : List Bool}
    {place : Nat → Blk} {tag : Blk → Option Tag} {m : Machine} {luck : Nat → Luck}
    (fits : Fits frame guest origin place tag (Check.entry function.sig.params present) m)
    (passed : function.passesFrom sigs present = true) :
    (function.run calls luck m).Good frame guest origin m
      (Check.returnsOf function.sig function.out)
      (Check.returnsOf function.sig function.out) := by
  unfold Function.passesFrom at passed
  unfold Function.run
  cases given : function.graph with
  | none =>
    rw [given] at passed
    exact passes_good good function.body function.body.width _ _ _ _ _ _ luck fits passed
  | some pair =>
    obtain ⟨g, rounds⟩ := pair
    rw [given] at passed
    simp only [Bool.and_eq_true] at passed
    obtain ⟨label, turned, inside, fits_label⟩ := fits.reached passed.1
    have walked := walk_good good passed.2 (luck 0).count 0 label inside turned tag m
      (fun i => luck (i + 1)) fits_label
    dsimp only
    cases result : g.walk calls (luck 0).count 0 (fun i => luck (i + 1)) m with
    | error =>
      rw [result] at walked
      exact walked.elim
    | stopped => trivial
    | left machine left =>
      rw [result] at walked
      exact walked
    | fell machine left =>
      rw [result] at walked
      obtain ⟨_, _, _, _, never, _⟩ := walked
      cases never

/-- Every call without blocks lent out of values, of a program whose functions pass, is
what its signature says, when the calls one level deeper are. -/
theorem program_flat (p : Program) (passes : p.Passes) (fuel : Nat)
    (good : CallsGood p.sigs (p.run fuel)) : CallsFlat p.sigs (p.run (fuel + 1)) := by
  intro frame guest origin place tag c after m f sig args into luck fits known called
  unfold Program.sigs at known
  cases is_function : p f with
  | none =>
    rw [is_function] at known
    cases known
  | some function =>
    rw [is_function] at known
    cases known
    unfold Check.callFlat at called
    cases found : c.arguments function.sig.params args with
    | none => simp [found] at called
    | some roots =>
      simp only [found] at called
      by_cases fine : c.fine function.sig.params args roots = true
      · rw [if_yes fine] at called
        obtain ⟨apart, away, tested⟩ := fine_parts fine
        have passing := passing_of fits found apart tested
        have variant := List.all_eq_true.mp (passes f function is_function) _
          (arguments_variant found)
        have body := function.good good (luck := luck) (fits.entered found fine) variant
        simp only [Program.run, is_function]
        cases result : function.run (p.run fuel) luck
          { m with reg := fun r => (args.map m.reg).getD r .null } with
        | error =>
          rw [result] at body
          exact body.elim
        | stopped => trivial
        | left machine left =>
          rw [result] at body
          obtain ⟨place1, tag1, c1, exit, done, kept⟩ := body
          have back : Back place tag m args roots function.sig.params place1 tag1 c1 machine :=
            ⟨exit, ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩⟩
          refine ⟨?_, back.outer fits passing⟩
          rcases back.either fits found fine function.out into done called with
            fits_after | ⟨empty, is, same, fits_empty⟩
          · exact Or.inl ⟨_, _, fits_after, back.stays fits found fine function.out
              (replied_root called)⟩
          · exact Or.inr ⟨empty, _, _, is, fits_empty,
              back.stays fits found fine function.out same⟩
        | fell machine left =>
          rw [result] at body
          obtain ⟨place1, tag1, c1, exit, done, kept⟩ := body
          have back : Back place tag m args roots function.sig.params place1 tag1 c1 machine :=
            ⟨exit, ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩⟩
          refine ⟨?_, back.outer fits passing⟩
          rcases back.either fits found fine function.out into done called with
            fits_after | ⟨empty, is, same, fits_empty⟩
          · exact Or.inl ⟨_, _, fits_after, back.stays fits found fine function.out
              (replied_root called)⟩
          · exact Or.inr ⟨empty, _, _, is, fits_empty,
              back.stays fits found fine function.out same⟩
      · rw [if_no fine] at called
        cases called

/-- Every call of a program whose functions pass is what its signature says, however much
fuel the program has and whether its arguments are whole values or blocks inside values. -/
theorem program_good (p : Program) (passes : p.Passes) :
    ∀ fuel, CallsGood p.sigs (p.run fuel)
  | 0 => by
    intro frame guest origin place tag c after m f sig args into luck _ _ _
    simp [Program.run]
  | fuel + 1 => calls_wide (program_flat p passes fuel (program_good p passes fuel))

/-- The claim for a whole program: when every function passes against its signature, a
run of the function that takes nothing and gives nothing makes no memory error and leaves
no block alive, whatever the luck and however deep the calls. -/
theorem program_is_clean (p : Program) (passes : p.Passes) (main : Nat) (function : Function)
    (is_main : p main = some function) (no_params : function.sig.params = [])
    (no_result : function.sig.gives = .nothing) (fuel : Nat) (luck : Nat → Luck) :
    match p.run fuel main [] luck .initial with
    | .error => False
    | .stopped => True
    | .back m _ _ => ∀ x, m.alive x = false := by
  have known : p.sigs main = some function.sig := by
    unfold Program.sigs
    rw [is_main]
    rfl
  have called : Check.initial.call function.sig [] 0 =
      some ((Check.initial.called [] []).answered 0 none) := by
    show Check.initial.callFlat function.sig [] 0 = _
    unfold Check.callFlat
    rw [no_params, no_result]
    rfl
  have answer := program_good p passes fuel (fun _ => False) (fun _ => none) (fun _ => none)
    (fun n => (n, 0)) (fun _ => none) .initial _ .initial main function.sig [] 0 luck
    (fits_initial _) known called
  have same : ([] : List Nat).map Machine.initial.reg = [] := rfl
  rw [same] at answer
  cases result : p.run fuel main [] luck .initial with
  | error =>
    rw [result] at answer
    exact answer.elim
  | stopped => trivial
  | back machine value left =>
    rw [result] at answer
    obtain ⟨either, _⟩ := answer
    rcases either with ⟨moved, marks, fits⟩ | ⟨empty, moved, marks, nothing, fits⟩
    · have settled : ((Check.initial.called [] []).answered 0 none).settled = true := by decide
      exact fits.empty settled
    · have is_empty : empty = ((Check.initial.called [] []).answered 0 none).set 0 .null := by
        have flat : Check.initial.callNothingFlat function.sig [] 0 = some empty := nothing
        unfold Check.callNothingFlat at flat
        rw [no_params] at flat
        by_cases may : function.sig.orNothing = true
        · rw [if_yes may] at flat
          exact (Option.some.inj flat).symm
        · rw [if_no may] at flat
          cases flat
      have settled : (((Check.initial.called [] []).answered 0 none).set 0 .null).settled =
          true := by decide
      rw [is_empty] at fits
      exact fits.empty settled

/-- The program with these functions, numbered from zero. -/
def Program.of (functions : List Function) : Program :=
  fun f => functions[f]?

/-- Every function of the list passes: a test that can be run. -/
def Program.allPass (functions : List Function) : Bool :=
  functions.all fun function => function.passes (Program.of functions).sigs

theorem Program.of_passes (functions : List Function)
    (all : Program.allPass functions = true) : (Program.of functions).Passes := by
  intro f function known
  exact List.all_eq_true.mp all function (List.mem_of_getElem? known)

end Tz.Ledger
