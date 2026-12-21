import Tz.Ledger.Backs
import Tz.Ledger.Graph

/-!
The whole program: its functions, the state a function starts with, and what the check
found of the arguments of a call.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape}
  {origin : Nat → Option (Blk × Shape)}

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
    srcs := param.into.filter fun j => (arrivedAt params present j).isSome
    empty := if param.fresh && param.pass != .read then List.range param.shape.width else [] }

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

/-- The register holds something: an argument is passed in it. -/
def Check.there (c : Check) (r : Nat) : Bool :=
  match c.seen r with
  | .null => false
  | _ => true

/-- Which arguments are there. -/
def Check.present (c : Check) (args : List Nat) : List Bool :=
  args.map c.there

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
      by_cases empty : hollow root param = true
      case neg =>
        rw [if_no empty] at found
        cases found
      rw [if_yes empty] at found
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

/-- A value that is passed as just made has every part empty. -/
theorem held_hollow {param : Param} {r n : Nat} (found : c.held param r = some (some n))
    (fresh : param.fresh = true) :
    ∃ root, c.owner r = some (n, root) ∧ ∀ e, e < param.shape.width → e ∈ root.empty := by
  unfold Check.held at found
  cases owner : c.owner r with
  | none => simp [owner] at found
  | some pair =>
    obtain ⟨k, root⟩ := pair
    simp only [owner] at found
    by_cases fit : (root.shape == param.shape && passable root param.pass &&
        viewable root param) = true
    · rw [if_yes fit] at found
      by_cases empty : hollow root param = true
      · rw [if_yes empty] at found
        cases found
        refine ⟨root, rfl, ?_⟩
        intro e low
        unfold hollow at empty
        rw [fresh] at empty
        simp only [Bool.not_true, Bool.false_or, List.all_eq_true, List.mem_range] at empty
        simpa using empty e low
      · rw [if_no empty] at found
        cases found
    · rw [if_no fit] at found
      cases found

theorem there_false {r : Nat} : c.there r = false ↔ c.seen r = .null := by
  unfold Check.there
  cases c.seen r <;> simp

theorem there_true {r : Nat} : c.there r = true ↔ c.seen r ≠ .null := by
  unfold Check.there
  cases c.seen r <;> simp

theorem argument_some {param : Param} {r n : Nat}
    (found : c.argument param r = some (some n)) :
    param.pass ≠ .read ∧ c.seen r ≠ .null ∧
      ∃ root, c.owner r = some (n, root) ∧ root.shape = param.shape ∧
        (param.pass = .own → root.lent = false) ∧ (param.pass = .lent → root.frozen = false) ∧
        (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) := by
  have by_rest : (if param.pass == .read then (c.sight param r).map fun _ => (none : Option Nat)
        else c.held param r) = some (some n) →
      param.pass ≠ .read ∧
        ∃ root, c.owner r = some (n, root) ∧ root.shape = param.shape ∧
          (param.pass = .own → root.lent = false) ∧
          (param.pass = .lent → root.frozen = false) ∧
          (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) := by
    intro rest
    by_cases read : (param.pass == .read) = true
    · rw [if_yes read] at rest
      cases sight : c.sight param r with
      | none => simp [sight] at rest
      | some tops => simp [sight] at rest
    · rw [if_no read] at rest
      obtain ⟨k, root, same, more⟩ := held_some rest
      cases same
      exact ⟨fun is => read (by simp [is]), root, more⟩
  unfold Check.argument at found
  cases seen : c.seen r with
  | null =>
    simp only [seen] at found
    by_cases may : param.nullable = true
    · rw [if_yes may] at found
      cases found
    · rw [if_no may] at found
      cases found
  | plain =>
    have rest := by_rest (by simpa only [seen] using found)
    exact ⟨rest.1, by simp, rest.2⟩
  | root k =>
    have rest := by_rest (by simpa only [seen] using found)
    exact ⟨rest.1, by simp, rest.2⟩
  | item tops s =>
    have rest := by_rest (by simpa only [seen] using found)
    exact ⟨rest.1, by simp, rest.2⟩
  | loose tops s =>
    have rest := by_rest (by simpa only [seen] using found)
    exact ⟨rest.1, by simp, rest.2⟩
  | gone =>
    have rest := by_rest (by simpa only [seen] using found)
    exact ⟨rest.1, by simp, rest.2⟩

