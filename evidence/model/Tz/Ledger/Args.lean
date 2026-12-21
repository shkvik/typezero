import Tz.Ledger.Backs
import Tz.Ledger.Graph

/-!
The whole program: its functions, the state a function starts with, and what the check
found of the arguments of a call.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option (Shape × Bool)}
  {origin : Nat → Option Blk}

open Check

structure Function where
  sig : Signature
  body : Code
  /-- The register the result is in when the body ends. -/
  out : Nat
  /-- The function as a graph of blocks, with the rounds of the search for its labels. When
  it is given, the body is not read. -/
  graph : Option (Graph × Nat) := none

abbrev Program := Nat → Option Function

def Program.sigs (p : Program) (f : Nat) : Option Signature :=
  (p f).map (·.sig)

/-- The parameter that arrived at the position, when one did: for a parameter that may be
nothing the caller may have passed nothing. -/
def arrivedAt (params : List Param) (present : List Bool) (n : Nat) : Option Param :=
  match params[n]?, present[n]? with
  | some param, some true => some param
  | _, _ => none

/-- The root a parameter is when the function starts. The looks it holds look into the
parameters the signature names, those that arrived. -/
def arrived (params : List Param) (present : List Bool) (param : Param) (i : Nat) : Root :=
  { alive := true, shape := param.shape, lent := param.pass != .own,
    frozen := param.pass == .read, param := some i,
    srcs := param.into.filter fun j => (arrivedAt params present j).isSome }

/-- The state the body of a function starts with: a root for every parameter that arrived,
in the registers 0, 1 and so on; the register of a parameter that did not holds nothing. -/
def Check.entry (params : List Param) (present : List Bool) : Check :=
  { seen := fun r => if (arrivedAt params present r).isSome then .root r else .null
    root := fun n => (arrivedAt params present n).map fun param => arrived params present param n
    next := params.length }

/-- Every way the arguments may be there: a parameter that may be nothing is there or is
not, every other one is. -/
def variants : List Param → List (List Bool)
  | [] => [[]]
  | param :: rest =>
    (variants rest).flatMap fun mask =>
      if param.nullable then [true :: mask, false :: mask] else [true :: mask]

/-- The function passes from the state one choice of the present parameters gives: every
path of its body ends with what the signature promises; for a graph, a label of the first
block covers that state and every block passes. -/
def Function.passesFrom (sigs : Nat → Option Signature) (function : Function)
    (present : List Bool) : Bool :=
  match function.graph with
  | some (g, rounds) =>
    Graph.reached
        (g.search sigs g.width (Check.entry function.sig.params present) rounds) g.width 0
        (Check.entry function.sig.params present) &&
      g.passes (g.search sigs g.width (Check.entry function.sig.params present) rounds) sigs
        g.width (Check.returnsOf function.sig function.out)
  | none =>
    (Check.entry function.sig.params present).passes sigs function.body.width
      (Check.returnsOf function.sig function.out) function.body
      (Check.returnsOf function.sig function.out)

/-- A function passes: it passes from every state its signature may give. -/
def Function.passes (sigs : Nat → Option Signature) (function : Function) : Bool :=
  (variants function.sig.params).all (function.passesFrom sigs)

/-- Runs the code of the function: its body, or its graph from the first block with as
much fuel as the luck gives. -/
def Function.run (function : Function) (calls : Calls) (luck : Nat → Luck) (m : Machine) :
    Ended :=
  match function.graph with
  | some (g, _) => g.walk calls (luck 0).count 0 (fun i => luck (i + 1)) m
  | none => exec calls function.body luck m

def Program.Passes (p : Program) : Prop :=
  ∀ f function, p f = some function → function.passes p.sigs = true

/-- Runs a function: its registers get the arguments, its body runs, and what is in its
result register comes back. With no fuel left the program stops: the stack is too deep. -/
def Program.run (p : Program) : Nat → Calls
  | 0 => fun _ _ _ _ => .stopped
  | fuel + 1 => fun f args luck m =>
    match p f with
    | none => .stopped
    | some function =>
      match function.run (Program.run p fuel) luck
        { m with reg := fun r => args.getD r .null } with
      | .fell after left => .back after (after.reg function.out) left
      | .left after left => .back after (after.reg function.out) left
      | .stopped => .stopped
      | .error => .error

section Arguments

variable {place : Nat → Blk} {tag : Blk → Option Tag} {c : Check} {m : Machine}

