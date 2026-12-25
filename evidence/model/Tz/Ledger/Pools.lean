import Tz.Ledger.Commons
import Tz.Ledger.Whole

/-!
A `Shared` is freed by its count, and the ledger is told that it is freed by luck. This
file proves that the one is a case of the other.

`Commons` tells a `Shared` to the ledger so: the holders are blocks without parts, and
what they hold in common is an item of the pool of its class. When a holder is no more,
the ledger is told only that some items of the pool may be taken out and freed (`sweep`:
a loop of branches the check does not read). And a look into a `Shared` is told as a look
at some item of the pool. The ledger lets a program pass only when it is safe whichever
items go and whichever item is looked at.

The real program leaves nothing to luck. It knows of every holder what it holds; it frees
a content when its last holder is no more, at once, and never before; and a look through a
holder goes to what that holder holds. Here that program is written down (`real`), and the
claim is proved (`real_told`): every run of the real program is a run of the code the
ledger was told, for some luck, and on that run a holder that is alive always finds what
it holds in the pool. So what the ledger proves of the code it was told is true of the
real program: of one function (`pooled_is_clean`, from `allowed_is_clean`) and of a whole
program with blocks, functions and calls (`plan_is_clean`, from `program_is_clean`).

What the real program is taken to be: its other code does not take a content out of the
pool while a holder of it is alive (a run that does is no run of a real program, and stops
here). There is one pool: one class of `Shared`.
-/

namespace Tz.Ledger.Pools

open Tz.Ledger

/-- The luck of a step where the real program has no choice to make. -/
def plain : Luck := { count := 0, index := 0, goes := fun _ => false }

/-- A luck, and the luck that follows it. -/
def cons (first : Luck) (rest : Nat → Luck) : Nat → Luck
  | 0 => first
  | i + 1 => rest i

/-- What the real program knows and the machine of the ledger does not: which block is the
pool, and of every holder what it holds. -/
structure Pond where
  pool : Blk
  held : List (Blk × Blk)

/-- What the holder holds. -/
def content : List (Blk × Blk) → Blk → Option Blk
  | [], _ => none
  | (h, c) :: rest, holder => if h = holder then some c else content rest holder

/-- A holder that is alive holds the content. -/
def Pond.wanted (g : Pond) (m : Machine) (c : Blk) : Bool :=
  g.held.any fun pair => pair.2 == c && m.alive pair.1

/-- What every alive holder holds is in the pool. -/
def Pond.Tied (g : Pond) (m : Machine) : Prop :=
  ∀ pair ∈ g.held, m.alive pair.1 = true → pair.2 ∈ m.cells g.pool 0

def Pond.tied (g : Pond) (m : Machine) : Bool :=
  g.held.all fun pair => !m.alive pair.1 || (m.cells g.pool 0).contains pair.2

/-- Where the first block that passes the test is. -/
def spot (p : Blk → Bool) : List Blk → Option Nat
  | [] => none
  | x :: rest => if p x then some 0 else (spot p rest).map (· + 1)

/-- The code of a program with a pool. -/
inductive Prog where
  | act (a : Act)
  | skip
  | seq (first second : Prog)
  | either (yes no : Prog)
  | stop
  | leave
  | loop (body : Prog)
  | test (r : Nat) (empty full : Prog)
  | call (f : Nat) (args : List Nat) (into : Nat)
  | callAny (among : List Nat) (args : List Nat) (into : Nat)
  /-- The block in `h` is a holder of the content in `t` from now on: a new `Shared`, or
  one more holder of one. -/
  | hold (h t : Nat)
  /-- A look into the `Shared` the holder in `h` holds; `p` holds the pool. -/
  | enter (p h r : Nat)
  /-- A holder may have gone: what no alive holder holds any more is taken out of the pool
  and freed. `t` is a register for the block that goes. -/
  | sweep (p t : Nat) (shape : Shape)

/-- One round of what the ledger is told of a sweep: an item of the pool goes, or none. -/
def round (p t : Nat) (shape : Shape) : Code :=
  .either (.seq (.act (.take t p 0)) (.act (.drop t shape))) .skip

/-- The code as the ledger is told it. -/
def Prog.told : Prog → Code
  | .act a => .act a
  | .skip => .skip
  | .seq first second => .seq first.told second.told
  | .either yes no => .either yes.told no.told
  | .stop => .stop
  | .leave => .leave
  | .loop body => .loop body.told
  | .test r empty full => .test r empty.told full.told
  | .call f args into => .call f args into
  | .callAny among args into => .callAny among args into
  | .hold _ _ => .skip
  | .enter p h r => .seq (.act (.read h)) (.act (.item r p 0))
  | .sweep p t shape => .loop (round p t shape)

/-- How a piece of the real program ended. -/
inductive Out where
  | error
  | stopped
  | left (m : Machine) (luck : Nat → Luck) (g : Pond)
  | fell (m : Machine) (luck : Nat → Luck) (g : Pond)

/-- The same end, of code that leaves the luck `tail`. -/
def Out.ended (tail : Nat → Luck) : Out → Ended
  | .error => .error
  | .stopped => .stopped
  | .left m _ _ => .left m tail
  | .fell m _ _ => .fell m tail

def Out.Tied : Out → Prop
  | .left m _ g => g.Tied m
  | .fell m _ g => g.Tied m
  | _ => True

/-- How a call of the real program ended. -/
inductive Back where
  | error
  | stopped
  | back (m : Machine) (result : Val) (luck : Nat → Luck) (g : Pond)

/-- The same end, of a call that leaves the luck `tail`. -/
def Back.called (tail : Nat → Luck) : Back → Called
  | .error => .error
  | .stopped => .stopped
  | .back m result _ _ => .back m result tail

def Back.Tied : Back → Prop
  | .back m _ _ g => g.Tied m
  | _ => True

/-- What the functions of the real program do when they are called. -/
abbrev Reals := Nat → List Val → Pond → (Nat → Luck) → Machine → Back

/-- A real program that calls nothing. -/
def Reals.none : Reals := fun _ _ _ _ _ => .stopped

/-- The real sweep: while the pool holds a content that no alive holder holds, the first
such is taken out and freed. -/
def swept (g : Pond) (p t : Nat) (shape : Shape) : Nat → Machine → Step
  | 0, m => .next m
  | fuel + 1, m =>
    match spot (fun c => !g.wanted m c) (m.cells g.pool 0) with
    | none => .next m
    | some k =>
      match m.step { plain with index := k } (.take t p 0) with
      | .next taken =>
        match taken.step plain (.drop t shape) with
        | .next freed => swept g p t shape fuel freed
        | .stop => .stop
        | .error => .error
      | .stop => .stop
      | .error => .error

def realRounds (body : Pond → (Nat → Luck) → Machine → Out) :
    Nat → Pond → (Nat → Luck) → Machine → Out
  | 0, g, luck, m => .fell m luck g
  | count + 1, g, luck, m =>
    match body g luck m with
    | .fell after left held => realRounds body count held left after
    | other => other

/-- The look of the real program: at what the holder holds. When that is not in the pool
any more, the program reads memory that was freed. -/
def entered (g : Pond) (p r : Nat) (luck : Nat → Luck) (m : Machine) (holder : Blk) : Out :=
  match content g.held holder with
  | none => .stopped
  | some held =>
    match spot (fun c => c == held) (m.cells g.pool 0) with
    | none => .error
    | some k =>
      match m.step { plain with index := k } (.item r p 0) with
      | .next after => .fell after luck g
      | .stop => .stopped
      | .error => .error