theorem argument_none {param : Param} {r : Nat} (found : c.argument param r = some none) :
    (c.seen r = .null ∧ param.nullable = true) ∨
      (c.seen r ≠ .null ∧ param.pass = .read ∧ ∃ tops, c.sight param r = some tops) := by
  have by_rest : (if param.pass == .read then (c.sight param r).map fun _ => (none : Option Nat)
        else c.held param r) = some none →
      param.pass = .read ∧ ∃ tops, c.sight param r = some tops := by
    intro rest
    by_cases read : (param.pass == .read) = true
    · rw [if_yes read] at rest
      cases sight : c.sight param r with
      | none => simp [sight] at rest
      | some tops => exact ⟨by simpa using read, tops, rfl⟩
    · rw [if_no read] at rest
      obtain ⟨k, root, same, _⟩ := held_some rest
      cases same
  unfold Check.argument at found
  cases seen : c.seen r with
  | null =>
    simp only [seen] at found
    by_cases may : param.nullable = true
    · exact Or.inl ⟨rfl, may⟩
    · rw [if_no may] at found
      cases found
  | plain => exact Or.inr ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | root k => exact Or.inr ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | item tops s => exact Or.inr ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | loose tops s => exact Or.inr ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | gone => exact Or.inr ⟨by simp, by_rest (by simpa only [seen] using found)⟩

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
    c.present args ∈ variants params
  | [], [], roots, found => by
    simp [variants, Check.present]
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
        have inner := arguments_variant others
        have shape : c.present (r :: rest) = c.there r :: c.present rest := rfl
        rw [shape]
        unfold variants
        refine List.mem_flatMap.mpr ⟨c.present rest, inner, ?_⟩
        cases slot with
        | none =>
          rcases argument_none first with ⟨null, may⟩ | ⟨full, _⟩
          · have absent : c.there r = false := there_false.mpr null
            simp [absent, may]
          · have here : c.there r = true := there_true.mpr full
            by_cases may : param.nullable = true <;> simp [here, may]
        | some n =>
          have here : c.there r = true := there_true.mpr (argument_some first).2.1
          by_cases may : param.nullable = true <;> simp [here, may]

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

theorem sights_at : ∀ {params : List Param} {args : List Nat} {i : Nat} {param : Param}
    {r : Nat}, params[i]? = some param → args[i]? = some r →
    (c.sights params args)[i]? = some (c.sightOf param r)
  | [], _, _, _, _, at_i, _ => by simp at at_i
  | _ :: _, [], _, _, _, _, at_args => by simp at at_args
  | first :: params, a :: rest, 0, param, r, at_i, at_args => by
    simp only [List.getElem?_cons_zero, Option.some.injEq] at at_i at_args
    subst at_i
    subst at_args
    simp [Check.sights]
  | first :: params, a :: rest, i + 1, param, r, at_i, at_args => by
    simp only [List.getElem?_cons_succ] at at_i at_args
    simpa [Check.sights] using sights_at at_i at_args

theorem sights_some : ∀ {params : List Param} {args : List Nat} {i : Nat} {tops : List Nat},
    (c.sights params args)[i]? = some (some tops) →
    ∃ param r, params[i]? = some param ∧ args[i]? = some r ∧ c.sightOf param r = some tops
  | [], _, _, _, at_i => by simp [Check.sights] at at_i
  | _ :: _, [], _, _, at_i => by simp [Check.sights] at at_i
  | first :: params, a :: rest, 0, tops, at_i => by
    simp only [Check.sights, List.getElem?_cons_zero, Option.some.injEq] at at_i
    exact ⟨first, a, by simp, by simp, at_i⟩
  | first :: params, a :: rest, i + 1, tops, at_i => by
    simp only [Check.sights, List.getElem?_cons_succ] at at_i
    obtain ⟨param, r, at_params, at_args, found⟩ := sights_some at_i
    exact ⟨param, r, by simpa using at_params, by simpa using at_args, found⟩

