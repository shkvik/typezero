import Tz.Ledger.Program
import Tz.Ledger.Insides

/-!
Values with a count in a whole program.

`Told` proves that the ledger is enough for values with a count in a function without
branches and calls. Here the same is proved for a whole program: with branches, loops,
blocks and calls, and with holders that sit in fields and lists.

A holder is told to the ledger as a block, so here the name of a holder is its block. The
real memory, with its counts, is kept beside the run of the machine of the ledger, and it
is moved by what the run does to the blocks:

- a block that an act makes is a new real value that holds nothing;
- a block that is freed, by any act, alone or inside a value, is a holder that lets go;
- a call of a function with a role is one event of the real memory: a new holder of the
  value of a holder, a new holder of what a part of that value holds, or a new value made
  of the values that are passed.

The claim: when every function of the program passes, the real memory makes no error and
no real block is alive at the end.
-/

namespace Tz.Ledger.Insides

open Tz.Ledger

/-! Freeing only takes blocks away. -/

theorem freeAll_less {inner : Blk → (Blk → Bool) → Freed}
    (less : ∀ x alive after, inner x alive = .ok after → ∀ y, after y = true → alive y = true) :
    ∀ (blocks : List Blk) (alive after : Blk → Bool), freeAll inner blocks alive = .ok after →
      ∀ y, after y = true → alive y = true
  | [], alive, after, freed, y, lives => by
    simp only [freeAll, Freed.ok.injEq] at freed
    subst freed
    exact lives
  | x :: rest, alive, after, freed, y, lives => by
    unfold freeAll at freed
    by_cases breathes : alive x = true
    · rw [if_yes breathes] at freed
      cases first : inner x alive with
      | bad => simp [first] at freed
      | deep => simp [first] at freed
      | ok mid =>
        simp only [first] at freed
        have further := freeAll_less less rest _ after freed y lives
        simp at further
        exact less x alive mid first y further.2
    · rw [if_no breathes] at freed
      cases freed

theorem freeParts_less {cells : Blk → Nat → List Blk} {size : Blk → Nat}
    {inner : Shape → Blk → (Blk → Bool) → Freed}
    (less : ∀ item x alive after, inner item x alive = .ok after →
      ∀ y, after y = true → alive y = true)
    (shape : Shape) (b : Blk) :
    ∀ (left i : Nat) (alive after : Blk → Bool),
      freeParts cells size inner shape b left i alive = .ok after →
      ∀ y, after y = true → alive y = true
  | 0, i, alive, after, freed, y, lives => by
    simp only [freeParts, Freed.ok.injEq] at freed
    subst freed
    exact lives
  | left + 1, i, alive, after, freed, y, lives => by
    unfold freeParts at freed
    split at freed
    · split at freed
      · split at freed
        · rename_i mid first
          have further := freeParts_less less shape b left (i + 1) mid after freed y lives
          exact freeAll_less (less _) _ alive mid first y further
        · cases freed
        · cases freed
      · cases freed
    · exact freeParts_less less shape b left (i + 1) alive after freed y lives

theorem freeBlock_less (cells : Blk → Nat → List Blk) (size : Blk → Nat) :
    ∀ (fuel : Nat) (shape : Shape) (b : Blk) (alive after : Blk → Bool),
      freeBlock cells size fuel shape b alive = .ok after →
      ∀ y, after y = true → alive y = true
  | 0, shape, b, alive, after, freed, y, lives => by
    simp [freeBlock] at freed
  | fuel + 1, shape, b, alive, after, freed, y, lives => by
    unfold freeBlock at freed
    exact freeParts_less (fun item x => freeBlock_less cells size fuel item x) shape b _ 0
      alive after freed y lives

theorem freeTree_less {cells : Blk → Nat → List Blk} {size : Blk → Nat} {fuel : Nat}
    {shape : Shape} {b : Blk} {alive after : Blk → Bool}
    (freed : freeTree cells size fuel shape b alive = .ok after) :
    ∀ y, after y = true → alive y = true :=
  freeAll_less (fun x => freeBlock_less cells size fuel shape x) [b] alive after freed

/-! What one act does to the blocks that are alive. -/

/-- The blocks the act makes. -/
def born (m : Machine) (luck : Luck) : Act → List Blk
  | .make _ _ => [(m.next, 0)]
  | .made _ => (m.next, 0) :: newKids m.next luck.count
  | .change _ => newKids m.next luck.count
  | _ => []

/-- What a step did to the blocks: the new ones were not alive and are alive now, and no
other block came to life. -/
structure Stepped (m after : Machine) (new : List Blk) : Prop where
  fresh : ∀ x ∈ new, m.alive x = false
  made : ∀ x ∈ new, after.alive x = true
  distinct : new.Nodup
  kept : ∀ x, after.alive x = true → m.alive x = true ∨ x ∈ new
  under : ∀ x, after.alive x = true → x.1 < after.next

theorem Stepped.less {m after : Machine} (fewer : ∀ x, after.alive x = true → m.alive x = true)
    (same : after.next = m.next) (under : ∀ x, m.alive x = true → x.1 < m.next) :
    Stepped m after [] :=
  { fresh := by simp
    made := by simp
    distinct := List.nodup_nil
    kept := fun x lives => Or.inl (fewer x lives)
    under := fun x lives => by
      rw [same]
      exact under x (fewer x lives) }

theorem Stepped.same {m after : Machine} (alive : after.alive = m.alive)
    (next : after.next = m.next) (under : ∀ x, m.alive x = true → x.1 < m.next) :
    Stepped m after [] :=
  Stepped.less (fun x lives => by rw [← alive]; exact lives) next under

theorem dead_above {m : Machine} (under : ∀ x, m.alive x = true → x.1 < m.next) {x : Blk}
    (high : x.1 = m.next) : m.alive x = false := by
  cases lives : m.alive x with
  | false => rfl
  | true =>
    have low := under x lives
    omega

theorem grown_stepped {m : Machine} (r count width : Nat)
    (under : ∀ x, m.alive x = true → x.1 < m.next) :
    Stepped m (m.grown r count width) ((m.next, 0) :: newKids m.next count) :=
  { fresh := by
      intro x among
      apply dead_above under
      cases among with
      | head => rfl
      | tail _ inside => exact (mem_newKids.mp inside).1
    made := by
      intro x among
      cases among with
      | head => simp [Machine.grown]
      | tail _ inside =>
        have member : x ∈ newKids m.next count := inside
        simp [Machine.grown, member]
    distinct := by
      refine List.nodup_cons.mpr ⟨?_, nodup_newKids m.next count⟩
      intro inside
      have low := (mem_newKids.mp inside).2.1
      simp at low
    kept := by
      intro x lives
      simp [Machine.grown] at lives
      cases lives with
      | inl new =>
        cases new with
        | inl first => exact Or.inr (by simp [first])
        | inr kid => exact Or.inr (by simp [kid])
      | inr old => exact Or.inl old
    under := by
      intro x lives
      simp [Machine.grown] at lives
      show x.1 < m.next + 1
      cases lives with
      | inl new =>
        cases new with
        | inl first => rw [first]; simp
        | inr kid => rw [(mem_newKids.mp kid).1]; omega
      | inr old =>
        have low := under x old
        omega }