/-- The real program. Its own code runs as the machine runs it; a run in which that code
takes out of the pool what an alive holder holds is no run of a real program. -/
def real (reals : Reals) : Prog → Pond → (Nat → Luck) → Machine → Out
  | .act a, g, luck, m =>
    match m.step (luck 0) a with
    | .next after => if g.tied after then .fell after (fun i => luck (i + 1)) g else .stopped
    | .stop => .stopped
    | .error => .error
  | .skip, g, luck, m => .fell m luck g
  | .seq first second, g, luck, m =>
    match real reals first g luck m with
    | .fell after left held => real reals second held left after
    | other => other
  | .either yes no, g, luck, m =>
    if (luck 0).yes then real reals yes g (fun i => luck (i + 1)) m
    else real reals no g (fun i => luck (i + 1)) m
  | .stop, _, _, _ => .stopped
  | .leave, g, luck, m => .left m luck g
  | .loop body, g, luck, m => realRounds (real reals body) (luck 0).count g (fun i => luck (i + 1)) m
  | .test r empty full, g, luck, m =>
    match m.reg r with
    | .null => real reals empty g luck m
    | _ => real reals full g luck m
  | .call f args into, g, luck, m =>
    match reals f (args.map m.reg) g luck m with
    | .back after result left held =>
      .fell { after with reg := fun x => if x = into then result else m.reg x } left held
    | .stopped => .stopped
    | .error => .error
  | .callAny among args into, g, luck, m =>
    match among[(luck 0).index]? with
    | some f =>
      match reals f (args.map m.reg) g (fun i => luck (i + 1)) m with
      | .back after result left held =>
        .fell { after with reg := fun x => if x = into then result else m.reg x } left held
      | .stopped => .stopped
      | .error => .error
    | none => .stopped
  | .hold h t, g, luck, m =>
    match m.reg h with
    | .ptr holder =>
      match m.reg t with
      | .ptr held =>
        if (m.cells g.pool 0).contains held then
          .fell m luck { g with held := (holder, held) :: g.held }
        else .stopped
      | _ => .stopped
    | _ => .stopped
  | .enter p h r, g, luck, m =>
    match m.step plain (.read h) with
    | .next _ =>
      match m.reg h with
      | .ptr holder =>
        match m.reg p with
        | .ptr pool => if pool = g.pool then entered g p r luck m holder else .stopped
        | _ => .stopped
      | _ => .stopped
    | .stop => .stopped
    | .error => .error
  | .sweep p t shape, g, luck, m =>
    match swept g p t shape (m.cells g.pool 0).length m with
    | .next after => .fell after luck g
    | .stop => .stopped
    | .error => .error

/-! Small facts. -/

theorem tied_iff {g : Pond} {m : Machine} : g.tied m = true ↔ g.Tied m := by
  unfold Pond.tied Pond.Tied
  simp only [List.all_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem]
  constructor
  · intro all pair among alive
    rcases all pair among with dead | inside
    · rw [alive] at dead
      cases dead
    · exact inside
  · intro tied pair among
    cases alive : m.alive pair.1 with
    | false => exact .inl rfl
    | true => exact .inr (tied pair among alive)

theorem spot_some {p : Blk → Bool} : ∀ {l : List Blk} {k : Nat}, spot p l = some k →
    k < l.length ∧ ∃ x, l[k]? = some x ∧ p x = true
  | [], k, found => by simp [spot] at found
  | x :: rest, k, found => by
    unfold spot at found
    by_cases here : p x = true
    · rw [if_yes here] at found
      cases found
      exact ⟨Nat.succ_pos _, x, rfl, here⟩
    · rw [if_no here] at found
      cases later : spot p rest with
      | none => simp [later] at found
      | some j =>
        simp only [later, Option.map_some, Option.some.injEq] at found
        subst found
        obtain ⟨low, y, at_j, passes⟩ := spot_some later
        exact ⟨Nat.succ_lt_succ low, y, by simpa using at_j, passes⟩

theorem spot_mem {p : Blk → Bool} : ∀ {l : List Blk} {x : Blk}, x ∈ l → p x = true →
    ∃ k, spot p l = some k
  | [], _, among, _ => by simp at among
  | y :: rest, x, among, passes => by
    unfold spot
    by_cases here : p y = true
    · exact ⟨0, by rw [if_yes here]⟩
    · rw [if_no here]
      rcases List.mem_cons.mp among with first | later
      · rw [first] at passes
        exact absurd passes here
      · obtain ⟨k, found⟩ := spot_mem later passes
        exact ⟨k + 1, by rw [found]; rfl⟩

theorem content_mem : ∀ {held : List (Blk × Blk)} {holder c : Blk},
    content held holder = some c → (holder, c) ∈ held
  | [], _, _, found => by simp [content] at found
  | (h, d) :: rest, holder, c, found => by
    unfold content at found
    by_cases here : h = holder
    · rw [if_yes here] at found
      cases found
      rw [here]
      exact List.mem_cons_self
    · rw [if_no here] at found
      exact List.mem_cons_of_mem _ (content_mem found)

/-- What a take does: one cell of the part goes, and the register gets its address. -/
theorem take_next {m taken : Machine} {luck : Luck} {t p : Nat}
    (went : m.step luck (.take t p 0) = .next taken) :
    ∃ b x, (m.cells b 0)[luck.index % (m.cells b 0).length]? = some x ∧
      taken = (m.write b 0 ((m.cells b 0).erase x)).set t (.ptr x) := by
  simp only [Machine.step] at went
  cases part : m.part p 0 with
  | none => simp [part] at went
  | some b =>
    simp only [part] at went
    cases picked : (m.cells b 0)[luck.index % (m.cells b 0).length]? with
    | none => simp [picked] at went
    | some x =>
      simp only [picked, Step.next.injEq] at went
      exact ⟨b, x, picked, went.symm⟩

/-- Freeing changes no cell and brings no block to life. -/
theorem drop_next {m freed : Machine} {luck : Luck} {t : Nat} {shape : Shape}
    (went : m.step luck (.drop t shape) = .next freed) :
    freed.cells = m.cells ∧ ∀ y, freed.alive y = true → m.alive y = true := by
  simp only [Machine.step] at went
  cases target : m.target t with
  | none => simp [target] at went
  | some b =>
    simp only [target] at went
    cases freeing : freeTree m.cells m.size luck.deep shape b m.alive with
    | bad => simp [freeing] at went
    | deep => simp [freeing] at went
    | ok alive =>
      simp only [freeing, Step.next.injEq] at went
      subst went
      exact ⟨rfl, Insides.freeTree_less freeing⟩

theorem item_next {m after : Machine} {luck : Luck} {r p : Nat}
    (went : m.step luck (.item r p 0) = .next after) :
    after.alive = m.alive ∧ after.cells = m.cells := by
  simp only [Machine.step] at went
  cases part : m.part p 0 with
  | none => simp [part] at went
  | some b =>
    simp only [part] at went
    cases picked : (m.cells b 0)[luck.index]? with
    | none => simp [picked] at went
    | some x =>
      simp only [picked, Step.next.injEq] at went
      subst went
      exact ⟨rfl, rfl⟩

theorem read_next {m same : Machine} {luck : Luck} {h : Nat}
    (went : m.step luck (.read h) = .next same) : same = m ∧ ∃ b, m.target h = some b := by
  simp only [Machine.step] at went
  cases target : m.target h with
  | none => simp [target] at went
  | some b =>
    simp only [target, Step.next.injEq] at went
    exact ⟨went.symm, b, rfl⟩

/-! The sweep. -/