theorem sightOf_some {param : Param} {r : Nat} {tops : List Nat}
    (found : c.sightOf param r = some tops) :
    c.seen r ≠ .null ∧ param.pass = .read ∧ c.sight param r = some tops := by
  have by_rest : (if param.pass == .read then c.sight param r else none) = some tops →
      param.pass = .read ∧ c.sight param r = some tops := by
    intro rest
    by_cases read : (param.pass == .read) = true
    · rw [if_yes read] at rest
      exact ⟨by simpa using read, rest⟩
    · rw [if_no read] at rest
      cases rest
  unfold Check.sightOf at found
  cases seen : c.seen r with
  | null => simp [seen] at found
  | plain => exact ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | root k => exact ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | item names s => exact ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | loose names s => exact ⟨by simp, by_rest (by simpa only [seen] using found)⟩
  | gone => exact ⟨by simp, by_rest (by simpa only [seen] using found)⟩

theorem sightOf_of {param : Param} {r : Nat} {tops : List Nat} (full : c.seen r ≠ .null)
    (read : param.pass = .read) (found : c.sight param r = some tops) :
    c.sightOf param r = some tops := by
  unfold Check.sightOf
  cases seen : c.seen r with
  | null => exact absurd seen full
  | _ => simp [read, found]

theorem sight_some {param : Param} {r : Nat} {tops : List Nat}
    (found : c.sight param r = some tops) :
    c.node r = some (tops, param.shape) ∧
      (param.shape.hasLooks = true → ∀ t ∈ tops, c.clear t = true) := by
  unfold Check.sight at found
  cases node : c.node r with
  | none => simp [node] at found
  | some pair =>
    obtain ⟨names, s⟩ := pair
    simp only [node] at found
    by_cases fine : (s == param.shape && (!s.hasLooks || names.all c.clear)) = true
    · rw [if_yes fine] at found
      cases found
      simp only [Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true, Bool.not_eq_true',
        List.all_eq_true] at fine
      obtain ⟨same, looks⟩ := fine
      subst same
      refine ⟨rfl, ?_⟩
      intro has
      rcases looks with plain | clear
      · rw [has] at plain
        cases plain
      · exact clear
    · rw [if_no fine] at found
      cases found

theorem wholes_at {args : List Nat} {e s : Nat} (at_e : (c.wholes args)[e]? = some (some s)) :
    ∃ r, args[e]? = some r ∧ c.seen r = .root s := by
  unfold Check.wholes at at_e
  rw [List.getElem?_map] at at_e
  cases at_r : args[e]? with
  | none => simp [at_r] at at_e
  | some r =>
    simp only [at_r, Option.map_some, Option.some.injEq] at at_e
    refine ⟨r, rfl, ?_⟩
    unfold Check.wholeOf at at_e
    cases seen : c.seen r with
    | root n =>
      simp only [seen, Option.some.injEq] at at_e
      rw [at_e]
    | null => simp [seen] at at_e
    | plain => simp [seen] at at_e
    | item names u => simp [seen] at at_e
    | loose names u => simp [seen] at at_e
    | gone => simp [seen] at at_e