/-- One step of the machine: what it did to the blocks that are alive. -/
theorem step_stepped {m after : Machine} {luck : Luck} {act : Act}
    (under : ∀ x, m.alive x = true → x.1 < m.next) (moved : m.step luck act = .next after) :
    Stepped m after (born m luck act) := by
  cases act with
  | make r shape =>
    simp only [Machine.step, Step.next.injEq] at moved
    subst moved
    have grown := grown_stepped r 0 shape.width under
    simpa [born, newKids] using grown
  | made r =>
    simp only [Machine.step, Step.next.injEq] at moved
    subst moved
    exact grown_stepped r luck.count 1 under
  | drop a shape =>
    simp only [Machine.step] at moved
    cases target : m.target a with
    | none => simp [target] at moved
    | some b =>
      simp only [target] at moved
      cases freed : freeTree m.cells m.size luck.deep shape b m.alive with
      | bad => simp [freed] at moved
      | deep => simp [freed] at moved
      | ok alive =>
        simp only [freed, Step.next.injEq] at moved
        subst moved
        exact Stepped.less (freeTree_less freed) rfl under
  | dropIf a shape =>
    simp only [Machine.step] at moved
    cases value : m.reg a with
    | null =>
      simp only [value, Step.next.injEq] at moved
      subst moved
      exact Stepped.same rfl rfl under
    | plain => simp [value] at moved
    | ptr b =>
      simp only [value] at moved
      cases freed : freeTree m.cells m.size luck.deep shape b m.alive with
      | bad => simp [freed] at moved
      | deep => simp [freed] at moved
      | ok alive =>
        simp only [freed, Step.next.injEq] at moved
        subst moved
        exact Stepped.less (freeTree_less freed) rfl under
  | change a =>
    simp only [Machine.step] at moved
    cases target : m.target a with
    | none => simp [target] at moved
    | some b =>
      simp only [target] at moved
      cases freed : freeAll (fun _ alive => Freed.ok alive) ((m.cells b 0).filter luck.goes)
          m.alive with
      | bad => simp [freed] at moved
      | deep => simp [freed] at moved
      | ok alive =>
        simp only [freed, Step.next.injEq] at moved
        subst moved
        have fewer := freeAll_less (inner := fun _ alive => Freed.ok alive)
          (fun x alive after same y lives => by
            simp only [Freed.ok.injEq] at same
            subst same
            exact lives) _ m.alive alive freed
        exact
          { fresh := fun x among => dead_above under (mem_newKids.mp among).1
            made := by
              intro x among
              have member : x ∈ newKids m.next luck.count := among
              simp [member]
            distinct := nodup_newKids m.next luck.count
            kept := by
              intro x lives
              simp at lives
              cases lives with
              | inl new => exact Or.inr new
              | inr old => exact Or.inl (fewer x old)
            under := by
              intro x lives
              simp at lives
              show x.1 < m.next + 1
              cases lives with
              | inl new => rw [(mem_newKids.mp new).1]; omega
              | inr old =>
                have low := under x (fewer x old)
                omega }
  | copy r s =>
    simp only [Machine.step, Step.next.injEq] at moved
    subst moved
    exact Stepped.same rfl rfl under
  | clear r =>
    simp only [Machine.step, Step.next.injEq] at moved
    subst moved
    exact Stepped.same rfl rfl under
  | mark r =>
    simp only [Machine.step, Step.next.injEq] at moved
    subst moved
    exact Stepped.same rfl rfl under
  | lock a shape =>
    simp only [Machine.step, Step.next.injEq] at moved
    subst moved
    exact Stepped.same rfl rfl under
  | read r =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | peek r =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | readAll a i =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | item r a i =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | field r a i =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | push a i v =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | store a i v =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | take r a i =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | bare a i =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under
  | last r a i others =>
    simp only [Machine.step] at moved
    repeat' split at moved
    all_goals first | cases moved | skip
    all_goals exact Stepped.same rfl rfl under

/-! The real memory beside the machine. -/

/-- The real memory as the run goes. -/
inductive Ghost where
  /-- The real memory made an error. -/
  | broken
  /-- The real program stopped, as after a read of a part a value does not have. -/
  | halted
  /-- The blocks that tell holders, and the real memory. -/
  | fine (live : List Blk) (heap : Heap Blk)

/-- One event of the real memory. The telling itself must be right too: an event the check
of owners would refuse counts as an error. -/
def Ghost.does (g : Ghost) (event : Event Blk) : Ghost :=
  match g with
  | .fine live heap =>
    match owned live event with
    | none => .broken
    | some after =>
      match heap.step event with
      | .on next => .fine after next
      | .stopped => .halted
      | .error => .broken
  | other => other

def Ghost.doesAll (g : Ghost) : List (Event Blk) → Ghost
  | [] => g
  | event :: rest => (g.does event).doesAll rest

/-- The real memory after an act of the machine: every holder whose block is no more lets
go, and every block the act made is a new value that holds nothing. -/
def Ghost.acted (g : Ghost) (m : Machine) (luck : Luck) (act : Act) (after : Machine) : Ghost :=
  match g with
  | .fine live heap =>
    ((Ghost.fine live heap).doesAll ((live.filter fun x => !after.alive x).map .drop)).doesAll
      ((born m luck act).map fun x => .make x [])
  | other => other

/-- No error of the real memory, and no real block alive. -/
def Ghost.Clean : Ghost → Prop
  | .broken => False
  | .halted => True
  | .fine _ heap => ∀ b, heap.alive b = false

/-- The real memory fits the machine: it made no error, the holders the check of owners
knows are the blocks that are alive, and they fit the real memory. -/
def Keeps (m : Machine) : Ghost → Prop
  | .broken => False
  | .halted => True
  | .fine live heap =>
    Fits live heap [] ∧ (∀ x, x ∈ live ↔ m.alive x = true) ∧
      ∀ x, m.alive x = true → x.1 < m.next

theorem Keeps.regs {m : Machine} {g : Ghost} (keeps : Keeps m g) (reg : Nat → Val) :
    Keeps { m with reg := reg } g := by
  cases g with
  | broken => exact keeps
  | halted => exact keeps
  | fine live heap => exact keeps

theorem drop_goes (h : Heap Blk) (t : Blk) : h.step (.drop t) ≠ .stopped := by
  intro stopped
  simp only [Heap.step] at stopped
  repeat' split at stopped
  all_goals cases stopped

theorem make_goes (h : Heap Blk) (t : Blk) (kids : List Blk) :
    h.step (.make t kids) ≠ .stopped := by
  intro stopped
  simp only [Heap.step] at stopped
  repeat' split at stopped
  all_goals cases stopped