/-- After a sweep of the real program an alive holder still finds what it holds in the
pool: only what no alive holder held went. -/
theorem swept_tied (g : Pond) (p t : Nat) (shape : Shape) :
    ∀ (fuel : Nat) (m after : Machine), g.Tied m → swept g p t shape fuel m = .next after →
      g.Tied after
  | 0, m, after, tied, went => by
    simp only [swept, Step.next.injEq] at went
    subst went
    exact tied
  | fuel + 1, m, after, tied, went => by
    unfold swept at went
    cases found : spot (fun c => !g.wanted m c) (m.cells g.pool 0) with
    | none =>
      simp only [found, Step.next.injEq] at went
      subst went
      exact tied
    | some k =>
      simp only [found] at went
      cases took : m.step { plain with index := k } (.take t p 0) with
      | stop => simp [took] at went
      | error => simp [took] at went
      | next taken =>
        simp only [took] at went
        cases dropped : taken.step plain (.drop t shape) with
        | stop => simp [dropped] at went
        | error => simp [dropped] at went
        | next freed =>
          simp only [dropped] at went
          refine swept_tied g p t shape fuel freed after ?_ went
          obtain ⟨b, x, picked, is⟩ := take_next took
          obtain ⟨same_cells, fewer⟩ := drop_next dropped
          obtain ⟨low, y, at_k, orphan⟩ := spot_some found
          intro pair among alive
          have was_alive : m.alive pair.1 = true := by
            have before := fewer pair.1 alive
            rw [is] at before
            exact before
          have inside := tied pair among was_alive
          rw [same_cells, is]
          show pair.2 ∈ (if g.pool = b ∧ 0 = 0 then (m.cells b 0).erase x else m.cells g.pool 0)
          by_cases here : g.pool = b
          · rw [if_yes ⟨here, rfl⟩]
            rw [here] at inside at_k low
            have index : k % (m.cells b 0).length = k := Nat.mod_eq_of_lt low
            have same : x = y := by
              have at_x : (m.cells b 0)[k]? = some x := by
                have told := picked
                simp only [index] at told
                exact told
              rw [at_k] at at_x
              exact (Option.some.inj at_x).symm
            have other : pair.2 ≠ x := by
              intro is_x
              have wanted : g.wanted m y = true := by
                unfold Pond.wanted
                exact List.any_eq_true.mpr ⟨pair, among, by simp [is_x, same, was_alive]⟩
              rw [wanted] at orphan
              cases orphan
            exact (List.mem_erase_of_ne other).mpr inside
          · rw [if_no (fun both => here both.1)]
            exact inside

theorem exec_act (calls : Calls) (a : Act) (first : Luck) (rest : Nat → Luck) (m : Machine) :
    exec calls (.act a) (cons first rest) m =
      match m.step first a with
      | .next after => .fell after rest
      | .stop => .stopped
      | .error => .error := rfl

/-- One round of the told sweep, with the luck that takes the cell `k` out. -/
theorem round_run (calls : Calls) (p t : Nat) (shape : Shape) (k : Nat) (rest : Nat → Luck) (m : Machine) :
    exec calls (round p t shape)
        (cons plain (cons { plain with index := k } (cons plain rest))) m =
      match m.step { plain with index := k } (.take t p 0) with
      | .next taken =>
        match taken.step plain (.drop t shape) with
        | .next freed => .fell freed rest
        | .stop => .stopped
        | .error => .error
      | .stop => .stopped
      | .error => .error := by
  show (match exec calls (.act (.take t p 0))
      (cons { plain with index := k } (cons plain rest)) m with
    | .fell after left => exec calls (.act (.drop t shape)) left after
    | other => other) = _
  rw [exec_act]
  cases m.step { plain with index := k } (.take t p 0) with
  | stop => rfl
  | error => rfl
  | next taken =>
    show exec calls (.act (.drop t shape)) (cons plain rest) taken = _
    rw [exec_act]

/-- A sweep of the real program is some number of rounds of the sweep the ledger was told,
with some luck. -/
theorem swept_told (calls : Calls) (g : Pond) (p t : Nat) (shape : Shape) (tail : Nat → Luck) :
    ∀ (fuel : Nat) (m : Machine),
      ∃ count told, rounds (exec calls (round p t shape)) count told m =
        match swept g p t shape fuel m with
        | .next after => .fell after tail
        | .stop => .stopped
        | .error => .error
  | 0, m => ⟨0, tail, rfl⟩
  | fuel + 1, m => by
    unfold swept
    cases found : spot (fun c => !g.wanted m c) (m.cells g.pool 0) with
    | none => exact ⟨0, tail, rfl⟩
    | some k =>
      simp only []
      cases took : m.step { plain with index := k } (.take t p 0) with
      | stop =>
        refine ⟨1, cons plain (cons { plain with index := k } (cons plain tail)), ?_⟩
        simp only [rounds, round_run, took]
      | error =>
        refine ⟨1, cons plain (cons { plain with index := k } (cons plain tail)), ?_⟩
        simp only [rounds, round_run, took]
      | next taken =>
        simp only []
        cases dropped : taken.step plain (.drop t shape) with
        | stop =>
          refine ⟨1, cons plain (cons { plain with index := k } (cons plain tail)), ?_⟩
          simp only [rounds, round_run, took, dropped]
        | error =>
          refine ⟨1, cons plain (cons { plain with index := k } (cons plain tail)), ?_⟩
          simp only [rounds, round_run, took, dropped]
        | next freed =>
          obtain ⟨count, later, ran⟩ := swept_told calls g p t shape tail fuel freed
          refine ⟨count + 1, cons plain (cons { plain with index := k } (cons plain later)), ?_⟩
          simp only [rounds, round_run, took, dropped]
          exact ran

/-! The whole code. -/

theorem exec_either (calls : Calls) (yes no : Code) (first : Luck) (rest : Nat → Luck) (m : Machine) :
    exec calls (.either yes no) (cons first rest) m =
      if first.yes then exec calls yes rest m else exec calls no rest m := rfl

theorem exec_loop (calls : Calls) (body : Code) (first : Luck) (rest : Nat → Luck) (m : Machine) :
    exec calls (.loop body) (cons first rest) m =
      rounds (exec calls body) first.count rest m := rfl

theorem exec_seq (calls : Calls) (first second : Code) (luck : Nat → Luck) (m : Machine) :
    exec calls (.seq first second) luck m =
      match exec calls first luck m with
      | .fell after left => exec calls second left after
      | other => other := rfl

/-- The functions of the real program do what the told ones do with some luck, and keep
what every alive holder holds in the pool. -/
def Agree (calls : Calls) (reals : Reals) : Prop :=
  ∀ f args g luck m tail out, g.Tied m → reals f args g luck m = out →
    out = .stopped ∨ ∃ told, calls f args told m = out.called tail ∧ out.Tied

theorem agree_none : Agree Calls.none Reals.none :=
  fun _ _ _ _ _ _ _ _ is => .inl is.symm

/-- What a piece of the real program comes to is what the told code comes to with some
luck, or the run is no run of a real program. -/
def Told (calls : Calls) (prog : Prog) (m : Machine) (tail : Nat → Luck) (out : Out) : Prop :=
  out = .stopped ∨ ∃ told, exec calls prog.told told m = out.ended tail ∧ out.Tied