/-- What the check found of a block that is passed to be read while the root it is inside is
passed to be changed. -/
theorem pinned_some {roots : List (Option Nat)} {params : List Param} {param : Param}
    {r t : Nat} (pin : c.pinned roots params param r t = true) :
    c.firm r = true ∧ param.shape.still = true ∧ (∃ s, c.seen r = .item [t] s) ∧
      ∃ lent, passed roots params t = some lent ∧ lent.pass = .lent ∧
        lent.shape ≠ param.shape := by
  unfold Check.pinned at pin
  simp only [Bool.and_eq_true] at pin
  obtain ⟨⟨⟨firm, still⟩, seen⟩, role⟩ := pin
  refine ⟨firm, still, ?_, ?_⟩
  · cases seen_r : c.seen r with
    | item names s =>
      rw [seen_r] at seen
      cases names with
      | nil => simp at seen
      | cons k rest =>
        cases rest with
        | nil =>
          have same : k = t := by simpa using seen
          exact ⟨s, by rw [same]⟩
        | cons _ _ => simp at seen
    | null => simp [seen_r] at seen
    | plain => simp [seen_r] at seen
    | root k => simp [seen_r] at seen
    | loose names s => simp [seen_r] at seen
    | gone => simp [seen_r] at seen
  · cases passed_t : passed roots params t with
    | none => simp [passed_t] at role
    | some lent =>
      simp only [passed_t, Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq] at role
      exact ⟨lent, rfl, role.1, role.2⟩

/-- A root some argument that is only read is inside is not passed to be changed or taken,
or the argument is a block in which nothing can be changed, inside a value that is lent. -/
theorem aside_at {roots : List (Option Nat)} {whole : List Param} :
    ∀ {params : List Param} {args : List Nat} {e : Nat} {param : Param} {r : Nat}
      {tops : List Nat}, c.aside roots whole params args = true → params[e]? = some param →
      args[e]? = some r → c.sightOf param r = some tops →
      ∀ t ∈ tops, passed roots whole t = none ∨ c.pinned roots whole param r t = true
  | [], _, _, _, _, _, _, at_params, _, _ => by simp at at_params
  | _ :: _, [], _, _, _, _, _, _, at_args, _ => by simp at at_args
  | first :: params, a :: rest, 0, param, r, tops, apart, at_params, at_args, sight => by
    simp only [List.getElem?_cons_zero, Option.some.injEq] at at_params at_args
    subst at_params
    subst at_args
    unfold Check.aside at apart
    simp only [Bool.and_eq_true] at apart
    intro t among
    have one := apart.1
    rw [sight] at one
    have either := List.all_eq_true.mp one t among
    simp only [Bool.or_eq_true] at either
    rcases either with free | pin
    · left
      cases role : passed roots whole t with
      | none => rfl
      | some lent =>
        obtain ⟨i, at_roots, _⟩ := passed_some role
        have inside : some t ∈ roots := List.mem_of_getElem? at_roots
        simp [inside] at free
    · exact Or.inr pin
  | first :: params, a :: rest, e + 1, param, r, tops, apart, at_params, at_args, sight => by
    simp only [List.getElem?_cons_succ] at at_params at_args
    unfold Check.aside at apart
    simp only [Bool.and_eq_true] at apart
    exact aside_at apart.2 at_params at_args sight

theorem sourcedBy_some {whole : List (Option Nat)} {into : List Nat} {n : Nat}
    (tested : c.sourcedBy whole into n = true) :
    ∃ root, c.root n = some root ∧ ∀ s ∈ root.srcs, ∃ e ∈ into, whole[e]? = some (some s) := by
  unfold Check.sourcedBy at tested
  cases known : c.root n with
  | none => simp [known] at tested
  | some root =>
    simp only [known, List.all_eq_true, List.any_eq_true, beq_iff_eq] at tested
    exact ⟨root, rfl, tested⟩

theorem sights_length : ∀ {params : List Param} {args : List Nat},
    args.length = params.length → (c.sights params args).length = params.length
  | [], [], _ => rfl
  | [], _ :: _, same => by simp at same
  | _ :: _, [], same => by simp at same
  | _ :: params, _ :: args, same => by
    have short : args.length = params.length := by simpa using same
    have inner : (c.sights params args).length = params.length := sights_length short
    simp [Check.sights, inner]

