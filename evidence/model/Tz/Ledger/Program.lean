import Tz.Ledger.Enters
import Tz.Ledger.Wide

/-!
The whole program. Every function is judged alone, against its signature; a call is judged
by the signature of the callee. The claim: when every function passes, the program makes no
memory error and leaves no block alive, however deep its calls go.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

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

/-- The callee is back: whatever it gives, the state the check holds after the call
describes the machine. -/
theorem Back.answer (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    (tested : c.sourced roots roots params = true)
    (back : Back place tag m roots params place1 tag1 c1 m1) (gives : Gives) (out into : Nat)
    (done : c1.returns gives out = true) {after : Check}
    (called : c.replied roots params into gives = some after) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1) after
      { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  have passing := passing_of fits found apart tested
  have listed := listed_of fits found apart
  unfold Check.returns at done
  simp only [Bool.and_eq_true] at done
  obtain ⟨finished, extra⟩ := done
  have is_param : ∀ {j i n : Nat}, c1.isParam j i = true → roots[i]? = some (some n) →
      place1 j = place n := by
    intro j i n role at_i
    unfold Check.isParam at role
    cases known : c1.root j with
    | none => simp [known] at role
    | some root1 =>
      simp only [known, beq_iff_eq] at role
      have named := back.exit.named j root1 i known role
      rw [getD_some at_i] at named
      exact (Option.some.inj named).symm
  cases gives with
  | nothing =>
    cases called
    exact back.fits fits passing none out into finished listed
  | fresh shape names =>
    cases called
    exact back.fits fits passing (some (shape, names)) out into finished listed
  | look i =>
    have base := back.fits fits passing none out into finished listed
    unfold Check.replied at called
    dsimp only at called
    cases at_slot : roots[i]? with
    | none =>
      rw [at_slot] at called
      cases called
    | some slot =>
      cases slot with
      | none =>
        rw [at_slot] at called
        cases called
      | some n =>
        have at_i : roots[i]? = some (some n) := at_slot
        rw [at_slot] at called
        cases called
        have low := listed i n at_i
        cases seen : c1.seen out with
        | root j =>
          simp only [seen] at extra
          have agree := back.exit.regs out
          rw [seen] at agree
          have value : m1.reg out = .ptr (place n) := by
            rw [agree.2, is_param extra at_i]
          rw [← set_same m1 m.reg into (m1.reg out)]
          refine base.set into ⟨Nat.lt_succ_of_lt low, ?_⟩
          try dsimp only
          rw [if_no (Nat.ne_of_lt low)]
          exact value
        | _ => simp [seen] at extra
  | item i shape =>
    have base := back.fits fits passing none out into finished listed
    unfold Check.replied at called
    dsimp only at called
    cases at_slot : roots[i]? with
    | none =>
      rw [at_slot] at called
      cases called
    | some slot =>
      cases slot with
      | none =>
        rw [at_slot] at called
        cases called
      | some n =>
        have at_i : roots[i]? = some (some n) := at_slot
        rw [at_slot] at called
        cases called
        have low := listed i n at_i
        cases seen : c1.seen out with
        | item tops s =>
          simp only [seen, Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at extra
          obtain ⟨same_shape, each⟩ := extra
          have agree := back.exit.regs out
          rw [seen] at agree
          obtain ⟨_, x, value, inside⟩ := agree
          obtain ⟨t1, known1, shape1, t0, among0, top0⟩ :=
            inside fun t among => live_iff.mp (each t among).1
          have out_x : ¬calleeFrame place tag m roots params x :=
            (back.exit.tops x t1 known1).2.1
          rw [← set_same m1 m.reg into (m1.reg out)]
          refine base.set into ⟨fun t among => ?_, x, value, fun _ => ⟨t1, ?_, ?_, n, ?_, ?_⟩⟩
          · have here : t = n := by simpa using among
            rw [here]
            exact Nat.lt_succ_of_lt low
          · rw [backTag_out out_x]
            exact known1
          · exact shape1.trans same_shape
          · simp
          · try dsimp only
            rw [if_no (Nat.ne_of_lt low), top0]
            exact is_param (each t0 among0).2 at_i
        | _ => simp [seen] at extra

end Results

/-- The callee is back with nothing where its signature lets it give nothing. -/
theorem Back.nothing {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    {params : List Param} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
    {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}
    (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    (tested : c.sourced roots roots params = true)
    (back : Back place tag m roots params place1 tag1 c1 m1) (out into : Nat)
    (hollow : c1.seen out = .null) (settled : c1.settled = true) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1)
      (((c.called roots params).answered into none).set into .null)
      { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  have passing := passing_of fits found apart tested
  have base := back.fits fits passing none out into settled (listed_of fits found apart)
  have agree := back.exit.regs out
  rw [hollow] at agree
  have value : m1.reg out = .null := agree
  rw [← set_same m1 m.reg into (m1.reg out)]
  exact base.set into (s := .null) value

/-- The roots a call by the signature leaves are the roots `called` says. -/
theorem replied_root {c : Check} {roots : List (Option Nat)} {params : List Param} {into : Nat}
    {gives : Gives} {after : Check} (called : c.replied roots params into gives = some after)
    {k : Nat} (other : k ≠ c.next) : after.root k = (c.called roots params).root k := by
  have base : ∀ form, ((c.called roots params).answered into form).root k =
      (c.called roots params).root k := by
    intro form
    rw [answered_root, called_next, if_no other]
  cases gives with
  | nothing =>
    cases called
    exact base none
  | fresh shape names =>
    cases called
    exact base _
  | look i =>
    unfold Check.replied at called
    dsimp only at called
    cases at_slot : roots[i]? with
    | none =>
      rw [at_slot] at called
      cases called
    | some slot =>
      cases slot with
      | none =>
        rw [at_slot] at called
        cases called
      | some n =>
        rw [at_slot] at called
        cases called
        exact base none
  | item i shape =>
    unfold Check.replied at called
    dsimp only at called
    cases at_slot : roots[i]? with
    | none =>
      rw [at_slot] at called
      cases called
    | some slot =>
      cases slot with
      | none =>
        rw [at_slot] at called
        cases called
      | some n =>
        rw [at_slot] at called
        cases called
        exact base none

/-- What a call with whole values leaves as it was: a root that is not given away stays a
root at its block, and the value of a root that is not passed is in the frame of the
callee. -/
theorem Back.stays {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    {params : List Param} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
    {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}
    (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    (tested : c.sourced roots roots params = true)
    (back : Back place tag m roots params place1 tag1 c1 m1) (out : Nat) {after : Check}
    (same : ∀ k, k ≠ c.next → after.root k = (c.called roots params).root k) :
    Stays place tag c m params args (fun k => if k = c.next then prize m1 out else place k)
      (backTag (calleeFrame place tag m roots params) tag tag1) after m1 := by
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
    obtain ⟨root, owner, _⟩ := argument_some one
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
    obtain ⟨now, found_now, same_alive, _⟩ := called_known known kept
    refine ⟨⟨now, (same k other).trans found_now, same_alive.trans alive⟩, ?_⟩
    rw [if_no other]
  case values =>
    intro k root known alive untouched x t top
    have role : passed roots params k = none := by
      cases value : passed roots params k with
      | none => rfl
      | some param =>
        obtain ⟨i, a, at_args, _, seen⟩ := pointed value
        exact absurd seen (untouched a (List.mem_of_getElem? at_args))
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
        rw [here_j, top] at top_tag
        have out_k := (back.exit.tops _ _ top_tag).2.1
        have in_k : calleeFrame place tag m roots params (place k) :=
          part_in fits passing (fits.roots k root known alive) known rfl role
        exact absurd in_k out_k
  case absent =>
    intro k low empty
    rw [same k (Nat.ne_of_lt low)]
    dsimp only [Check.called]
    by_cases gone : given roots params k = true
    · rw [if_yes gone]
    · rw [if_no gone, empty]
      rfl

/-- The callee is back: with what its signature says, or with nothing where the signature
lets it give nothing. -/
theorem Back.either {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}
    {sig : Signature} {args : List Nat} {roots : List (Option Nat)} {place1 : Nat → Blk}
    {tag1 : Blk → Option Tag} {c1 : Check} {m1 : Machine}
    (fits : Fits frame guest origin place tag c m)
    (found : c.arguments sig.params args = some roots) (apart : distinct roots = true)
    (tested : c.sourced roots roots sig.params = true)
    (back : Back place tag m roots sig.params place1 tag1 c1 m1) (out into : Nat)
    (done : c1.returnsOf sig out = true) {after : Check}
    (called : c.replied roots sig.params into sig.gives = some after) :
    Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
        (backTag (calleeFrame place tag m roots sig.params) tag tag1) after
        { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } ∨
      ∃ empty, c.callNothingFlat sig args into = some empty ∧
        (∀ k, k ≠ c.next → empty.root k = (c.called roots sig.params).root k) ∧
        Fits frame guest origin (fun k => if k = c.next then prize m1 out else place k)
          (backTag (calleeFrame place tag m roots sig.params) tag tag1) empty
          { m1 with reg := fun x => if x = into then m1.reg out else m.reg x } := by
  unfold Check.returnsOf at done
  rcases Bool.or_eq_true_iff.mp done with usual | nothing
  · exact Or.inl (back.answer fits found apart tested sig.gives out into usual called)
  · simp only [Bool.and_eq_true, beq_iff_eq] at nothing
    obtain ⟨⟨may, hollow⟩, settled⟩ := nothing
    refine Or.inr ⟨((c.called roots sig.params).answered into none).set into .null, ?_, ?_,
      back.nothing fits found apart tested out into hollow settled⟩
    · simp [Check.callNothingFlat, may, found, apart, tested]
    · intro k other
      show ((c.called roots sig.params).answered into none).root k = _
      rw [answered_root, called_next, if_no other]

/-- The code of a function that passes from a state ends well when it is run with a
machine that state describes, whether the function is nested code or a graph of blocks. -/
theorem Function.good {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
    {origin : Nat → Option Blk} {sigs : Nat → Option Signature} {calls : Calls}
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

/-- Every call with whole values of a program whose functions pass is what its signature
says, when the calls one level deeper are. -/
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
      by_cases fine : (Check.distinct roots &&
          c.sourced roots roots function.sig.params) = true
      · rw [if_yes fine] at called
        simp only [Bool.and_eq_true] at fine
        obtain ⟨apart, tested⟩ := fine
        have passing := passing_of fits found apart tested
        have variant := List.all_eq_true.mp (passes f function is_function) _
          (arguments_variant found)
        have body := function.good good (luck := luck)
          (fits.entered found apart tested) variant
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
          have back : Back place tag m roots function.sig.params place1 tag1 c1 machine :=
            ⟨exit, ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.still⟩⟩
          refine ⟨?_, back.outer fits passing⟩
          rcases back.either fits found apart tested function.out into done called with
            fits_after | ⟨empty, is, same, fits_empty⟩
          · exact Or.inl ⟨_, _, fits_after, back.stays fits found apart tested function.out
              fun k other => replied_root called other⟩
          · exact Or.inr ⟨empty, _, _, is, fits_empty,
              back.stays fits found apart tested function.out same⟩
        | fell machine left =>
          rw [result] at body
          obtain ⟨place1, tag1, c1, exit, done, kept⟩ := body
          have back : Back place tag m roots function.sig.params place1 tag1 c1 machine :=
            ⟨exit, ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.still⟩⟩
          refine ⟨?_, back.outer fits passing⟩
          rcases back.either fits found apart tested function.out into done called with
            fits_after | ⟨empty, is, same, fits_empty⟩
          · exact Or.inl ⟨_, _, fits_after, back.stays fits found apart tested function.out
              fun k other => replied_root called other⟩
          · exact Or.inr ⟨empty, _, _, is, fits_empty,
              back.stays fits found apart tested function.out same⟩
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