/-- The rounds of a loop. -/
theorem rounds_told (calls : Calls) (reals : Reals) (body : Prog)
    (step : ∀ g luck m tail out, g.Tied m → real reals body g luck m = out →
      Told calls body m tail out) :
    ∀ (count : Nat) (g : Pond) (luck : Nat → Luck) (m : Machine) (tail : Nat → Luck) (out : Out),
      g.Tied m → realRounds (real reals body) count g luck m = out →
      out = .stopped ∨ ∃ told,
        rounds (exec calls body.told) count told m = out.ended tail ∧ out.Tied
  | 0, g, luck, m, tail, out, tied, is => by
    simp only [realRounds] at is
    subst is
    exact .inr ⟨tail, rfl, tied⟩
  | count + 1, g, luck, m, tail, out, tied, is => by
    unfold realRounds at is
    cases first : real reals body g luck m with
    | fell after left held =>
      simp only [first] at is
      have tied_after : held.Tied after := by
        rcases step g luck m tail _ tied first with stopped | ⟨_, _, kept⟩
        · cases stopped
        · exact kept
      rcases rounds_told calls reals body step count held left after tail out tied_after is with
        stopped | ⟨later, ran, kept⟩
      · exact .inl stopped
      · rcases step g luck m later _ tied first with stopped | ⟨told, ran_first, _⟩
        · cases stopped
        · refine .inr ⟨told, ?_, kept⟩
          simp only [rounds, ran_first, Out.ended]
          exact ran
    | error =>
      simp only [first] at is
      subst is
      rcases step g luck m tail _ tied first with stopped | ⟨told, ran, _⟩
      · cases stopped
      · exact .inr ⟨told, by simp only [rounds, ran, Out.ended], trivial⟩
    | stopped =>
      simp only [first] at is
      subst is
      exact .inl rfl
    | left after left held =>
      simp only [first] at is
      subst is
      rcases step g luck m tail _ tied first with stopped | ⟨told, ran, kept⟩
      · cases stopped
      · exact .inr ⟨told, by simp only [rounds, ran, Out.ended], kept⟩