theorem share_goes (h : Heap Blk) (t s : Blk) : h.step (.share t s) ≠ .stopped := by
  intro stopped
  simp only [Heap.step] at stopped
  repeat' split at stopped
  all_goals cases stopped

/-- An event the check of owners lets pass, and that does not stop the program, moves the
real memory with no error. -/
theorem does_on {live after : List Blk} {heap : Heap Blk} (fits : Fits live heap [])
    (event : Event Blk) (passed : owned live event = some after)
    (goes : heap.step event ≠ .stopped) :
    ∃ next, (Ghost.fine live heap).does event = .fine after next ∧ Fits after next [] := by
  have moved := step_fits fits event passed
  cases went : heap.step event with
  | error => simp [went] at moved
  | stopped => exact absurd went goes
  | on next =>
    simp only [went] at moved
    exact ⟨next, by simp [Ghost.does, passed, went], moved⟩

/-- The holders whose blocks are no more let go, one after another. -/
theorem drops_keep :
    ∀ (dead live : List Blk) (heap : Heap Blk), Fits live heap [] → dead.Nodup →
      (∀ x ∈ dead, x ∈ live) →
      ∃ left next, (Ghost.fine live heap).doesAll (dead.map .drop) = .fine left next ∧
        Fits left next [] ∧ ∀ x, x ∈ left ↔ x ∈ live ∧ x ∉ dead
  | [], live, heap, fits, _, _ => ⟨live, heap, rfl, fits, by simp⟩
  | d :: rest, live, heap, fits, distinct, inside => by
    have apart := List.nodup_cons.mp distinct
    have among : d ∈ live := inside d (by simp)
    have passed : owned live (.drop d) = some (live.erase d) := by simp [owned, among]
    obtain ⟨mid, did, fits_mid⟩ := does_on fits (.drop d) passed (drop_goes heap d)
    have still : ∀ x ∈ rest, x ∈ live.erase d := by
      intro x within
      have other : x ≠ d := fun same => apart.1 (same ▸ within)
      exact (fits.distinct.mem_erase_iff).mpr ⟨other, inside x (by simp [within])⟩
    obtain ⟨left, next, ran, fits_next, members⟩ :=
      drops_keep rest (live.erase d) mid fits_mid apart.2 still
    refine ⟨left, next, ?_, fits_next, ?_⟩
    · simp only [List.map_cons, Ghost.doesAll, did]
      exact ran
    · intro x
      rw [members x, fits.distinct.mem_erase_iff]
      simp only [List.mem_cons, not_or]
      constructor
      · intro ⟨⟨other, here⟩, outside⟩
        exact ⟨here, other, outside⟩
      · intro ⟨here, other, outside⟩
        exact ⟨⟨other, here⟩, outside⟩

/-- Every new block is a new value that holds nothing. -/
theorem makes_keep :
    ∀ (new live : List Blk) (heap : Heap Blk), Fits live heap [] → new.Nodup →
      (∀ x ∈ new, x ∉ live) →
      ∃ all next, (Ghost.fine live heap).doesAll (new.map fun x => .make x []) = .fine all next ∧
        Fits all next [] ∧ ∀ x, x ∈ all ↔ x ∈ live ∨ x ∈ new
  | [], live, heap, fits, _, _ => ⟨live, heap, rfl, fits, by simp⟩
  | n :: rest, live, heap, fits, distinct, outside => by
    have apart := List.nodup_cons.mp distinct
    have fresh : n ∉ live := outside n (by simp)
    have passed : owned live (.make n []) = some (n :: live) := by simp [owned, gone, fresh]
    obtain ⟨mid, did, fits_mid⟩ := does_on fits (.make n []) passed (make_goes heap n [])
    have others : ∀ x ∈ rest, x ∉ n :: live := by
      intro x within inside
      cases inside with
      | head => exact apart.1 within
      | tail _ further => exact outside x (by simp [within]) further
    obtain ⟨all, next, ran, fits_next, members⟩ :=
      makes_keep rest (n :: live) mid fits_mid apart.2 others
    refine ⟨all, next, ?_, fits_next, ?_⟩
    · simp only [List.map_cons, Ghost.doesAll, did]
      exact ran
    · intro x
      rw [members x]
      simp only [List.mem_cons]
      constructor
      · intro either
        cases either with
        | inl first =>
          cases first with
          | inl same => exact Or.inr (Or.inl same)
          | inr old => exact Or.inl old
        | inr later => exact Or.inr (Or.inr later)
      · intro either
        cases either with
        | inl old => exact Or.inl (Or.inr old)
        | inr new =>
          cases new with
          | inl same => exact Or.inl (Or.inl same)
          | inr later => exact Or.inr later