/-- What the test of the looks says of one argument that holds looks. -/
theorem sourced_at {whole : List (Option Nat)} : ∀ {roots : List (Option Nat)}
    {sights : List (Option (List Nat))} {params : List Param},
    roots.length = params.length → sights.length = params.length →
    c.sourced whole roots sights params = true →
    ∀ (i : Nat) (param : Param), params[i]? = some param → param.shape.hasLooks = true →
      (∀ n, roots[i]? = some (some n) → c.sourcedBy whole param.into n = true) ∧
        ∀ tops, sights[i]? = some (some tops) →
          ∀ t ∈ tops, c.sourcedBy whole param.into t = true
  | _, _, [], _, _, _, i, _, at_params, _ => by simp at at_params
  | [], _, _ :: _, same, _, _, _, _, _, _ => by simp at same
  | _ :: _, [], _ :: _, _, same, _, _, _, _, _ => by simp at same
  | slot :: roots, sight :: sights, head :: params, same_roots, same_sights, tested, i, param,
      at_params, has => by
    unfold sourced at tested
    simp only [Bool.and_eq_true] at tested
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at at_params
      subst at_params
      have here := tested.1
      rw [has] at here
      simp only [Bool.not_true, Bool.false_or, Bool.and_eq_true] at here
      constructor
      · intro n at_roots
        simp only [List.getElem?_cons_zero, Option.some.injEq] at at_roots
        subst at_roots
        exact here.1
      · intro tops at_sights
        simp only [List.getElem?_cons_zero, Option.some.injEq] at at_sights
        subst at_sights
        exact List.all_eq_true.mp here.2
    | succ j =>
      simp only [List.getElem?_cons_succ] at at_params
      have inner := sourced_at (by simpa using same_roots) (by simpa using same_sights)
        tested.2 j param at_params has
      exact ⟨fun n at_roots => inner.1 n (by simpa using at_roots),
        fun tops at_sights => inner.2 tops (by simpa using at_sights)⟩

variable {params : List Param} {args : List Nat} {roots : List (Option Nat)}

/-- An argument that is a whole value passed to be changed or taken was found by `held`. -/
theorem argument_held {param : Param} {r n : Nat}
    (found : c.argument param r = some (some n)) : c.held param r = some (some n) := by
  have by_rest : (if param.pass == .read then (c.sight param r).map fun _ => (none : Option Nat)
        else c.held param r) = some (some n) → c.held param r = some (some n) := by
    intro rest
    by_cases read : (param.pass == .read) = true
    · rw [if_yes read] at rest
      cases sight : c.sight param r with
      | none => simp [sight] at rest
      | some tops => simp [sight] at rest
    · rw [if_no read] at rest
      exact rest
  unfold Check.argument at found
  cases seen : c.seen r with
  | null =>
    simp only [seen] at found
    by_cases may : param.nullable = true
    · rw [if_yes may] at found
      cases found
    · rw [if_no may] at found
      cases found
  | plain => exact by_rest (by simpa only [seen] using found)
  | root k => exact by_rest (by simpa only [seen] using found)
  | item tops s => exact by_rest (by simpa only [seen] using found)
  | loose tops s => exact by_rest (by simpa only [seen] using found)
  | gone => exact by_rest (by simpa only [seen] using found)

/-- A value passed as just made has every part empty. -/
theorem arg_hollow (found : c.arguments params args = some roots) {i n : Nat}
    {param : Param} (at_i : params[i]? = some param) (at_roots : roots[i]? = some (some n))
    (fresh : param.fresh = true) :
    ∃ root, c.root n = some root ∧ ∀ e, e < param.shape.width → e ∈ root.empty := by
  obtain ⟨_, _, each⟩ := arguments_at found
  obtain ⟨slot, r, at_slot, _, one⟩ := each i param at_i
  rw [at_roots] at at_slot
  cases at_slot
  obtain ⟨root, owner, empty⟩ := held_hollow (argument_held one) fresh
  obtain ⟨_, known, _⟩ := owner_some owner
  exact ⟨root, known, empty⟩