/-- The claim: every run of the real program, which frees what a `Shared` holds when its
last holder is no more, is a run of the code the ledger was told, with some luck; and at
its end an alive holder still finds what it holds in the pool. -/
theorem real_told (calls : Calls) (reals : Reals) (called : Agree calls reals) (prog : Prog) :
    ∀ (g : Pond) (luck : Nat → Luck) (m : Machine) (tail : Nat → Luck) (out : Out),
      g.Tied m → real reals prog g luck m = out → Told calls prog m tail out := by
  induction prog with
  | act a =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases went : m.step (luck 0) a with
    | error =>
      simp only [went] at is
      subst is
      refine .inr ⟨cons (luck 0) tail, ?_, trivial⟩
      show exec calls (.act a) (cons (luck 0) tail) m = _
      rw [exec_act, went]
      rfl
    | stop =>
      simp only [went] at is
      subst is
      exact .inl rfl
    | next after =>
      simp only [went] at is
      by_cases fine : g.tied after = true
      · rw [if_yes fine] at is
        subst is
        refine .inr ⟨cons (luck 0) tail, ?_, tied_iff.mp fine⟩
        show exec calls (.act a) (cons (luck 0) tail) m = _
        rw [exec_act, went]
        rfl
      · rw [if_no fine] at is
        subst is
        exact .inl rfl
  | skip =>
    intro g luck m tail out tied is
    simp only [real] at is
    subst is
    exact .inr ⟨tail, rfl, tied⟩
  | seq first second first_told second_told =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases ran_first : real reals first g luck m with
    | fell after left held =>
      simp only [ran_first] at is
      have tied_after : held.Tied after := by
        rcases first_told g luck m tail _ tied ran_first with stopped | ⟨_, _, kept⟩
        · cases stopped
        · exact kept
      rcases second_told held left after tail out tied_after is with stopped | ⟨later, ran, kept⟩
      · exact .inl stopped
      · rcases first_told g luck m later _ tied ran_first with stopped | ⟨told, ran_told, _⟩
        · cases stopped
        · refine .inr ⟨told, ?_, kept⟩
          show exec calls (.seq first.told second.told) told m = _
          rw [exec_seq, ran_told]
          exact ran
    | error =>
      simp only [ran_first] at is
      subst is
      rcases first_told g luck m tail _ tied ran_first with stopped | ⟨told, ran, _⟩
      · cases stopped
      · refine .inr ⟨told, ?_, trivial⟩
        show exec calls (.seq first.told second.told) told m = _
        rw [exec_seq, ran]
        rfl
    | stopped =>
      simp only [ran_first] at is
      subst is
      exact .inl rfl
    | left after left held =>
      simp only [ran_first] at is
      subst is
      rcases first_told g luck m tail _ tied ran_first with stopped | ⟨told, ran, kept⟩
      · cases stopped
      · refine .inr ⟨told, ?_, kept⟩
        show exec calls (.seq first.told second.told) told m = _
        rw [exec_seq, ran]
        rfl
  | either yes no yes_told no_told =>
    intro g luck m tail out tied is
    simp only [real] at is
    by_cases way : (luck 0).yes = true
    · rw [if_yes way] at is
      rcases yes_told g _ m tail out tied is with stopped | ⟨told, ran, kept⟩
      · exact .inl stopped
      · refine .inr ⟨cons (luck 0) told, ?_, kept⟩
        show exec calls (.either yes.told no.told) (cons (luck 0) told) m = _
        rw [exec_either, if_yes way]
        exact ran
    · rw [if_no way] at is
      rcases no_told g _ m tail out tied is with stopped | ⟨told, ran, kept⟩
      · exact .inl stopped
      · refine .inr ⟨cons (luck 0) told, ?_, kept⟩
        show exec calls (.either yes.told no.told) (cons (luck 0) told) m = _
        rw [exec_either, if_no way]
        exact ran
  | stop =>
    intro g luck m tail out tied is
    simp only [real] at is
    subst is
    exact .inl rfl
  | leave =>
    intro g luck m tail out tied is
    simp only [real] at is
    subst is
    exact .inr ⟨tail, rfl, tied⟩
  | loop body body_told =>
    intro g luck m tail out tied is
    simp only [real] at is
    rcases rounds_told calls reals body body_told (luck 0).count g _ m tail out tied is with
      stopped | ⟨told, ran, kept⟩
    · exact .inl stopped
    · refine .inr ⟨cons (luck 0) told, ?_, kept⟩
      show exec calls (.loop body.told) (cons (luck 0) told) m = _
      rw [exec_loop]
      exact ran
  | test r empty full empty_told full_told =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases value : m.reg r with
    | null =>
      simp only [value] at is
      rcases empty_told g luck m tail out tied is with stopped | ⟨told, ran, kept⟩
      · exact .inl stopped
      · refine .inr ⟨told, ?_, kept⟩
        show exec calls (.test r empty.told full.told) told m = _
        simp only [exec, value]
        exact ran
    | plain =>
      simp only [value] at is
      rcases full_told g luck m tail out tied is with stopped | ⟨told, ran, kept⟩
      · exact .inl stopped
      · refine .inr ⟨told, ?_, kept⟩
        show exec calls (.test r empty.told full.told) told m = _
        simp only [exec, value]
        exact ran
    | ptr b =>
      simp only [value] at is
      rcases full_told g luck m tail out tied is with stopped | ⟨told, ran, kept⟩
      · exact .inl stopped
      · refine .inr ⟨told, ?_, kept⟩
        show exec calls (.test r empty.told full.told) told m = _
        simp only [exec, value]
        exact ran
  | call f args into =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases back : reals f (args.map m.reg) g luck m with
    | error =>
      simp only [back] at is
      subst is
      rcases called f _ g luck m tail _ tied back with stopped | ⟨told, ran, _⟩
      · cases stopped
      · refine .inr ⟨told, ?_, trivial⟩
        show exec calls (.call f args into) told m = _
        simp only [exec, ran, Back.called]
        rfl
    | stopped =>
      simp only [back] at is
      subst is
      exact .inl rfl
    | back after result left held =>
      simp only [back] at is
      subst is
      rcases called f _ g luck m tail _ tied back with stopped | ⟨told, ran, kept⟩
      · cases stopped
      · refine .inr ⟨told, ?_, kept⟩
        show exec calls (.call f args into) told m = _
        simp only [exec, ran, Back.called]
        rfl
  | callAny among args into =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases chosen : among[(luck 0).index]? with
    | none =>
      simp only [chosen] at is
      subst is
      exact .inl rfl
    | some f =>
      simp only [chosen] at is
      cases back : reals f (args.map m.reg) g (fun i => luck (i + 1)) m with
      | error =>
        simp only [back] at is
        subst is
        rcases called f _ g _ m tail _ tied back with stopped | ⟨told, ran, _⟩
        · cases stopped
        · refine .inr ⟨cons (luck 0) told, ?_, trivial⟩
          show exec calls (.callAny among args into) (cons (luck 0) told) m = _
          simp only [exec, cons, chosen]
          show (match calls f (args.map m.reg) told m with
            | .back after result left =>
              Ended.fell { after with reg := fun x => if x = into then result else m.reg x } left
            | .stopped => .stopped
            | .error => .error) = _
          rw [ran]
          rfl
      | stopped =>
        simp only [back] at is
        subst is
        exact .inl rfl
      | back after result left held =>
        simp only [back] at is
        subst is
        rcases called f _ g _ m tail _ tied back with stopped | ⟨told, ran, kept⟩
        · cases stopped
        · refine .inr ⟨cons (luck 0) told, ?_, kept⟩
          show exec calls (.callAny among args into) (cons (luck 0) told) m = _
          simp only [exec, cons, chosen]
          show (match calls f (args.map m.reg) told m with
            | .back after result left =>
              Ended.fell { after with reg := fun x => if x = into then result else m.reg x } left
            | .stopped => .stopped
            | .error => .error) = _
          rw [ran]
          rfl
  | hold h t =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases holder_is : m.reg h with
    | null =>
      simp only [holder_is] at is
      subst is
      exact .inl rfl
    | plain =>
      simp only [holder_is] at is
      subst is
      exact .inl rfl
    | ptr holder =>
      simp only [holder_is] at is
      cases held_is : m.reg t with
      | null =>
        simp only [held_is] at is
        subst is
        exact .inl rfl
      | plain =>
        simp only [held_is] at is
        subst is
        exact .inl rfl
      | ptr held =>
        simp only [held_is] at is
        by_cases inside : (m.cells g.pool 0).contains held = true
        · rw [if_yes inside] at is
          subst is
          refine .inr ⟨tail, rfl, ?_⟩
          intro pair among alive
          rcases List.mem_cons.mp among with first | later
          · subst first
            simpa using inside
          · exact tied pair later alive
        · rw [if_no inside] at is
          subst is
          exact .inl rfl
  | enter p h r =>
    intro g luck m tail out tied is
    simp only [real] at is
    cases reading : m.step plain (.read h) with
    | error =>
      simp only [reading] at is
      subst is
      refine .inr ⟨cons plain tail, ?_, trivial⟩
      show exec calls (.seq (.act (.read h)) (.act (.item r p 0))) (cons plain tail) m = _
      rw [exec_seq, exec_act, reading]
      rfl
    | stop =>
      simp only [reading] at is
      subst is
      exact .inl rfl
    | next same =>
      simp only [reading] at is
      obtain ⟨is_same, b, target⟩ := read_next reading
      rw [is_same] at reading
      cases holder_is : m.reg h with
      | null =>
        simp only [holder_is] at is
        subst is
        exact .inl rfl
      | plain =>
        simp only [holder_is] at is
        subst is
        exact .inl rfl
      | ptr holder =>
        simp only [holder_is] at is
        cases pool_is : m.reg p with
        | null =>
          simp only [pool_is] at is
          subst is
          exact .inl rfl
        | plain =>
          simp only [pool_is] at is
          subst is
          exact .inl rfl
        | ptr pool =>
          simp only [pool_is] at is
          by_cases here : pool = g.pool
          · rw [if_yes here] at is
            unfold entered at is
            cases known : content g.held holder with
            | none =>
              simp only [known] at is
              subst is
              exact .inl rfl
            | some held =>
              simp only [known] at is
              have alive : m.alive holder = true := by
                unfold Machine.target at target
                simp only [holder_is] at target
                by_cases lives : m.alive holder = true
                · exact lives
                · rw [if_no lives] at target
                  cases target
              have inside := tied (holder, held) (content_mem known) alive
              obtain ⟨k, found⟩ := spot_mem (p := fun c => c == held) inside (by simp)
              simp only [found] at is
              cases looked : m.step { plain with index := k } (.item r p 0) with
              | error =>
                simp only [looked] at is
                subst is
                refine .inr ⟨cons plain (cons { plain with index := k } tail), ?_, trivial⟩
                show exec calls (.seq (.act (.read h)) (.act (.item r p 0)))
                  (cons plain (cons { plain with index := k } tail)) m = _
                rw [exec_seq, exec_act, reading]
                show exec calls (.act (.item r p 0)) (cons { plain with index := k } tail) m = _
                rw [exec_act, looked]
                rfl
              | stop =>
                simp only [looked] at is
                subst is
                exact .inl rfl
              | next after =>
                simp only [looked] at is
                subst is
                obtain ⟨same_alive, same_cells⟩ := item_next looked
                refine .inr ⟨cons plain (cons { plain with index := k } tail), ?_, ?_⟩
                · show exec calls (.seq (.act (.read h)) (.act (.item r p 0)))
                    (cons plain (cons { plain with index := k } tail)) m = _
                  rw [exec_seq, exec_act, reading]
                  show exec calls (.act (.item r p 0))
                    (cons { plain with index := k } tail) m = _
                  rw [exec_act, looked]
                  rfl
                · intro pair among lives
                  show pair.2 ∈ after.cells g.pool 0
                  rw [same_cells]
                  rw [same_alive] at lives
                  exact tied pair among lives
          · rw [if_no here] at is
            subst is
            exact .inl rfl
  | sweep p t shape =>
    intro g luck m tail out tied is
    simp only [real] at is
    obtain ⟨count, later, ran⟩ := swept_told calls g p t shape tail (m.cells g.pool 0).length m
    cases went : swept g p t shape (m.cells g.pool 0).length m with
    | stop =>
      simp only [went] at is
      subst is
      exact .inl rfl
    | error =>
      simp only [went] at is ran
      subst is
      refine .inr ⟨cons { plain with count := count } later, ?_, trivial⟩
      show exec calls (.loop (round p t shape)) (cons { plain with count := count } later) m = _
      rw [exec_loop]
      exact ran
    | next after =>
      simp only [went] at is ran
      subst is
      refine .inr ⟨cons { plain with count := count } later, ?_,
        swept_tied g p t shape _ m after tied went⟩
      show exec calls (.loop (round p t shape)) (cons { plain with count := count } later) m = _
      rw [exec_loop]
      exact ran

/-- No memory error, and no block alive at the end. -/
def Out.Clean : Out → Prop
  | .error => False
  | .stopped => True
  | .left m _ _ => ∀ x, m.alive x = false
  | .fell m _ _ => ∀ x, m.alive x = false