/-- An act of the machine that makes no memory error keeps the real memory fitting. -/
theorem acted_keeps {m after : Machine} {luck : Luck} {act : Act} {g : Ghost}
    (keeps : Keeps m g) (moved : m.step luck act = .next after) :
    Keeps after (g.acted m luck act after) := by
  cases g with
  | broken => exact keeps
  | halted => exact keeps
  | fine live heap =>
    obtain ⟨fits, same, under⟩ := keeps
    have stepped := step_stepped under moved
    obtain ⟨left, mid, dropped, fits_mid, members⟩ :=
      drops_keep (live.filter fun x => !after.alive x) live heap fits
        (fits.distinct.filter _) (fun x among => (List.mem_filter.mp among).1)
    have outside : ∀ x ∈ born m luck act, x ∉ left := by
      intro x among inside
      have was := ((members x).mp inside).1
      have dead := stepped.fresh x among
      rw [(same x).mp was] at dead
      exact absurd dead (by simp)
    obtain ⟨all, next, made, fits_next, joined⟩ :=
      makes_keep (born m luck act) left mid fits_mid stepped.distinct outside
    show Keeps after
      (((Ghost.fine live heap).doesAll ((live.filter fun x => !after.alive x).map .drop)).doesAll
        ((born m luck act).map fun x => .make x []))
    rw [dropped, made]
    refine ⟨fits_next, ?_, stepped.under⟩
    intro x
    rw [joined x, members x]
    constructor
    · intro either
      cases either with
      | inl old =>
        have stays := old.2
        simp only [List.mem_filter, not_and, Bool.not_eq_true', Bool.not_eq_false] at stays
        cases lives : after.alive x with
        | true => rfl
        | false =>
          have gone := stays old.1
          simp [lives] at gone
      | inr new => exact stepped.made x new
    · intro lives
      cases stepped.kept x lives with
      | inl was =>
        refine Or.inl ⟨(same x).mpr was, ?_⟩
        simp [lives]
      | inr new => exact Or.inr new

/-! Functions with a role: the helpers the compiler calls for values with a count. -/

/-- What a function with a role does to the real memory. -/
inductive Role where
  /-- One more holder of the value that is passed. -/
  | retain
  /-- A holder of what the part of the value that is passed holds. -/
  | pick (part : Nat)
  /-- A new value made of the values that are passed: they move into it. -/
  | made (count : Nat)
  deriving Repr

/-- The values in the registers are given up one after another, and then the rest runs. -/
def given : List Nat → Code → Code
  | [], last => last
  | r :: rest, last => .seq (.act (.drop r .leaf)) (given rest last)

/-- The code of a function with the role, as the ledger reads it: every holder is a block
without parts. -/
def Role.body : Role → Code
  | .retain => .seq (.act (.read 0)) (.act (.make 1 .leaf))
  | .pick _ => .seq (.act (.read 0)) (.act (.make 1 .leaf))
  | .made count => given (List.range count) (.act (.make count .leaf))

/-- The register the result of the function is in. -/
def Role.out : Role → Nat
  | .retain => 1
  | .pick _ => 1
  | .made count => count

/-- The blocks the registers point at. -/
def heldBy (reg : Nat → Val) (regs : List Nat) : List Blk :=
  regs.filterMap fun r =>
    match reg r with
    | .ptr b => some b
    | _ => none

/-- The event of the real memory a call of the function is. The new holder is the block
the function makes. -/
def Role.event (role : Role) (args : List Val) (m : Machine) : Option (Event Blk) :=
  match role with
  | .retain =>
    match args.getD 0 .null with
    | .ptr s => some (.share (m.next, 0) s)
    | _ => none
  | .pick part =>
    match args.getD 0 .null with
    | .ptr s => some (.pick (m.next, 0) s part)
    | _ => none
  | .made count =>
    some (.make (m.next, 0) (heldBy (fun r => args.getD r .null) (List.range count)))

def Role.ghost (role : Role) (args : List Val) (m : Machine) (g : Ghost) : Ghost :=
  match role.event args m with
  | some event => g.does event
  | none => g

/-- The functions with roles are written as their roles say. -/
def Roled (p : Program) (role : Nat → Option Role) : Prop :=
  ∀ f r, role f = some r →
    ∃ function, p f = some function ∧ function.body = r.body ∧ function.out = r.out ∧
      function.graph = none

theorem target_points {m : Machine} {r : Nat} {b : Blk} (target : m.target r = some b) :
    m.reg r = .ptr b ∧ m.alive b = true := by
  unfold Machine.target at target
  cases held : m.reg r with
  | null => simp [held] at target
  | plain => simp [held] at target
  | ptr x =>
    simp only [held] at target
    by_cases lives : m.alive x = true
    · rw [if_yes lives] at target
      cases target
      exact ⟨rfl, lives⟩
    · rw [if_no lives] at target
      cases target

/-- A new holder of a value that is alive: the block the function makes. -/
theorem shared_keeps {m : Machine} {live : List Blk} {heap : Heap Blk} {s : Blk} (r width : Nat)
    (keeps : Keeps m (.fine live heap)) (lives : m.alive s = true) :
    Keeps (m.grown r 0 width) ((Ghost.fine live heap).does (.share (m.next, 0) s)) := by
  obtain ⟨fits, same, under⟩ := keeps
  have grown := grown_stepped r 0 width under
  have among : s ∈ live := (same s).mpr lives
  have fresh : (m.next, 0) ∉ live := by
    intro inside
    have dead := dead_above under (x := (m.next, 0)) rfl
    rw [(same _).mp inside] at dead
    exact absurd dead (by simp)
  have passed : owned live (.share (m.next, 0) s) = some ((m.next, 0) :: live) := by
    simp [owned, among, fresh]
  obtain ⟨next, did, fits_next⟩ := does_on fits _ passed (share_goes heap _ s)
  rw [did]
  refine ⟨fits_next, ?_, grown.under⟩
  intro x
  constructor
  · intro inside
    cases inside with
    | head => exact grown.made _ (by simp)
    | tail _ old => simp [Machine.grown, (same x).mp old]
  · intro breathes
    cases grown.kept x breathes with
    | inl was => exact List.mem_cons_of_mem _ ((same x).mpr was)
    | inr new =>
      simp [newKids] at new
      rw [new]
      exact List.mem_cons_self

/-- A new holder of what a part of a value holds. -/
theorem picked_keeps {m : Machine} {live : List Blk} {heap : Heap Blk} {s : Blk}
    (r width part : Nat) (keeps : Keeps m (.fine live heap)) (lives : m.alive s = true) :
    Keeps (m.grown r 0 width) ((Ghost.fine live heap).does (.pick (m.next, 0) s part)) := by
  obtain ⟨fits, same, under⟩ := keeps
  have grown := grown_stepped r 0 width under
  have among : s ∈ live := (same s).mpr lives
  have fresh : (m.next, 0) ∉ live := by
    intro inside
    have dead := dead_above under (x := (m.next, 0)) rfl
    rw [(same _).mp inside] at dead
    exact absurd dead (by simp)
  have passed : owned live (.pick (m.next, 0) s part) = some ((m.next, 0) :: live) := by
    simp [owned, among, fresh]
  have moved := step_fits fits _ passed
  cases went : heap.step (.pick (m.next, 0) s part) with
  | error => simp [went] at moved
  | stopped =>
    have halted : (Ghost.fine live heap).does (.pick (m.next, 0) s part) = .halted := by
      simp [Ghost.does, passed, went]
    rw [halted]
    trivial
  | on next =>
    simp only [went] at moved
    have did : (Ghost.fine live heap).does (.pick (m.next, 0) s part) =
        .fine ((m.next, 0) :: live) next := by
      simp [Ghost.does, passed, went]
    rw [did]
    refine ⟨moved, ?_, grown.under⟩
    intro x
    constructor
    · intro inside
      cases inside with
      | head => exact grown.made _ (by simp)
      | tail _ old => simp [Machine.grown, (same x).mp old]
    · intro breathes
      cases grown.kept x breathes with
      | inl was => exact List.mem_cons_of_mem _ ((same x).mpr was)
      | inr new =>
        simp [newKids] at new
        rw [new]
        exact List.mem_cons_self

/-- The values in the registers are given up one after another: either the machine makes a
memory error or stops, or the rest runs on a machine where just those blocks are no more,
and the check of owners lets the holders go. -/
theorem given_runs (calls : Calls) (last : Code) :
    ∀ (regs : List Nat) (luck : Nat → Luck) (m : Machine) (live : List Blk), live.Nodup →
      (∀ x, x ∈ live ↔ m.alive x = true) →
      exec calls (given regs last) luck m = .error ∨
      exec calls (given regs last) luck m = .stopped ∨
      ∃ mid left rest,
        exec calls (given regs last) luck m = exec calls last rest mid ∧ mid.reg = m.reg ∧
        mid.next = m.next ∧ gone live (heldBy m.reg regs) = some left ∧ left.Nodup ∧
        (∀ x, x ∈ left ↔ mid.alive x = true) ∧ ∀ x, mid.alive x = true → m.alive x = true
  | [], luck, m, live, distinct, same =>
    Or.inr (Or.inr ⟨m, live, luck, rfl, rfl, rfl, rfl, distinct, same, fun _ lives => lives⟩)
  | r :: more, luck, m, live, distinct, same => by
    simp only [given, exec]
    cases target : m.target r with
    | none => exact Or.inl (by simp [Machine.step, target])
    | some b =>
      have value := target_points target
      cases depth : (luck 0).deep with
      | zero =>
        refine Or.inr (Or.inl ?_)
        simp [Machine.step, target, depth, freeTree, freeAll, freeBlock, value.2]
      | succ fuel =>
        have freed : freeTree m.cells m.size (fuel + 1) .leaf b m.alive =
            .ok (fun y => y != b && m.alive y) := by
          simp [freeTree, freeAll, freeBlock, freeParts, value.2, Shape.width, Shape.flat,
            Shape.widthIn]
        have among : b ∈ live := (same b).mpr value.2
        have fewer : ∀ x, x ∈ live.erase b ↔ (x != b && m.alive x) = true := by
          intro x
          rw [distinct.mem_erase_iff, same x]
          simp
        have further := given_runs calls last more (fun i => luck (i + 1))
          { m with alive := fun y => y != b && m.alive y } (live.erase b) (distinct.erase b) fewer
        have stepped : m.step (luck 0) (.drop r .leaf) =
            .next { m with alive := fun y => y != b && m.alive y } := by
          simp [Machine.step, target, depth, freed]
        simp only [stepped]
        cases further with
        | inl error => exact Or.inl error
        | inr either =>
          cases either with
          | inl stopped => exact Or.inr (Or.inl stopped)
          | inr ran =>
            obtain ⟨mid, left, rest, went, regs_same, next_same, taken, apart, members, shrinks⟩ :=
              ran
            refine Or.inr (Or.inr ⟨mid, left, rest, went, regs_same, next_same, ?_, apart,
              members, ?_⟩)
            · have first : heldBy m.reg (r :: more) = b :: heldBy m.reg more := by
                simp [heldBy, value.1]
              rw [first]
              simp only [gone, List.contains_iff_mem, among, ite_true]
              exact taken
            · intro x lives
              have before := shrinks x lives
              simp at before
              exact before.2

/-- A call of a function with a role keeps the real memory fitting. -/
theorem role_keeps (role : Role) (calls : Calls) (args : List Val) (luck : Nat → Luck)
    (m : Machine) (g : Ghost) (keeps : Keeps m g) :
    match exec calls role.body luck { m with reg := fun r => args.getD r .null } with
    | .fell after _ => Keeps after (role.ghost args m g)
    | .left after _ => Keeps after (role.ghost args m g)
    | _ => True := by
  cases role with
  | retain =>
    simp only [Role.body, exec, Machine.step]
    cases target : Machine.target { m with reg := fun r => args.getD r .null } 0 with
    | none => trivial
    | some s =>
      have value : args.getD 0 .null = .ptr s ∧ m.alive s = true := target_points target
      simp only [Role.ghost, Role.event, value.1]
      cases g with
      | broken => exact keeps
      | halted => trivial
      | fine live heap => exact shared_keeps 1 _ (keeps.regs _) value.2
  | pick part =>
    simp only [Role.body, exec, Machine.step]
    cases target : Machine.target { m with reg := fun r => args.getD r .null } 0 with
    | none => trivial
    | some s =>
      have value : args.getD 0 .null = .ptr s ∧ m.alive s = true := target_points target
      simp only [Role.ghost, Role.event, value.1]
      cases g with
      | broken => exact keeps
      | halted => trivial
      | fine live heap => exact picked_keeps 1 _ part (keeps.regs _) value.2
  | made count =>
    simp only [Role.body, Role.ghost, Role.event]
    cases g with
    | broken => exact absurd keeps (by simp [Keeps])
    | halted =>
      cases exec calls (given (List.range count) (.act (.make count .leaf))) luck
          { m with reg := fun r => args.getD r .null } <;> trivial
    | fine live heap =>
      obtain ⟨fits, same, under⟩ := keeps
      have ran := given_runs calls (.act (.make count .leaf)) (List.range count) luck
        { m with reg := fun r => args.getD r .null } live fits.distinct same
      cases ran with
      | inl error => rw [error]; trivial
      | inr either =>
        cases either with
        | inl stopped => rw [stopped]; trivial
        | inr went =>
          obtain ⟨mid, left, rest, ran, _, next_same, taken, _, members, shrinks⟩ := went
          rw [ran]
          simp only [exec, Machine.step]
          have next_is : mid.next = m.next := next_same
          have under_mid : ∀ x, mid.alive x = true → x.1 < mid.next := by
            intro x lives
            rw [next_is]
            exact under x (shrinks x lives)
          have grown := grown_stepped count 0 Shape.leaf.width under_mid
          have fresh : (m.next, 0) ∉ left := by
            intro inside
            have lives := shrinks _ ((members _).mp inside)
            have dead := dead_above under (x := (m.next, 0)) rfl
            rw [lives] at dead
            exact absurd dead (by simp)
          have passed : owned live (.make (m.next, 0)
              (heldBy (fun r => args.getD r .null) (List.range count))) =
              some ((m.next, 0) :: left) := by
            have moved : gone live (heldBy (fun r => args.getD r .null) (List.range count)) =
                some left := taken
            simp only [owned, moved]
            simp [fresh]
          obtain ⟨next, did, fits_next⟩ := does_on fits _ passed (make_goes heap _ _)
          rw [did]
          refine ⟨fits_next, ?_, grown.under⟩
          intro x
          constructor
          · intro inside
            cases inside with
            | head =>
              rw [← next_is]
              exact grown.made _ (by simp)
            | tail _ old => simp [Machine.grown, (members x).mp old]
          · intro breathes
            cases grown.kept x breathes with
            | inl was => exact List.mem_cons_of_mem _ ((members x).mpr was)
            | inr new =>
              simp [newKids] at new
              rw [new, next_is]
              exact List.mem_cons_self

/-! The real memory along the run of the code of a function. -/

/-- What the functions of the program do to the real memory when they are called. -/
abbrev Ghosts := Nat → List Val → (Nat → Luck) → Machine → Ghost → Ghost

/-- The real memory after so many rounds of a body. -/
def ghostRounds (body : (Nat → Luck) → Machine → Ended)
    (ghost : (Nat → Luck) → Machine → Ghost → Ghost) :
    Nat → (Nat → Luck) → Machine → Ghost → Ghost
  | 0, _, _, g => g
  | count + 1, luck, m, g =>
    match body luck m with
    | .fell after left => ghostRounds body ghost count left after (ghost luck m g)
    | _ => ghost luck m g

/-- The real memory after the code ran, as far as it ran. It goes the way `exec` goes. -/
def execGhost (calls : Calls) (ghosts : Ghosts) : Code → (Nat → Luck) → Machine → Ghost → Ghost
  | .act a, luck, m, g =>
    match m.step (luck 0) a with
    | .next after => g.acted m (luck 0) a after
    | _ => g
  | .skip, _, _, g => g
  | .seq first second, luck, m, g =>
    match exec calls first luck m with
    | .fell after left =>
      execGhost calls ghosts second left after (execGhost calls ghosts first luck m g)
    | _ => execGhost calls ghosts first luck m g
  | .either yes no, luck, m, g =>
    if (luck 0).yes then execGhost calls ghosts yes (fun i => luck (i + 1)) m g
    else execGhost calls ghosts no (fun i => luck (i + 1)) m g
  | .stop, _, _, g => g
  | .leave, _, _, g => g
  | .loop body, luck, m, g =>
    ghostRounds (exec calls body) (execGhost calls ghosts body) (luck 0).count
      (fun i => luck (i + 1)) m g
  | .call f args _, luck, m, g => ghosts f (args.map m.reg) luck m g
  | .callAny among args _, luck, m, g =>
    match among[(luck 0).index]? with
    | some f => ghosts f (args.map m.reg) (fun i => luck (i + 1)) m g
    | none => g
  | .test r empty full, luck, m, g =>
    match m.reg r with
    | .null => execGhost calls ghosts empty luck m g
    | _ => execGhost calls ghosts full luck m g

/-- The code ended with a machine the real memory fits. -/
def Kept (g : Ghost) : Ended → Prop
  | .left after _ => Keeps after g
  | .fell after _ => Keeps after g
  | _ => True

/-- Every call that comes back keeps the real memory fitting. -/
def CallsKeep (calls : Calls) (ghosts : Ghosts) : Prop :=
  ∀ f args luck m g after result left, Keeps m g → calls f args luck m = .back after result left →
    Keeps after (ghosts f args luck m g)

theorem rounds_keep {body : (Nat → Luck) → Machine → Ended}
    {ghost : (Nat → Luck) → Machine → Ghost → Ghost}
    (kept : ∀ luck m g, Keeps m g → Kept (ghost luck m g) (body luck m)) :
    ∀ (count : Nat) (luck : Nat → Luck) (m : Machine) (g : Ghost), Keeps m g →
      Kept (ghostRounds body ghost count luck m g) (rounds body count luck m)
  | 0, luck, m, g, keeps => keeps
  | count + 1, luck, m, g, keeps => by
    have once := kept luck m g keeps
    simp only [rounds, ghostRounds]
    cases went : body luck m with
    | error => trivial
    | stopped => trivial
    | left after rest =>
      simp only [went] at once
      exact once
    | fell after rest =>
      simp only [went] at once
      exact rounds_keep kept count rest after _ once

/-- The run of the code keeps the real memory fitting, when the calls do. -/
theorem exec_keeps {calls : Calls} {ghosts : Ghosts} (called : CallsKeep calls ghosts) :
    ∀ (code : Code) (luck : Nat → Luck) (m : Machine) (g : Ghost), Keeps m g →
      Kept (execGhost calls ghosts code luck m g) (exec calls code luck m) := by
  intro code
  induction code with
  | act a =>
    intro luck m g keeps
    simp only [exec, execGhost]
    cases moved : m.step (luck 0) a with
    | next after => exact acted_keeps keeps moved
    | stop => trivial
    | error => trivial
  | skip =>
    intro luck m g keeps
    exact keeps
  | seq first second first_keeps second_keeps =>
    intro luck m g keeps
    have once := first_keeps luck m g keeps
    simp only [exec, execGhost]
    cases went : exec calls first luck m with
    | error => trivial
    | stopped => trivial
    | left after rest =>
      simp only [went] at once
      exact once
    | fell after rest =>
      simp only [went] at once
      exact second_keeps rest after _ once
  | either yes no yes_keeps no_keeps =>
    intro luck m g keeps
    simp only [exec, execGhost]
    by_cases way : (luck 0).yes = true
    · rw [if_yes way, if_yes way]
      exact yes_keeps _ m g keeps
    · rw [if_no way, if_no way]
      exact no_keeps _ m g keeps
  | stop =>
    intro luck m g keeps
    trivial
  | leave =>
    intro luck m g keeps
    exact keeps
  | loop body body_keeps =>
    intro luck m g keeps
    simp only [exec, execGhost]
    exact rounds_keep body_keeps _ _ m g keeps
  | call f args into =>
    intro luck m g keeps
    simp only [exec, execGhost]
    cases went : calls f (args.map m.reg) luck m with
    | error => trivial
    | stopped => trivial
    | back after result rest =>
      exact (called f _ luck m g after result rest keeps went).regs _
  | callAny among args into =>
    intro luck m g keeps
    simp only [exec, execGhost]
    cases found : among[(luck 0).index]? with
    | none => trivial
    | some f =>
      simp only []
      cases went : calls f (args.map m.reg) (fun i => luck (i + 1)) m with
      | error => trivial
      | stopped => trivial
      | back after result rest =>
        exact (called f _ _ m g after result rest keeps went).regs _
  | test r empty full empty_keeps full_keeps =>
    intro luck m g keeps
    simp only [exec, execGhost]
    cases m.reg r with
    | null => exact empty_keeps luck m g keeps
    | plain => exact full_keeps luck m g keeps
    | ptr b => exact full_keeps luck m g keeps

/-! The real memory along a graph of blocks, a function and a whole program. -/

/-- The real memory after the graph ran, as far as it ran. It goes the way `Graph.walk`
goes. -/
def walkGhost (calls : Calls) (ghosts : Ghosts) (graph : Graph) :
    Nat → Nat → (Nat → Luck) → Machine → Ghost → Ghost
  | 0, _, _, _, g => g
  | fuel + 1, here, luck, m, g =>
    match graph[here]? with
    | none => g
    | some block =>
      match exec calls block.body luck m with
      | .fell after left =>
        match block.exit with
        | .jump next =>
          walkGhost calls ghosts graph fuel next left after
            (execGhost calls ghosts block.body luck m g)
        | .branch yes no =>
          if (left 0).yes then
            walkGhost calls ghosts graph fuel yes (fun i => left (i + 1)) after
              (execGhost calls ghosts block.body luck m g)
          else
            walkGhost calls ghosts graph fuel no (fun i => left (i + 1)) after
              (execGhost calls ghosts block.body luck m g)
        | .test r empty full =>
          match after.reg r with
          | .null =>
            walkGhost calls ghosts graph fuel empty left after
              (execGhost calls ghosts block.body luck m g)
          | _ =>
            walkGhost calls ghosts graph fuel full left after
              (execGhost calls ghosts block.body luck m g)
        | .leave => execGhost calls ghosts block.body luck m g
        | .stop => execGhost calls ghosts block.body luck m g
      | _ => execGhost calls ghosts block.body luck m g

theorem walk_keeps {calls : Calls} {ghosts : Ghosts} (called : CallsKeep calls ghosts)
    (graph : Graph) :
    ∀ (fuel here : Nat) (luck : Nat → Luck) (m : Machine) (g : Ghost), Keeps m g →
      Kept (walkGhost calls ghosts graph fuel here luck m g) (graph.walk calls fuel here luck m)
  | 0, here, luck, m, g, keeps => trivial
  | fuel + 1, here, luck, m, g, keeps => by
    simp only [Graph.walk, walkGhost]
    cases found : graph[here]? with
    | none => trivial
    | some block =>
      simp only []
      have once := exec_keeps called block.body luck m g keeps
      cases went : exec calls block.body luck m with
      | error => trivial
      | stopped => trivial
      | left after rest =>
        simp only [went] at once
        exact once
      | fell after rest =>
        simp only [went] at once
        have further := fun next luck' =>
          walk_keeps called graph fuel next luck' after _ once
        cases block.exit with
        | jump next => exact further next rest
        | branch yes no =>
          simp only []
          by_cases way : (rest 0).yes = true
          · rw [if_yes way, if_yes way]
            exact further yes _
          · rw [if_no way, if_no way]
            exact further no _
        | test r empty full =>
          simp only []
          cases after.reg r with
          | null => exact further empty rest
          | plain => exact further full rest
          | ptr b => exact further full rest
        | leave => exact once
        | stop => trivial

/-- The real memory after the code of the function ran. -/
def functionGhost (function : Function) (calls : Calls) (ghosts : Ghosts) (luck : Nat → Luck)
    (m : Machine) (g : Ghost) : Ghost :=
  match function.graph with
  | some (graph, _) =>
    walkGhost calls ghosts graph (luck 0).count 0 (fun i => luck (i + 1)) m g
  | none => execGhost calls ghosts function.body luck m g

theorem function_keeps {calls : Calls} {ghosts : Ghosts} (called : CallsKeep calls ghosts)
    (function : Function) (luck : Nat → Luck) (m : Machine) (g : Ghost) (keeps : Keeps m g) :
    Kept (functionGhost function calls ghosts luck m g) (function.run calls luck m) := by
  unfold functionGhost Function.run
  cases function.graph with
  | none => exact exec_keeps called function.body luck m g keeps
  | some pair => exact walk_keeps called pair.1 _ 0 _ m g keeps

/-- The real memory after a call of a function of the program. A function with a role is
one event; any other function is the run of its code. -/
def programGhost (p : Program) (role : Nat → Option Role) : Nat → Ghosts
  | 0 => fun _ _ _ _ g => g
  | fuel + 1 => fun f args luck m g =>
    match role f with
    | some r => r.ghost args m g
    | none =>
      match p f with
      | none => g
      | some function =>
        functionGhost function (p.run fuel) (programGhost p role fuel) luck
          { m with reg := fun r => args.getD r .null } g

/-- Every call of a function of the program that comes back keeps the real memory
fitting. -/
theorem program_keeps (p : Program) (role : Nat → Option Role) (roled : Roled p role) :
    ∀ (fuel : Nat), CallsKeep (p.run fuel) (programGhost p role fuel)
  | 0 => by
    intro f args luck m g after result left _ back
    simp [Program.run] at back
  | fuel + 1 => by
    intro f args luck m g after result left keeps back
    change
      (match p f with
      | none => Called.stopped
      | some function =>
        match function.run (p.run fuel) luck { m with reg := fun r => args.getD r .null } with
        | .fell mid rest => Called.back mid (mid.reg function.out) rest
        | .left mid rest => Called.back mid (mid.reg function.out) rest
        | .stopped => Called.stopped
        | .error => Called.error) = Called.back after result left at back
    simp only [programGhost]
    cases is_role : role f with
    | some r =>
      obtain ⟨function, known, body, out, flat⟩ := roled f r is_role
      simp only [known, Function.run, flat, body] at back
      have kept := role_keeps r (p.run fuel) args luck m g keeps
      cases went : exec (p.run fuel) r.body luck { m with reg := fun r => args.getD r .null } with
      | error =>
        rw [went] at back
        cases back
      | stopped =>
        rw [went] at back
        cases back
      | left mid rest =>
        simp only [went] at kept
        simp only [went, Called.back.injEq] at back
        rw [← back.1]
        exact kept
      | fell mid rest =>
        simp only [went] at kept
        simp only [went, Called.back.injEq] at back
        rw [← back.1]
        exact kept
    | none =>
      simp only []
      cases known : p f with
      | none => simp [known] at back
      | some function =>
        simp only [known] at back
        have kept := function_keeps (program_keeps p role roled fuel) function luck
          { m with reg := fun r => args.getD r .null } g (keeps.regs _)
        cases went : function.run (p.run fuel) luck
            { m with reg := fun r => args.getD r .null } with
        | error =>
        rw [went] at back
        cases back
        | stopped =>
        rw [went] at back
        cases back
        | left mid rest =>
          simp only [went] at kept
          simp only [went, Called.back.injEq] at back
          rw [← back.1]
          exact kept
        | fell mid rest =>
          simp only [went] at kept
          simp only [went, Called.back.injEq] at back
          rw [← back.1]
          exact kept

theorem keeps_initial : Keeps Machine.initial (.fine [] Heap.initial) :=
  ⟨initial_fits, by simp [Machine.initial], by simp [Machine.initial]⟩

/-- The claim for a whole program: when every function passes against its signature, and
the functions with roles are written as their roles say, a run of the function that takes
nothing and gives nothing makes no memory error in the real memory with its counts, and no
real block is alive at the end: neither a value with a count, nor a value or a text inside
another. On the way, after every act and every call, every block that is alive tells a
holder of a real value that is alive (`acted_keeps`, `program_keeps`). -/
theorem whole_is_clean (p : Program) (passes : p.Passes) (role : Nat → Option Role)
    (roled : Roled p role) (main : Nat) (function : Function) (is_main : p main = some function)
    (no_params : function.sig.params = []) (no_result : function.sig.gives = .nothing)
    (fuel : Nat) (luck : Nat → Luck) :
    match p.run fuel main [] luck .initial with
    | .error => False
    | .stopped => True
    | .back m _ _ =>
      (∀ x, m.alive x = false) ∧
        (programGhost p role fuel main [] luck .initial (.fine [] Heap.initial)).Clean := by
  have clean := program_is_clean p passes main function is_main no_params no_result fuel luck
  cases went : p.run fuel main [] luck .initial with
  | error => simp [went] at clean
  | stopped => trivial
  | back m result rest =>
    simp only [went] at clean
    refine ⟨clean, ?_⟩
    have kept := program_keeps p role roled fuel main [] luck .initial (.fine [] Heap.initial) m
      result rest keeps_initial went
    cases ghost : programGhost p role fuel main [] luck .initial (.fine [] Heap.initial) with
    | broken =>
      rw [ghost] at kept
      exact kept
    | halted => trivial
    | fine live heap =>
      rw [ghost] at kept
      obtain ⟨fits, same, _⟩ := kept
      have none_left : live = [] := by
        cases live with
        | nil => rfl
        | cons x others =>
          have lives := (same x).mp (by simp)
          rw [clean x] at lives
          exact absurd lives (by simp)
      subst none_left
      exact none_alive fits

/-! A program written as a list: ordinary functions, and helpers with roles. -/

/-- A holder, as the ledger sees it: a block without parts. -/
def holder (pass : Pass) : Param := ⟨pass, .leaf, false, [], false⟩

/-- The signature of a function with the role. -/
def Role.sig : Role → Signature
  | .retain => { params := [holder .read], gives := .fresh .leaf [] }
  | .pick _ => { params := [holder .read], gives := .fresh .leaf [] }
  | .made count => { params := List.replicate count (holder .own), gives := .fresh .leaf [] }

/-- The function with the role, as the compiler would give it to the ledger. -/
def Role.function (role : Role) : Function :=
  { sig := role.sig, body := role.body, out := role.out }

/-- One function of a program: an ordinary one, or a helper with a role. -/
inductive Entry where
  | plain (function : Function)
  | helper (role : Role)

def Entry.function : Entry → Function
  | .plain function => function
  | .helper role => role.function

def Entry.role : Entry → Option Role
  | .plain _ => none
  | .helper role => some role

/-- The program of the list. -/
def programOf (entries : List Entry) : Program := Program.of (entries.map Entry.function)

/-- The roles of the functions of the list. -/
def rolesOf (entries : List Entry) (f : Nat) : Option Role :=
  match entries[f]? with
  | some entry => entry.role
  | none => none

theorem entries_roled (entries : List Entry) : Roled (programOf entries) (rolesOf entries) := by
  intro f r is_role
  unfold rolesOf at is_role
  cases found : entries[f]? with
  | none => simp [found] at is_role
  | some entry =>
    simp only [found] at is_role
    cases entry with
    | plain function => simp [Entry.role] at is_role
    | helper role =>
      simp only [Entry.role, Option.some.injEq] at is_role
      subst is_role
      refine ⟨role.function, ?_, rfl, rfl, rfl⟩
      simp [programOf, Program.of, found, Entry.function]

/-- The claim for a program written as a list, with a test that can be run. -/
theorem entries_are_clean (entries : List Entry)
    (all : Program.allPass (entries.map Entry.function) = true) (main : Nat)
    (function : Function) (is_main : (programOf entries) main = some function)
    (no_params : function.sig.params = []) (no_result : function.sig.gives = .nothing)
    (fuel : Nat) (luck : Nat → Luck) :
    match (programOf entries).run fuel main [] luck .initial with
    | .error => False
    | .stopped => True
    | .back m _ _ =>
      (∀ x, m.alive x = false) ∧
        (programGhost (programOf entries) (rolesOf entries) fuel main [] luck .initial
          (.fine [] Heap.initial)).Clean :=
  whole_is_clean (programOf entries) (Program.of_passes _ all) (rolesOf entries)
    (entries_roled entries) main function is_main no_params no_result fuel luck

/-! Examples. -/

/-- `function label(): string` -/
def eLabel : Entry :=
  .plain { sig := { params := [], gives := .fresh .leaf [] }, body := Act.make 0 .leaf, out := 0 }

/-- The release of a holder. -/
def eRelease : Entry :=
  .plain { sig := { params := [holder .own], gives := .nothing }, body := Act.drop 0 .leaf, out := 1 }

/-- `label`, `new Point(name)`, one more holder, the name of a point, the release,
`new Line(from, to)`. -/
def helpers : List Entry :=
  [eLabel, .helper (.made 1), .helper .retain, .helper (.pick 0), eRelease, .helper (.made 2)]

/-- `const point = new Point(label()); const other = point;` the first holder lets go,
`const name = other.name;` taken as a holder of the text, and the rest lets go. -/
def eMain : Entry :=
  .plain
    { sig := { params := [], gives := .nothing }
      body := .all [.call 0 [] 0, .call 1 [0] 1, .call 2 [1] 2, .call 4 [1] 3, .call 3 [2] 4,
        .call 4 [2] 3, .call 4 [4] 3]
      out := 3 }

/-- Two holders of one point are put into a list, and the list is freed with its items. -/
def eListMain : Entry :=
  .plain
    { sig := { params := [], gives := .nothing }
      body := .all [Act.make 5 (.list .leaf), .call 0 [] 0, .call 1 [0] 1, .call 2 [1] 2,
        Act.push 5 0 1, Act.push 5 0 2, Act.drop 5 (.list .leaf)]
      out := 3 }

/-- `new Line(new Point(label()), new Point(label()))`; the first point is taken out of the
line, the line lets go, and then the point does. -/
def eLineMain : Entry :=
  .plain
    { sig := { params := [], gives := .nothing }
      body := .all [.call 0 [] 0, .call 1 [0] 1, .call 0 [] 0, .call 1 [0] 2, .call 5 [1, 2] 3,
        .call 3 [3] 4, .call 4 [3] 6, .call 4 [4] 6]
      out := 6 }

/-- A point is made and never let go. -/
def eLeakMain : Entry :=
  .plain
    { sig := { params := [], gives := .nothing }
      body := .all [.call 0 [] 0, .call 1 [0] 1], out := 3 }

/-- The real memory after a run of the function `main`: how many real blocks were made and
how many are alive. `none`: the real memory made an error, or the program stopped. -/
def realAfter (entries : List Entry) (main : Nat) : Option (Nat × Nat) :=
  match programGhost (programOf entries) (rolesOf entries) 12 main []
      (fun _ => { count := 2, index := 0, goes := fun _ => true }) .initial
      (.fine [] Heap.initial) with
  | .fine _ heap => some (heap.next, ((List.range heap.next).filter heap.alive).length)
  | _ => none

example : Program.allPass ((helpers ++ [eMain]).map Entry.function) = true := by native_decide
example : realAfter (helpers ++ [eMain]) 6 = some (2, 0) := by native_decide
example : Program.allPass ((helpers ++ [eListMain]).map Entry.function) = true := by native_decide
example : realAfter (helpers ++ [eListMain]) 6 = some (3, 0) := by native_decide
example : Program.allPass ((helpers ++ [eLineMain]).map Entry.function) = true := by native_decide
example : realAfter (helpers ++ [eLineMain]) 6 = some (5, 0) := by native_decide
example : Program.allPass ((helpers ++ [eLeakMain]).map Entry.function) = false := by native_decide
example : realAfter (helpers ++ [eLeakMain]) 6 = some (2, 2) := by native_decide

end Tz.Ledger.Insides

#print axioms Tz.Ledger.Insides.whole_is_clean