/-- Everything the check found of one argument that is passed to be changed or taken. -/
theorem arg_facts (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true) {i n : Nat}
    {param : Param} (at_i : params[i]? = some param) (at_roots : roots[i]? = some (some n)) :
    ∃ r root, args[i]? = some r ∧ c.root n = some root ∧
      root.alive = true ∧ root.shape = param.shape ∧
      (param.pass = .own → root.lent = false) ∧ root.frozen = false ∧
      (param.shape.hasLooks = true → param.pass ≠ .lent ∧ root.stale = false) ∧
      passed roots params n = some param ∧ m.reg r = .ptr (place n) ∧ param.pass ≠ .read ∧
      c.seen r = .root n := by
  obtain ⟨_, _, each⟩ := arguments_at found
  obtain ⟨slot, r, at_slot, at_args, one⟩ := each i param at_i
  rw [at_roots] at at_slot
  cases at_slot
  obtain ⟨not_read, _, root, owner, shape, own, lent, view⟩ := argument_some one
  obtain ⟨seen, known, alive⟩ := owner_some owner
  have agree := fits.regs r
  rw [seen] at agree
  have soft : root.frozen = false := by
    cases pass : param.pass with
    | own => exact fits.soft_of_own known (own pass)
    | lent => exact lent pass
    | read => exact absurd pass not_read
  exact ⟨r, root, at_args, known, alive, shape, own, soft, view,
    passed_at apart at_roots at_i, agree.2, not_read, seen⟩

/-- What the argument of a parameter is, by its register. -/
theorem arg_cases (found : c.arguments params args = some roots) {i : Nat} {param : Param}
    (at_i : params[i]? = some param) :
    ∃ r, args[i]? = some r ∧
      ((c.seen r = .null ∧ roots[i]? = some none) ∨
        (c.seen r ≠ .null ∧ param.pass ≠ .read ∧ ∃ n, roots[i]? = some (some n)) ∨
        (c.seen r ≠ .null ∧ param.pass = .read ∧ roots[i]? = some none ∧
          ∃ tops, c.sight param r = some tops)) := by
  obtain ⟨_, _, each⟩ := arguments_at found
  obtain ⟨slot, r, at_slot, at_args, one⟩ := each i param at_i
  refine ⟨r, at_args, ?_⟩
  cases slot with
  | none =>
    rcases argument_none one with ⟨null, _⟩ | ⟨full, read, sight⟩
    · exact Or.inl ⟨null, at_slot⟩
    · exact Or.inr (Or.inr ⟨full, read, at_slot, sight⟩)
  | some n =>
    obtain ⟨not_read, full, _⟩ := argument_some one
    exact Or.inr (Or.inl ⟨full, not_read, n, at_slot⟩)

/-- Everything the check found of one argument that is only read. -/
theorem arg_seen (fits : Fits frame guest origin place tag c m) {param : Param} {r : Nat}
    {tops : List Nat} (sight : c.sight param r = some tops) :
    ∃ x, m.reg r = .ptr x ∧ m.alive x = true ∧
      (∃ t ∈ tops, Within place tag c m.cells t param.shape x) ∧ (∀ t ∈ tops, c.Live t) ∧
      (param.shape.hasLooks = true → ∀ t ∈ tops, c.clear t = true) ∧
      c.node r = some (tops, param.shape) := by
  obtain ⟨node, looks⟩ := sight_some sight
  obtain ⟨x, value, _, ⟨t, among, within⟩, living⟩ := fits.node node
  exact ⟨x, value, (fits.within_alive within).1, ⟨t, among, within⟩, living, looks, node⟩