/-- The claim for a program the ledger lets pass: the real program, which frees by the
counts, makes no memory error and leaves no block alive. In particular a look through an
alive holder never finds its content gone. -/
theorem pooled_is_clean (prog : Prog) (allowed : allows prog.told = true) (pool : Blk)
    (luck : Nat → Luck) : (real Reals.none prog ⟨pool, []⟩ luck .initial).Clean := by
  have empty : (⟨pool, []⟩ : Pond).Tied .initial := by
    intro pair among
    simp at among
  rcases real_told Calls.none Reals.none agree_none prog ⟨pool, []⟩ luck .initial luck _ empty
      rfl with stopped | ⟨told, ran, _⟩
  · rw [stopped]
    trivial
  · have clean := allowed_is_clean prog.told allowed told
    rw [ran] at clean
    cases out : real Reals.none prog ⟨pool, []⟩ luck .initial with
    | error => simp [out, Out.ended, Ended.Clean] at clean
    | stopped => trivial
    | left m left g =>
      simp only [out, Out.ended, Ended.Clean] at clean
      exact clean
    | fell m left g =>
      simp only [out, Out.ended, Ended.Clean] at clean
      exact clean

/-! Whole programs: blocks with jumps, functions, calls. -/

/-- A block of a function of the real program. -/
structure Piece where
  body : Prog
  exit : Exit

def Piece.told (piece : Piece) : Block := { body := piece.body.told, exit := piece.exit }

/-- Runs the blocks of a function of the real program from one of them. -/
def walked (reals : Reals) (graph : List Piece) :
    Nat → Nat → Pond → (Nat → Luck) → Machine → Out
  | 0, _, _, _, _ => .stopped
  | fuel + 1, here, g, luck, m =>
    match graph[here]? with
    | none => .stopped
    | some block =>
      match real reals block.body g luck m with
      | .fell after left held =>
        match block.exit with
        | .jump next => walked reals graph fuel next held left after
        | .branch yes no =>
          if (left 0).yes then walked reals graph fuel yes held (fun i => left (i + 1)) after
          else walked reals graph fuel no held (fun i => left (i + 1)) after
        | .test r empty full =>
          match after.reg r with
          | .null => walked reals graph fuel empty held left after
          | _ => walked reals graph fuel full held left after
        | .leave => .left after left held
        | .stop => .stopped
      | other => other

theorem walked_told (calls : Calls) (reals : Reals) (called : Agree calls reals)
    (graph : List Piece) :
    ∀ (fuel here : Nat) (g : Pond) (luck : Nat → Luck) (m : Machine) (tail : Nat → Luck)
      (out : Out), g.Tied m → walked reals graph fuel here g luck m = out →
      out = .stopped ∨ ∃ told,
        Graph.walk calls (graph.map Piece.told) fuel here told m = out.ended tail ∧ out.Tied
  | 0, here, g, luck, m, tail, out, tied, is => by
    simp only [walked] at is
    exact .inl is.symm
  | fuel + 1, here, g, luck, m, tail, out, tied, is => by
    unfold walked at is
    cases at_here : graph[here]? with
    | none =>
      simp only [at_here] at is
      exact .inl is.symm
    | some block =>
      simp only [at_here] at is
      have told_here : (graph.map Piece.told)[here]? = some block.told := by simp [at_here]
      cases ran_body : real reals block.body g luck m with
      | error =>
        simp only [ran_body] at is
        subst is
        rcases real_told calls reals called block.body g luck m tail _ tied ran_body with
          stopped | ⟨told, ran, _⟩
        · cases stopped
        · refine .inr ⟨told, ?_, trivial⟩
          have ran' : exec calls block.told.body told m = .error := ran
          simp only [Graph.walk, told_here, ran', Out.ended]
      | stopped =>
        simp only [ran_body] at is
        exact .inl is.symm
      | left after left held =>
        simp only [ran_body] at is
        subst is
        rcases real_told calls reals called block.body g luck m tail _ tied ran_body with
          stopped | ⟨told, ran, kept⟩
        · cases stopped
        · refine .inr ⟨told, ?_, kept⟩
          have ran' : exec calls block.told.body told m = .left after tail := ran
          simp only [Graph.walk, told_here, ran', Out.ended]
      | fell after left held =>
        simp only [ran_body] at is
        have tied_after : held.Tied after := by
          rcases real_told calls reals called block.body g luck m tail _ tied ran_body with
            stopped | ⟨_, _, kept⟩
          · cases stopped
          · exact kept
        -- The told body, when it must leave the luck `later`.
        have body_with : ∀ later, ∃ told,
            exec calls block.told.body told m = .fell after later := by
          intro later
          rcases real_told calls reals called block.body g luck m later _ tied ran_body with
            stopped | ⟨told, ran, _⟩
          · cases stopped
          · exact ⟨told, ran⟩
        have exit_same : block.told.exit = block.exit := rfl
        cases exit_is : block.exit with
        | jump next =>
          simp only [exit_is] at is
          rcases walked_told calls reals called graph fuel next held left after tail out
            tied_after is with stopped | ⟨later, ran, kept⟩
          · exact .inl stopped
          · obtain ⟨told, ran_body_told⟩ := body_with later
            refine .inr ⟨told, ?_, kept⟩
            simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is]
            exact ran
        | branch yes no =>
          simp only [exit_is] at is
          by_cases way : (left 0).yes = true
          · rw [if_yes way] at is
            rcases walked_told calls reals called graph fuel yes held _ after tail out
              tied_after is with stopped | ⟨later, ran, kept⟩
            · exact .inl stopped
            · obtain ⟨told, ran_body_told⟩ := body_with (cons (left 0) later)
              refine .inr ⟨told, ?_, kept⟩
              simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is]
              show (if (left 0).yes = true then
                  Graph.walk calls (graph.map Piece.told) fuel yes later after
                else Graph.walk calls (graph.map Piece.told) fuel no later after) = _
              rw [if_yes way]
              exact ran
          · rw [if_no way] at is
            rcases walked_told calls reals called graph fuel no held _ after tail out
              tied_after is with stopped | ⟨later, ran, kept⟩
            · exact .inl stopped
            · obtain ⟨told, ran_body_told⟩ := body_with (cons (left 0) later)
              refine .inr ⟨told, ?_, kept⟩
              simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is]
              show (if (left 0).yes = true then
                  Graph.walk calls (graph.map Piece.told) fuel yes later after
                else Graph.walk calls (graph.map Piece.told) fuel no later after) = _
              rw [if_no way]
              exact ran
        | test r empty full =>
          simp only [exit_is] at is
          cases value : after.reg r with
          | null =>
            simp only [value] at is
            rcases walked_told calls reals called graph fuel empty held left after tail out
              tied_after is with stopped | ⟨later, ran, kept⟩
            · exact .inl stopped
            · obtain ⟨told, ran_body_told⟩ := body_with later
              refine .inr ⟨told, ?_, kept⟩
              simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is, value]
              exact ran
          | plain =>
            simp only [value] at is
            rcases walked_told calls reals called graph fuel full held left after tail out
              tied_after is with stopped | ⟨later, ran, kept⟩
            · exact .inl stopped
            · obtain ⟨told, ran_body_told⟩ := body_with later
              refine .inr ⟨told, ?_, kept⟩
              simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is, value]
              exact ran
          | ptr b =>
            simp only [value] at is
            rcases walked_told calls reals called graph fuel full held left after tail out
              tied_after is with stopped | ⟨later, ran, kept⟩
            · exact .inl stopped
            · obtain ⟨told, ran_body_told⟩ := body_with later
              refine .inr ⟨told, ?_, kept⟩
              simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is, value]
              exact ran
        | leave =>
          simp only [exit_is] at is
          subst is
          obtain ⟨told, ran_body_told⟩ := body_with tail
          refine .inr ⟨told, ?_, tied_after⟩
          simp only [Graph.walk, told_here, ran_body_told, exit_same, exit_is, Out.ended]
        | stop =>
          simp only [exit_is] at is
          exact .inl is.symm