theorem held_some {param : Param} {r : Nat} {slot : Option Nat}
    (found : c.held param r = some slot) :
    ∃ n root, slot = some n ∧ c.owner r = some (n, root) ∧ root.shape = param.shape ∧
      (param.pass = .own → root.lent = false) ∧ (param.pass = .lent → root.frozen = false) ∧
      (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) := by
  unfold Check.held at found
  cases owner : c.owner r with
  | none => simp [owner] at found
  | some pair =>
    obtain ⟨k, root⟩ := pair
    simp only [owner] at found
    by_cases fit : (root.shape == param.shape && passable root param.pass &&
        viewable root param) = true
    · rw [if_yes fit] at found
      cases found
      simp only [Bool.and_eq_true, beq_iff_eq] at fit
      obtain ⟨⟨shape, may⟩, view⟩ := fit
      refine ⟨k, root, rfl, rfl, shape, ?_, ?_, ?_⟩
      · intro own
        rw [own] at may
        simpa [passable] using may
      · intro lent
        rw [lent] at may
        simpa [passable] using may
      · intro has
        unfold viewable at view
        rw [has] at view
        simp only [Bool.not_true, Bool.false_or, Bool.and_eq_true, bne_iff_ne, ne_eq,
          Bool.not_eq_true'] at view
        exact view
    · rw [if_no fit] at found
      cases found

theorem argument_some {param : Param} {r n : Nat}
    (found : c.argument param r = some (some n)) :
    ∃ root, c.owner r = some (n, root) ∧ root.shape = param.shape ∧
      (param.pass = .own → root.lent = false) ∧ (param.pass = .lent → root.frozen = false) ∧
      (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) := by
  have by_held : c.held param r = some (some n) →
      ∃ root, c.owner r = some (n, root) ∧ root.shape = param.shape ∧
        (param.pass = .own → root.lent = false) ∧ (param.pass = .lent → root.frozen = false) ∧
        (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) := by
    intro held
    obtain ⟨k, root, same, rest⟩ := held_some held
    cases same
    exact ⟨root, rest⟩
  unfold Check.argument at found
  cases seen : c.seen r with
  | null =>
    simp only [seen] at found
    by_cases may : param.nullable = true
    · rw [if_yes may] at found
      cases found
    · rw [if_no may] at found
      cases found
  | plain => exact by_held (by simpa only [seen] using found)
  | root k => exact by_held (by simpa only [seen] using found)
  | item tops s => exact by_held (by simpa only [seen] using found)
  | loose tops s => exact by_held (by simpa only [seen] using found)
  | gone => exact by_held (by simpa only [seen] using found)

theorem argument_none {param : Param} {r : Nat} (found : c.argument param r = some none) :
    c.seen r = .null ∧ param.nullable = true := by
  have by_held : c.held param r = some none → False := by
    intro held
    obtain ⟨k, root, same, _⟩ := held_some held
    cases same
  unfold Check.argument at found
  cases seen : c.seen r with
  | null =>
    simp only [seen] at found
    by_cases may : param.nullable = true
    · exact ⟨rfl, may⟩
    · rw [if_no may] at found
      cases found
  | plain => exact (by_held (by simpa only [seen] using found)).elim
  | root k => exact (by_held (by simpa only [seen] using found)).elim
  | item tops s => exact (by_held (by simpa only [seen] using found)).elim
  | loose tops s => exact (by_held (by simpa only [seen] using found)).elim
  | gone => exact (by_held (by simpa only [seen] using found)).elim

theorem arguments_at : ∀ {params : List Param} {args : List Nat} {roots : List (Option Nat)},
    c.arguments params args = some roots →
    roots.length = params.length ∧ args.length = params.length ∧
      ∀ (i : Nat) (param : Param), params[i]? = some param →
        ∃ (slot : Option Nat) (r : Nat),
          roots[i]? = some slot ∧ args[i]? = some r ∧ c.argument param r = some slot
  | [], [], roots, found => by
    simp only [Check.arguments, Option.some.injEq] at found
    subst found
    exact ⟨rfl, rfl, fun i param at_i => by simp at at_i⟩
  | [], _ :: _, _, found => by simp [Check.arguments] at found
  | _ :: _, [], _, found => by simp [Check.arguments] at found
  | param :: params, r :: rest, roots, found => by
    unfold Check.arguments at found
    cases first : c.argument param r with
    | none => simp [first] at found
    | some slot =>
      cases others : c.arguments params rest with
      | none => simp [first, others] at found
      | some more =>
        simp only [first, others, Option.some.injEq] at found
        subst found
        obtain ⟨same_roots, same_args, each⟩ := arguments_at others
        refine ⟨by simp [same_roots], by simp [same_args], ?_⟩
        intro i wanted at_i
        cases i with
        | zero =>
          simp only [List.getElem?_cons_zero, Option.some.injEq] at at_i
          subst at_i
          exact ⟨slot, r, by simp, by simp, first⟩
        | succ j =>
          simp only [List.getElem?_cons_succ] at at_i
          obtain ⟨other, a, at_roots, at_args, found_k⟩ := each j wanted at_i
          exact ⟨other, a, by simpa using at_roots, by simpa using at_args, found_k⟩

/-- The way the arguments are there is one of the ways the callee is judged for. -/
theorem arguments_variant : ∀ {params : List Param} {args : List Nat}
    {roots : List (Option Nat)}, c.arguments params args = some roots →
    roots.map Option.isSome ∈ variants params
  | [], [], roots, found => by
    simp only [Check.arguments, Option.some.injEq] at found
    subst found
    simp [variants]
  | [], _ :: _, _, found => by simp [Check.arguments] at found
  | _ :: _, [], _, found => by simp [Check.arguments] at found
  | param :: params, r :: rest, roots, found => by
    unfold Check.arguments at found
    cases first : c.argument param r with
    | none => simp [first] at found
    | some slot =>
      cases others : c.arguments params rest with
      | none => simp [first, others] at found
      | some more =>
        simp only [first, others, Option.some.injEq] at found
        subst found
        have inner := arguments_variant others
        unfold variants
        refine List.mem_flatMap.mpr ⟨more.map Option.isSome, inner, ?_⟩
        cases slot with
        | none =>
          have may := (argument_none first).2
          simp [may]
        | some n =>
          by_cases may : param.nullable = true <;> simp [may]

theorem distinct_at : ∀ {roots : List (Option Nat)}, distinct roots = true →
    ∀ (i j n : Nat), roots[i]? = some (some n) → roots[j]? = some (some n) → i = j
  | [], _, i, _, _, at_i, _ => by simp at at_i
  | none :: rest, apart, i, j, n, at_i, at_j => by
    have inner : distinct rest = true := by simpa [distinct] using apart
    cases i with
    | zero => simp at at_i
    | succ i' =>
      cases j with
      | zero => simp at at_j
      | succ j' =>
        simp only [List.getElem?_cons_succ] at at_i at_j
        rw [distinct_at inner i' j' n at_i at_j]
  | some first :: rest, apart, i, j, n, at_i, at_j => by
    simp only [distinct, Bool.and_eq_true, Bool.not_eq_true'] at apart
    have absent : ∀ k : Nat, rest[k]? = some (some first) → False := by
      intro k at_k
      have inside : some first ∈ rest := List.mem_of_getElem? at_k
      have has : rest.contains (some first) = true := by simpa using inside
      rw [apart.1] at has
      cases has
    cases i with
    | zero =>
      cases j with
      | zero => rfl
      | succ j' =>
        simp only [List.getElem?_cons_zero, Option.some.injEq] at at_i
        simp only [List.getElem?_cons_succ] at at_j
        rw [← at_i] at at_j
        exact (absent j' at_j).elim
    | succ i' =>
      cases j with
      | zero =>
        simp only [List.getElem?_cons_zero, Option.some.injEq] at at_j
        simp only [List.getElem?_cons_succ] at at_i
        rw [← at_j] at at_i
        exact (absent i' at_i).elim
      | succ j' =>
        simp only [List.getElem?_cons_succ] at at_i at_j
        rw [distinct_at apart.2 i' j' n at_i at_j]

theorem passed_some : ∀ {roots : List (Option Nat)} {params : List Param} {k : Nat}
    {param : Param}, passed roots params k = some param →
    ∃ i : Nat, roots[i]? = some (some k) ∧ params[i]? = some param
  | [], _, _, _, role => by simp [passed] at role
  | none :: _, [], _, _, role => by simp [passed] at role
  | some _ :: _, [], _, _, role => by simp [passed] at role
  | none :: roots, first :: params, k, param, role => by
    unfold passed at role
    obtain ⟨i, at_roots, at_params⟩ := passed_some role
    exact ⟨i + 1, by simpa using at_roots, by simpa using at_params⟩
  | some n :: roots, first :: params, k, param, role => by
    unfold passed at role
    by_cases here : n = k
    · rw [if_yes here] at role
      cases role
      exact ⟨0, by simp [here], by simp⟩
    · rw [if_no here] at role
      obtain ⟨i, at_roots, at_params⟩ := passed_some role
      exact ⟨i + 1, by simpa using at_roots, by simpa using at_params⟩

theorem passed_at : ∀ {roots : List (Option Nat)} {params : List Param} {i n : Nat}
    {param : Param}, distinct roots = true → roots[i]? = some (some n) →
    params[i]? = some param → passed roots params n = some param
  | [], _, _, _, _, _, at_roots, _ => by simp at at_roots
  | _ :: _, [], _, _, _, _, _, at_params => by simp at at_params
  | none :: roots, head :: params, i, n, param, apart, at_roots, at_params => by
    unfold passed
    have inner : distinct roots = true := by simpa [distinct] using apart
    cases i with
    | zero => simp at at_roots
    | succ j =>
      simp only [List.getElem?_cons_succ] at at_roots at_params
      exact passed_at inner at_roots at_params
  | some first :: roots, head :: params, i, n, param, apart, at_roots, at_params => by
    unfold passed
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at at_roots at_params
      rw [if_yes at_roots, at_params]
    | succ j =>
      simp only [List.getElem?_cons_succ] at at_roots at_params
      have differ : first ≠ n := by
        intro same
        have zero := distinct_at apart 0 (j + 1) n (by simp [same]) (by simpa using at_roots)
        cases zero
      simp only [distinct, Bool.and_eq_true] at apart
      rw [if_no differ]
      exact passed_at apart.2 at_roots at_params

/-- What the test of the looks says of one argument that holds looks. -/
theorem sourced_at {all : List (Option Nat)} : ∀ {roots : List (Option Nat)}
    {params : List Param}, c.sourced all roots params = true →
    ∀ (i n : Nat) (param : Param), roots[i]? = some (some n) → params[i]? = some param →
      param.shape.hasLooks = true →
      ∃ root, c.root n = some root ∧
        ∀ s ∈ root.srcs, ∃ e ∈ param.into, all[e]? = some (some s)
  | [], _, _, i, _, _, at_roots, _, _ => by simp at at_roots
  | _ :: _, [], _, i, _, _, _, at_params, _ => by simp at at_params
  | none :: roots, head :: params, tested, i, n, param, at_roots, at_params, has => by
    have inner : c.sourced all roots params = true := by simpa [sourced] using tested
    cases i with
    | zero => simp at at_roots
    | succ j =>
      simp only [List.getElem?_cons_succ] at at_roots at_params
      exact sourced_at inner j n param at_roots at_params has
  | some first :: roots, head :: params, tested, i, n, param, at_roots, at_params, has => by
    unfold sourced at tested
    simp only [Bool.and_eq_true] at tested
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at at_roots at_params
      subst at_roots
      subst at_params
      have here := tested.1
      rw [has] at here
      simp only [Bool.not_true, Bool.false_or] at here
      cases known : c.root first with
      | none => simp [known] at here
      | some root =>
        simp only [known, List.all_eq_true, List.any_eq_true, beq_iff_eq] at here
        exact ⟨root, rfl, here⟩
    | succ j =>
      simp only [List.getElem?_cons_succ] at at_roots at_params
      exact sourced_at tested.2 j n param at_roots at_params has

variable {params : List Param} {args : List Nat} {roots : List (Option Nat)}

/-- Everything the check found of one argument that is there. -/
theorem arg_facts (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true) {i n : Nat}
    {param : Param} (at_i : params[i]? = some param) (at_roots : roots[i]? = some (some n)) :
    ∃ r root, args[i]? = some r ∧ c.root n = some root ∧
      root.alive = true ∧ root.shape = param.shape ∧
      (param.pass = .own → root.lent = false) ∧ (param.pass = .lent → root.frozen = false) ∧
      (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) ∧
      passed roots params n = some param ∧ m.reg r = .ptr (place n) := by
  obtain ⟨_, _, each⟩ := arguments_at found
  obtain ⟨slot, r, at_slot, at_args, one⟩ := each i param at_i
  rw [at_roots] at at_slot
  cases at_slot
  obtain ⟨root, owner, shape, own, lent, view⟩ := argument_some one
  obtain ⟨seen, known, alive⟩ := owner_some owner
  have agree := fits.regs r
  rw [seen] at agree
  exact ⟨r, root, at_args, known, alive, shape, own, lent, view,
    passed_at apart at_roots at_i, agree.2⟩

/-- An argument that is not there: the register holds nothing. -/
theorem arg_absent (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) {i : Nat} {param : Param}
    (at_i : params[i]? = some param) (at_roots : roots[i]? = some none) :
    ∃ r, args[i]? = some r ∧ m.reg r = .null := by
  obtain ⟨_, _, each⟩ := arguments_at found
  obtain ⟨slot, r, at_slot, at_args, one⟩ := each i param at_i
  rw [at_roots] at at_slot
  cases at_slot
  have agree := fits.regs r
  rw [(argument_none one).1] at agree
  exact ⟨r, at_args, agree⟩

theorem passing_of (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    (tested : c.sourced roots roots params = true) : Passing c roots params := by
  intro k param role
  obtain ⟨i, at_roots, at_params⟩ := passed_some role
  obtain ⟨_, root, _, known, alive, shape, own, lent, view, _⟩ :=
    arg_facts fits found apart at_params at_roots
  refine ⟨root, known, alive, shape, own, lent, ?_⟩
  intro has
  obtain ⟨other, found_k, sources⟩ := sourced_at tested i k param at_roots at_params has
  rw [known] at found_k
  cases found_k
  exact ⟨(view has).1, (view has).2, sources⟩

/-- A root that is passed is a root the check knows. -/
theorem listed_of (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true) :
    ∀ (i n : Nat), roots[i]? = some (some n) → n < c.next := by
  intro i n at_i
  obtain ⟨same_roots, _, _⟩ := arguments_at found
  have inside : i < params.length := by
    have low := (List.getElem?_eq_some_iff.mp at_i).1
    omega
  have at_params : params[i]? = some params[i] := List.getElem?_eq_getElem inside
  obtain ⟨_, root, _, known, _⟩ := arg_facts fits found apart at_params at_i
  exact fits.known_lt known

theorem getD_at {i n : Nat} (at_i : roots[i]? = some (some n)) :
    (roots.getD i none).getD 0 = n := by
  simp [List.getD, at_i]

theorem getD_some {i n : Nat} (at_i : roots[i]? = some (some n)) :
    roots.getD i none = some n := by
  simp [List.getD, at_i]

/-- A parameter arrived just when something was passed for it. -/
theorem arrived_iff {i : Nat} :
    (arrivedAt params (roots.map Option.isSome) i).isSome = true ↔
      ∃ param n, params[i]? = some param ∧ roots[i]? = some (some n) := by
  unfold arrivedAt
  cases at_i : params[i]? with
  | none => simp
  | some param =>
    cases at_roots : roots[i]? with
    | none => simp [at_roots]
    | some slot =>
      cases slot with
      | none => simp [at_roots]
      | some n => simp [at_roots]

/-- A root of the callee at its start is a parameter that arrived. -/
theorem entry_root {i : Nat} {eroot : Root}
    (known : (Check.entry params (roots.map Option.isSome)).root i = some eroot) :
    ∃ param n, params[i]? = some param ∧ roots[i]? = some (some n) ∧
      eroot = arrived params (roots.map Option.isSome) param i := by
  dsimp only [Check.entry, arrivedAt] at known
  cases at_i : params[i]? with
  | none =>
    rw [at_i] at known
    cases known
  | some param =>
    rw [at_i] at known
    cases at_roots : roots[i]? with
    | none =>
      simp [at_roots] at known
    | some slot =>
      cases slot with
      | none => simp [at_roots] at known
      | some n =>
        simp only [List.getElem?_map, at_roots, Option.map_some, Option.isSome_some,
          Option.some.injEq] at known
        exact ⟨param, n, rfl, rfl, known.symm⟩

theorem entry_known {i n : Nat} {param : Param} (at_i : params[i]? = some param)
    (at_roots : roots[i]? = some (some n)) :
    (Check.entry params (roots.map Option.isSome)).root i =
      some (arrived params (roots.map Option.isSome) param i) := by
  simp [Check.entry, arrivedAt, at_i, at_roots]

end Arguments

end Tz.Ledger