/-- Everything the check found of an argument that is a whole value. -/
theorem whole_facts (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    {e s0 : Nat} (at_e : (c.wholes args)[e]? = some (some s0)) :
    ∃ param r root, params[e]? = some param ∧ args[e]? = some r ∧ c.seen r = .root s0 ∧
      c.root s0 = some root ∧ root.alive = true ∧ root.shape = param.shape ∧
      m.reg r = .ptr (place s0) ∧
      ((param.pass ≠ .read ∧ root.frozen = false ∧ passed roots params s0 = some param) ∨
        param.pass = .read) := by
  obtain ⟨r, at_args, seen⟩ := wholes_at at_e
  obtain ⟨_, same_args, _⟩ := arguments_at found
  have inside : e < params.length := by
    have low := (List.getElem?_eq_some_iff.mp at_args).1
    omega
  have at_params : params[e]? = some params[e] := List.getElem?_eq_getElem inside
  have full : c.seen r ≠ .null := by
    rw [seen]
    simp
  have value : m.reg r = .ptr (place s0) := by
    have agree := fits.regs r
    rw [seen] at agree
    exact agree.2
  obtain ⟨r', at_args', kinds⟩ := arg_cases found at_params
  rw [at_args] at at_args'
  cases at_args'
  rcases kinds with ⟨null, _⟩ | ⟨_, not_read, n, at_roots⟩ | ⟨_, read, _, tops, sight⟩
  · exact absurd null full
  · obtain ⟨r2, root, at_args2, known_n, alive, shape, _, soft, _, role, _, _, seen2⟩ :=
      arg_facts fits found apart at_params at_roots
    rw [at_args] at at_args2
    cases at_args2
    rw [seen] at seen2
    cases seen2
    exact ⟨_, r, root, at_params, at_args, seen, known_n, alive, shape, value,
      Or.inl ⟨not_read, soft, role⟩⟩
  · obtain ⟨node, _⟩ := sight_some sight
    unfold Check.node at node
    rw [seen] at node
    dsimp only at node
    cases known : c.root s0 with
    | none => simp [known] at node
    | some root =>
      rw [known] at node
      dsimp only at node
      by_cases alive : root.alive = true
      · rw [if_yes alive] at node
        simp only [Option.some.injEq, Prod.mk.injEq] at node
        exact ⟨_, r, root, at_params, at_args, seen, rfl, alive, node.2, value, Or.inr read⟩
      · rw [if_no alive] at node
        cases node

theorem passing_of (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true)
    {whole : List (Option Nat)}
    (tested : c.sourced whole roots (c.sights params args) params = true) :
    Passing c whole roots params := by
  obtain ⟨same_roots, same_args, _⟩ := arguments_at found
  intro k param role
  obtain ⟨i, at_roots, at_params⟩ := passed_some role
  obtain ⟨_, root, _, known, alive, shape, own, soft, view, _, _, not_read, _⟩ :=
    arg_facts fits found apart at_params at_roots
  refine ⟨root, known, alive, shape, own, soft, not_read, ?_⟩
  intro has
  obtain ⟨other, found_k, sources⟩ :=
    sourcedBy_some ((sourced_at same_roots (sights_length same_args) tested i param at_params
      has).1 k at_roots)
  rw [known] at found_k
  cases found_k
  exact ⟨(view has).1, (view has).2, sources⟩

theorem argOrigin_at {i r : Nat} {param : Param} {b : Blk} (at_i : params[i]? = some param)
    (at_args : args[i]? = some r) (value : m.reg r = .ptr b) :
    argOrigin m args params i = some (b, param.shape) := by
  simp [argOrigin, at_i, at_args, value]

theorem argOrigin_some {i : Nat} {b : Blk} {s : Shape}
    (found : argOrigin m args params i = some (b, s)) :
    ∃ r param, args[i]? = some r ∧ params[i]? = some param ∧ m.reg r = .ptr b ∧
      s = param.shape := by
  unfold argOrigin at found
  cases at_args : args[i]? with
  | none => simp [at_args] at found
  | some r =>
    cases at_i : params[i]? with
    | none => simp [at_args, at_i] at found
    | some param =>
      simp only [at_args, at_i] at found
      cases value : m.reg r with
      | null => simp [value] at found
      | plain => simp [value] at found
      | ptr x =>
        simp only [value, Option.some.injEq, Prod.mk.injEq] at found
        exact ⟨r, param, rfl, rfl, by rw [value, found.1], found.2.symm⟩

/-- A root that is passed to be changed or taken is a root the check knows, and the block
of its parameter. -/
theorem listed_of (fits : Fits frame guest origin place tag c m)
    (found : c.arguments params args = some roots) (apart : distinct roots = true) :
    ∀ (i n : Nat), roots[i]? = some (some n) →
      n < c.next ∧ (∃ param, passed roots params n = some param) ∧
        ∀ g s, argOrigin m args params i = some (g, s) → g = place n := by
  intro i n at_i
  obtain ⟨same_roots, _, _⟩ := arguments_at found
  have inside : i < params.length := by
    have low := (List.getElem?_eq_some_iff.mp at_i).1
    omega
  have at_params : params[i]? = some params[i] := List.getElem?_eq_getElem inside
  obtain ⟨r, root, at_args, known, _, _, _, _, _, role, value, _⟩ :=
    arg_facts fits found apart at_params at_i
  refine ⟨fits.known_lt known, ⟨_, role⟩, ?_⟩
  intro g s origin_is
  obtain ⟨r', param', at_args', _, value', _⟩ := argOrigin_some origin_is
  rw [at_args] at at_args'
  cases at_args'
  rw [value] at value'
  cases value'
  rfl

theorem getD_some {i n : Nat} (at_i : roots[i]? = some (some n)) :
    roots.getD i none = some n := by
  simp [List.getD, at_i]

theorem getD_none {i : Nat} (at_i : roots[i]? = some none) :
    roots.getD i none = none := by
  simp [List.getD, at_i]

theorem present_at {i r : Nat} (at_args : args[i]? = some r) :
    (c.present args)[i]? = some (c.there r) := by
  simp [Check.present, at_args]

/-- A parameter arrived just when its register holds something. -/
theorem arrived_iff {i : Nat} :
    (arrivedAt params (c.present args) i).isSome = true ↔
      ∃ param r, params[i]? = some param ∧ args[i]? = some r ∧ c.seen r ≠ .null := by
  unfold arrivedAt
  cases at_i : params[i]? with
  | none => simp
  | some param =>
    cases at_args : args[i]? with
    | none => simp [Check.present, at_args]
    | some r =>
      rw [present_at at_args]
      cases here : c.there r with
      | false =>
        have null := there_false.mp here
        simp [null]
      | true =>
        have full := there_true.mp here
        simp [full]

theorem arrived_some {i : Nat} {param : Param}
    (here : arrivedAt params (c.present args) i = some param) :
    ∃ r, params[i]? = some param ∧ args[i]? = some r ∧ c.seen r ≠ .null := by
  have some_is : (arrivedAt params (c.present args) i).isSome = true := by simp [here]
  obtain ⟨other, r, at_i, at_args, full⟩ := arrived_iff.mp some_is
  have same : other = param := by
    unfold arrivedAt at here
    rw [at_i, present_at at_args, there_true.mpr full] at here
    simpa using here
  exact ⟨r, same ▸ at_i, at_args, full⟩

theorem arrived_of {i r : Nat} {param : Param} (at_i : params[i]? = some param)
    (at_args : args[i]? = some r) (full : c.seen r ≠ .null) :
    arrivedAt params (c.present args) i = some param := by
  unfold arrivedAt
  rw [at_i, present_at at_args, there_true.mpr full]

/-- A root of the callee at its start is a parameter that arrived. -/
theorem entry_root {i : Nat} {eroot : Root}
    (known : (Check.entry params (c.present args)).root i = some eroot) :
    ∃ param r, params[i]? = some param ∧ args[i]? = some r ∧ c.seen r ≠ .null ∧
      eroot = arrived params (c.present args) param i := by
  dsimp only [Check.entry] at known
  cases here : arrivedAt params (c.present args) i with
  | none =>
    rw [here] at known
    cases known
  | some param =>
    rw [here] at known
    obtain ⟨r, at_i, at_args, full⟩ := arrived_some here
    exact ⟨param, r, at_i, at_args, full, (Option.some.inj known).symm⟩

theorem entry_known {i r : Nat} {param : Param} (at_i : params[i]? = some param)
    (at_args : args[i]? = some r) (full : c.seen r ≠ .null) :
    (Check.entry params (c.present args)).root i =
      some (arrived params (c.present args) param i) := by
  dsimp only [Check.entry]
  rw [arrived_of at_i at_args full]
  rfl

end Arguments

end Tz.Ledger