/-- A function of the real program. -/
structure Func where
  sig : Signature
  body : Prog
  out : Nat
  graph : Option (List Piece × Nat) := none

/-- The function as the ledger is told it. -/
def Func.told (fn : Func) : Function :=
  { sig := fn.sig, body := fn.body.told, out := fn.out
    graph := fn.graph.map fun pair => (pair.1.map Piece.told, pair.2) }

def Func.run (fn : Func) (reals : Reals) (g : Pond) (luck : Nat → Luck) (m : Machine) : Out :=
  match fn.graph with
  | some (graph, _) => walked reals graph (luck 0).count 0 g (fun i => luck (i + 1)) m
  | none => real reals fn.body g luck m

theorem run_told (calls : Calls) (reals : Reals) (called : Agree calls reals) (fn : Func) :
    ∀ (g : Pond) (luck : Nat → Luck) (m : Machine) (tail : Nat → Luck) (out : Out),
      g.Tied m → fn.run reals g luck m = out →
      out = .stopped ∨ ∃ told, fn.told.run calls told m = out.ended tail ∧ out.Tied := by
  intro g luck m tail out tied is
  unfold Func.run at is
  cases graph_is : fn.graph with
  | none =>
    simp only [graph_is] at is
    rcases real_told calls reals called fn.body g luck m tail out tied is with
      stopped | ⟨told, ran, kept⟩
    · exact .inl stopped
    · refine .inr ⟨told, ?_, kept⟩
      simp only [Function.run, Func.told, graph_is, Option.map_none]
      exact ran
  | some pair =>
    obtain ⟨graph, rounds⟩ := pair
    simp only [graph_is] at is
    rcases walked_told calls reals called graph (luck 0).count 0 g _ m tail out tied is with
      stopped | ⟨told, ran, kept⟩
    · exact .inl stopped
    · refine .inr ⟨cons (luck 0) told, ?_, kept⟩
      simp only [Function.run, Func.told, graph_is, Option.map_some]
      exact ran

/-- The real program: its functions by number. -/
abbrev Plan := Nat → Option Func

/-- The program as the ledger is told it. -/
def Plan.told (plan : Plan) : Program := fun f => (plan f).map Func.told

/-- Runs a function of the real program, as `Program.run` runs a function of the told
one. -/
def Plan.run (plan : Plan) : Nat → Reals
  | 0 => fun _ _ _ _ _ => .stopped
  | fuel + 1 => fun f args g luck m =>
    match plan f with
    | none => .stopped
    | some fn =>
      match fn.run (Plan.run plan fuel) g luck { m with reg := fun r => args.getD r .null } with
      | .fell after left held => .back after (after.reg fn.out) left held
      | .left after left held => .back after (after.reg fn.out) left held
      | .stopped => .stopped
      | .error => .error

/-- The functions of the real program do what the told ones do with some luck, however
deep the calls. -/
theorem plan_agree (plan : Plan) : ∀ fuel, Agree (plan.told.run fuel) (plan.run fuel)
  | 0 => by
    intro f args g luck m tail out tied is
    simp only [Plan.run] at is
    exact .inl is.symm
  | fuel + 1 => by
    intro f args g luck m tail out tied is
    simp only [Plan.run] at is
    cases known : plan f with
    | none =>
      simp only [known] at is
      exact .inl is.symm
    | some fn =>
      simp only [known] at is
      have told_known : plan.told f = some fn.told := by simp [Plan.told, known]
      have tied_in : g.Tied { m with reg := fun r => args.getD r .null } := tied
      cases ran : fn.run (plan.run fuel) g luck { m with reg := fun r => args.getD r .null } with
      | error =>
        simp only [ran] at is
        subst is
        rcases run_told _ _ (plan_agree plan fuel) fn g luck _ tail _ tied_in ran with
          stopped | ⟨told, ran_told, _⟩
        · cases stopped
        · refine .inr ⟨told, ?_, trivial⟩
          simp only [Program.run, told_known, ran_told, Out.ended, Back.called]
      | stopped =>
        simp only [ran] at is
        exact .inl is.symm
      | left after left held =>
        simp only [ran] at is
        subst is
        rcases run_told _ _ (plan_agree plan fuel) fn g luck _ tail _ tied_in ran with
          stopped | ⟨told, ran_told, kept⟩
        · cases stopped
        · refine .inr ⟨told, ?_, kept⟩
          simp only [Program.run, told_known, ran_told, Out.ended, Back.called]
          rfl
      | fell after left held =>
        simp only [ran] at is
        subst is
        rcases run_told _ _ (plan_agree plan fuel) fn g luck _ tail _ tied_in ran with
          stopped | ⟨told, ran_told, kept⟩
        · cases stopped
        · refine .inr ⟨told, ?_, kept⟩
          simp only [Program.run, told_known, ran_told, Out.ended, Back.called]
          rfl

/-- The claim for a whole program: when every function passes the ledger as it was told,
the real program, which frees what a `Shared` holds by the counts, makes no memory error
and leaves no block alive, whatever the luck and however deep the calls. -/
theorem plan_is_clean (plan : Plan) (passes : plan.told.Passes) (main : Nat) (fn : Func)
    (is_main : plan main = some fn) (no_params : fn.sig.params = [])
    (no_result : fn.sig.gives = .nothing) (fuel : Nat) (pool : Blk) (luck : Nat → Luck) :
    match plan.run fuel main [] ⟨pool, []⟩ luck .initial with
    | .error => False
    | .stopped => True
    | .back m _ _ _ => ∀ x, m.alive x = false := by
  have empty : (⟨pool, []⟩ : Pond).Tied .initial := by
    intro pair among
    simp at among
  rcases plan_agree plan fuel main [] ⟨pool, []⟩ luck .initial luck _ empty rfl with
    stopped | ⟨told, ran, _⟩
  · rw [stopped]
    trivial
  · have clean := program_is_clean plan.told passes main fn.told
      (by simp [Plan.told, is_main]) no_params no_result fuel told
    rw [ran] at clean
    cases out : plan.run fuel main [] ⟨pool, []⟩ luck .initial with
    | error => simp [out, Back.called] at clean
    | stopped => trivial
    | back m result left g =>
      simp only [out, Back.called] at clean
      exact clean

/-! Examples: the real program, with its counts, beside what the ledger says of the told
code. -/

open Tz.Ledger.Examples (notes pool)

def Prog.all : List Prog → Prog
  | [] => .skip
  | [one] => one
  | one :: rest => .seq one (Prog.all rest)

/-- The real run from the start; the pool is the first block the program makes. -/
def ran (prog : Prog) : Out := real Reals.none prog ⟨(0, 0), []⟩ (fun _ => plain) .initial

/-- How many blocks are alive when the real program falls out of the code. -/
def alive (prog : Prog) : Option Nat :=
  match ran prog with
  | .fell m _ _ =>
    some ((List.range m.next).flatMap fun n =>
      (List.range 4).filter fun j => m.alive (n, j)).length
  | _ => none

/-- The real program reads or frees memory that is not alive. -/
def broke (prog : Prog) : Bool :=
  match ran prog with
  | .error => true
  | _ => false

/-- `const red = new Shared<Note[]>(); const blue = red; blue.push(new Note());` -/
def twoHolders : List Prog :=
  [.act (.make 0 pool), .act (.make 1 notes), .act (.push 0 0 1), .act (.make 2 .leaf),
    .hold 2 1, .act (.read 2), .act (.make 3 .leaf), .hold 3 1, .enter 0 3 4,
    .act (.make 5 .leaf), .act (.push 4 0 5)]

/-- `red` lets go; the content stays, for `blue` holds it. -/
def firstGone : List Prog := twoHolders ++ [.act (.drop 2 .leaf), .sweep 0 8 notes]

/-- `blue` reads it still, and lets go: now the content is freed. -/
def bothGone : List Prog :=
  firstGone ++ [.enter 0 3 6, .act (.readAll 6 0), .act (.drop 3 .leaf), .sweep 0 8 notes]

/-- The whole program: the pool is freed at the end. -/
def whole : Prog := Prog.all (bothGone ++ [.act (.drop 0 pool)])

/-- `const first = red[0];` and both holders let go while the look is needed. -/
def lookOverLast : Prog :=
  Prog.all (twoHolders ++ [.enter 0 2 6, .act (.item 7 6 0), .act (.drop 2 .leaf),
    .act (.drop 3 .leaf), .sweep 0 8 notes, .act (.read 7), .act (.drop 0 pool)])

/-- The same look, and only `red` lets go: the real program is right, for `blue` holds the
content; the ledger cannot know that, and refuses. -/
def lookOverFirst : Prog :=
  Prog.all (twoHolders ++ [.enter 0 2 6, .act (.item 7 6 0), .act (.drop 2 .leaf),
    .sweep 0 8 notes, .act (.read 7), .act (.drop 3 .leaf), .sweep 0 8 notes,
    .act (.drop 0 pool)])

/-- A holder is used after it let go. -/
def usedAfterGone : Prog :=
  Prog.all (firstGone ++ [.enter 0 2 6, .act (.drop 3 .leaf), .sweep 0 8 notes,
    .act (.drop 0 pool)])

example : alive (Prog.all twoHolders) = some 5 := by native_decide
example : alive (Prog.all firstGone) = some 4 := by native_decide
example : alive (Prog.all bothGone) = some 1 := by native_decide
example : allows whole.told = true := by native_decide
example : alive whole = some 0 := by native_decide
example : allows lookOverLast.told = false := by native_decide
example : broke lookOverLast = true := by native_decide
example : allows lookOverFirst.told = false := by native_decide
example : alive lookOverFirst = some 0 := by native_decide
example : allows usedAfterGone.told = false := by native_decide
example : broke usedAfterGone = true := by native_decide

/-! The same with functions and calls. -/

open Tz.Ledger.Examples (seen lent given)

/-- The real program with these functions, numbered from zero. -/
def Plan.of (functions : List Func) : Plan := fun f => functions[f]?

theorem Plan.of_told (functions : List Func) :
    (Plan.of functions).told = Program.of (functions.map Func.told) := by
  funext f
  simp [Plan.told, Plan.of, Program.of]

/-- `new Shared<Note[]>()` -/
def fFresh : Func :=
  { sig := { params := [lent pool], gives := .fresh .leaf [] }
    body := Prog.all [.act (.make 1 notes), .act (.push 0 0 1), .act (.make 2 .leaf), .hold 2 1]
    out := 2 }

/-- One more holder. -/
def fRetain : Func :=
  { sig := { params := [seen pool, seen .leaf], gives := .fresh .leaf [] }
    body := Prog.all [.act (.make 2 .leaf), .enter 0 1 3, .hold 2 3], out := 2 }

/-- A holder lets go. -/
def fRelease : Func :=
  { sig := { params := [lent pool, given .leaf], gives := .nothing }
    body := Prog.all [.act (.drop 1 .leaf), .sweep 0 2 notes], out := 3 }

/-- `shared.push(note)` -/
def fAdd : Func :=
  { sig := { params := [lent pool, seen .leaf, given .leaf], gives := .nothing }
    body := Prog.all [.enter 0 1 3, .act (.push 3 0 2)], out := 4 }

/-- `shared.length` -/
def fCount : Func :=
  { sig := { params := [seen pool, seen .leaf], gives := .nothing }
    body := Prog.all [.enter 0 1 2, .act (.readAll 2 0)], out := 3 }

/-- `shared[0]` -/
def fFirst : Func :=
  { sig := { params := [seen pool, seen .leaf], gives := .item [0] .leaf }
    body := Prog.all [.enter 0 1 2, .act (.item 3 2 0)], out := 3 }

def helpers : List Func := [fFresh, fRetain, fRelease, fAdd, fCount, fFirst]

/-- `const red = new Shared(); const blue = red; blue.push(note); count(red);` -/
def start : List Prog :=
  [.act (.make 0 pool), .call 0 [0] 1, .call 1 [0, 1] 2, .act (.make 3 .leaf),
    .call 3 [0, 2, 3] 9, .call 4 [0, 1] 9]

def mainOf (body : List Prog) : Func :=
  { sig := { params := [], gives := .nothing }, body := Prog.all body, out := 9 }

/-- `red` lets go, `blue` is read, `blue` lets go, and the pool is freed. -/
def fMain : Func :=
  mainOf (start ++ [.call 2 [0, 1] 9, .call 4 [0, 2] 9, .call 2 [0, 2] 9, .act (.drop 0 pool)])

/-- `const first = red[0];` and both holders let go while the look is needed. -/
def fLookOverLast : Func :=
  mainOf (start ++ [.call 5 [0, 1] 4, .call 2 [0, 1] 9, .call 2 [0, 2] 9, .act (.read 4),
    .act (.drop 0 pool)])

/-- How many blocks are alive when the function `main` of the real program comes back. -/
def aliveAfter (functions : List Func) (main : Nat) : Option Nat :=
  match (Plan.of functions).run 8 main [] ⟨(0, 0), []⟩ (fun _ => plain) .initial with
  | .back m _ _ _ =>
    some ((List.range m.next).flatMap fun n =>
      (List.range 4).filter fun j => m.alive (n, j)).length
  | _ => none

def brokeAfter (functions : List Func) (main : Nat) : Bool :=
  match (Plan.of functions).run 8 main [] ⟨(0, 0), []⟩ (fun _ => plain) .initial with
  | .error => true
  | _ => false

example : Program.allPass ((helpers ++ [fMain]).map Func.told) = true := by native_decide
example : aliveAfter (helpers ++ [mainOf start]) 6 = some 5 := by native_decide
example : aliveAfter (helpers ++ [mainOf (start ++ [.call 2 [0, 1] 9])]) 6 = some 4 := by
  native_decide
example :
    aliveAfter (helpers ++ [mainOf (start ++ [.call 2 [0, 1] 9, .call 2 [0, 2] 9])]) 6 =
      some 1 := by
  native_decide
example : aliveAfter (helpers ++ [fMain]) 6 = some 0 := by native_decide
example : fLookOverLast.told.passes (Program.of (helpers.map Func.told)).sigs = false := by
  native_decide
example : brokeAfter (helpers ++ [fLookOverLast]) 6 = true := by native_decide

/-- The claim, said of this program: whatever the luck and the fuel, the real run makes no
memory error and leaves nothing. -/
example (fuel : Nat) (luck : Nat → Luck) :
    match (Plan.of (helpers ++ [fMain])).run fuel 6 [] ⟨(0, 0), []⟩ luck .initial with
    | .error => False
    | .stopped => True
    | .back m _ _ _ => ∀ x, m.alive x = false :=
  plan_is_clean (Plan.of (helpers ++ [fMain]))
    (by rw [Plan.of_told]; exact Program.of_passes _ (by native_decide)) 6 fMain rfl rfl rfl
    fuel (0, 0) luck

end Tz.Ledger.Pools

#print axioms Tz.Ledger.Pools.real_told
#print axioms Tz.Ledger.Pools.pooled_is_clean
#print axioms Tz.Ledger.Pools.plan_is_clean
