import Tz.Ledger.Safety
import Tz.Ledger.Insides

/-!
How the holders of values with a count are told to the ledger, and why that is enough.

The ledger knows no counts. Every holder is told to it as a block without parts of its own:
a new holder is a new block, a read through a holder is a read of its block, a holder that
lets go is a block that is freed, and a holder that is put into a new value is a block that
is given away. This file proves that when the ledger lets the acts told so pass, the
holders are used as owners may be used and none is left; so, by `inside_is_clean`, the real
blocks with their counts, and all they hold, are never touched after they were freed, never
freed twice, and not alive at the end.

The claim is for a function without branches and calls, as `accepted_is_clean` is. `Whole`
proves it for a whole program.
-/

namespace Tz.Ledger.Insides

open Tz.Ledger

/-- What an event is for one holder: it appears, it is read through, or it is no more. -/
inductive Move where
  | born (t : Nat)
  | touch (t : Nat)
  | die (t : Nat)
  deriving Repr

/-- The event, holder by holder. -/
def moves : Event Nat → List Move
  | .make t kids => kids.map .die ++ [.born t]
  | .share t s => [.touch s, .born t]
  | .pick t s _ => [.touch s, .born t]
  | .use t => [.touch t]
  | .look t _ => [.touch t]
  | .drop t => [.die t]

/-- The act of the machine the move is told as: the register has the number of the
holder. -/
def Move.act : Move → Act
  | .born t => .make t .leaf
  | .touch t => .read t
  | .die t => .drop t .leaf

/-- The events as the acts the ledger reads. -/
def told (events : List (Event Nat)) : List Act := (events.flatMap moves).map Move.act

/-- One step of the check of owners, holder by holder. -/
def stepped (live : List Nat) : Move → Option (List Nat)
  | .born t => if live.contains t then none else some (t :: live)
  | .touch t => if live.contains t then some live else none
  | .die t => if live.contains t then some (live.erase t) else none

def steppedAll (live : List Nat) : List Move → Option (List Nat)
  | [] => some live
  | move :: rest => (stepped live move).bind fun after => steppedAll after rest

theorem steppedAll_append :
    ∀ (first second : List Move) (live : List Nat),
      steppedAll live (first ++ second) =
        (steppedAll live first).bind fun mid => steppedAll mid second
  | [], second, live => by simp [steppedAll]
  | move :: rest, second, live => by
    simp only [List.cons_append, steppedAll]
    cases stepped live move with
    | none => rfl
    | some after => exact steppedAll_append rest second after

theorem steppedAll_dies :
    ∀ (kids live : List Nat), steppedAll live (kids.map .die) = gone live kids
  | [], live => rfl
  | k :: rest, live => by
    simp only [List.map_cons, steppedAll, stepped, gone]
    by_cases among : k ∈ live
    · simp [among, steppedAll_dies rest (live.erase k)]
    · simp [among]

/-- The check of owners, event by event, is the check holder by holder. -/
theorem stepped_moves (live : List Nat) (event : Event Nat) :
    steppedAll live (moves event) = owned live event := by
  cases event with
  | make t kids =>
    simp only [moves, steppedAll_append, steppedAll_dies, owned]
    cases gone live kids with
    | none => rfl
    | some left =>
      simp only [Option.bind, steppedAll, stepped]
      by_cases taken : t ∈ left <;> simp [taken]
  | share t s =>
    simp only [moves, steppedAll, stepped, owned]
    by_cases has : s ∈ live <;> by_cases taken : t ∈ live <;>
      simp [has, taken]
  | pick t s i =>
    simp only [moves, steppedAll, stepped, owned]
    by_cases has : s ∈ live <;> by_cases taken : t ∈ live <;>
      simp [has, taken]
  | use t =>
    simp only [moves, steppedAll, stepped, owned]
    by_cases has : t ∈ live <;> simp [has]
  | look t i =>
    simp only [moves, steppedAll, stepped, owned]
    by_cases has : t ∈ live <;> simp [has]
  | drop t =>
    simp only [moves, steppedAll, stepped, owned]
    by_cases has : t ∈ live <;> simp [has]

theorem steppedAll_events :
    ∀ (events : List (Event Nat)) (live : List Nat),
      steppedAll live (events.flatMap moves) = ownedAll live events
  | [], live => rfl
  | event :: rest, live => by
    simp only [List.flatMap_cons, steppedAll_append, stepped_moves, ownedAll]
    cases owned live event with
    | none => rfl
    | some after => exact steppedAll_events rest after

/-! The machine of the ledger and the check of owners go the same way. -/

theorem target_holds {m : Machine} {r : Nat} {b : Blk} (target : m.target r = some b) :
    m.reg r = .ptr b ∧ m.alive b = true := by
  unfold Machine.target at target
  cases value : m.reg r with
  | null => simp [value] at target
  | plain => simp [value] at target
  | ptr x =>
    simp only [value] at target
    by_cases lives : m.alive x = true
    · simp only [lives, ite_true, Option.some.injEq] at target
      subst target
      exact ⟨rfl, lives⟩
    · simp [lives] at target

theorem holds_target {m : Machine} {r : Nat} {b : Blk} (value : m.reg r = .ptr b)
    (lives : m.alive b = true) : m.target r = some b := by
  simp [Machine.target, value, lives]

/-- A block without parts that is alive is freed alone. -/
theorem freed_leaf (cells : Blk → Nat → List Blk) (size : Blk → Nat) (fuel : Nat) (b : Blk)
    (alive : Blk → Bool) (lives : alive b = true) :
    freeTree cells size (fuel + 1) .leaf b alive = .ok (fun y => y != b && alive y) := by
  simp [freeTree, freeAll, freeBlock, freeParts, lives, Shape.width, Shape.flat, Shape.widthIn]

/-- What the check of owners knows fits the machine: every holder that lives has a block of
its own that is alive, and no other register leads to a block that is alive. -/
structure Tells (live : List Nat) (m : Machine) : Prop where
  distinct : live.Nodup
  points : ∀ t ∈ live, ∃ x, m.reg t = .ptr x ∧ m.alive x = true
  apart : ∀ t ∈ live, ∀ u ∈ live, m.reg t = m.reg u → t = u
  rest : ∀ t x, t ∉ live → m.reg t = .ptr x → m.alive x = false
  below : ∀ t x, m.reg t = .ptr x → x.1 < m.next
  under : ∀ x, m.alive x = true → x.1 < m.next

/-- A block that is alive and that no register leads to. -/
structure Lost (m : Machine) (x : Blk) : Prop where
  alive : m.alive x = true
  unseen : ∀ r, m.reg r ≠ .ptr x
  under : x.1 < m.next

theorem tells_initial : Tells [] Machine.initial :=
  { distinct := List.nodup_nil
    points := by simp
    apart := by simp
    rest := by simp [Machine.initial]
    below := by simp [Machine.initial]
    under := by simp [Machine.initial] }

/-- A block no register leads to stays alive to the end. -/
theorem lost_stays :
    ∀ (steps : List Move) (m final : Machine) (luck : Nat → Luck) (x : Blk), Lost m x →
      run luck (steps.map Move.act) m = .done final → final.alive x = true
  | [], m, final, luck, x, lost, ran => by
    simp only [List.map_nil, run, Outcome.done.injEq] at ran
    subst ran
    exact lost.alive
  | move :: rest, m, final, luck, x, lost, ran => by
    simp only [List.map_cons, run] at ran
    cases move with
    | born t =>
      simp only [Move.act, Machine.step] at ran
      refine lost_stays rest _ final _ x ?_ ran
      exact
        { alive := by simp [Machine.grown, lost.alive]
          unseen := by
            intro r same
            by_cases here : r = t
            · simp [Machine.grown, here] at same
              have under := lost.under
              rw [← same] at under
              simp at under
            · simp [Machine.grown, here] at same
              exact lost.unseen r same
          under := by
            have under := lost.under
            simp [Machine.grown]
            omega }
    | touch t =>
      simp only [Move.act, Machine.step] at ran
      cases target : m.target t with
      | none => simp [target] at ran
      | some b =>
        simp only [target] at ran
        exact lost_stays rest m final _ x lost ran
    | die t =>
      simp only [Move.act, Machine.step] at ran
      cases target : m.target t with
      | none => simp [target] at ran
      | some b =>
        simp only [target] at ran
        obtain ⟨value, lives⟩ := target_holds target
        cases depth : (luck 0).deep with
        | zero =>
          simp [depth, freeTree, freeAll, freeBlock, lives] at ran
        | succ fuel =>
          rw [depth, freed_leaf _ _ fuel b m.alive lives] at ran
          refine lost_stays rest _ final _ x ?_ ran
          have other : x ≠ b := fun same => lost.unseen t (same ▸ value)
          exact
            { alive := by simp [other, lost.alive]
              unseen := lost.unseen
              under := lost.under }

/-- When the machine runs the acts to the end with no memory error and leaves no block
alive, the check of owners lets the moves pass, and what it knows fits the machine at the
end. -/
theorem moves_tell :
    ∀ (steps : List Move) (live : List Nat) (m final : Machine) (luck : Nat → Luck),
      Tells live m → run luck (steps.map Move.act) m = .done final →
      (∀ x, final.alive x = false) →
      ∃ last, steppedAll live steps = some last ∧ Tells last final
  | [], live, m, final, luck, tells, ran, _ => by
    simp only [List.map_nil, run, Outcome.done.injEq] at ran
    subst ran
    exact ⟨live, rfl, tells⟩
  | move :: rest, live, m, final, luck, tells, ran, clean => by
    simp only [List.map_cons, run] at ran
    cases move with
    | born t =>
      simp only [Move.act, Machine.step] at ran
      by_cases among : t ∈ live
      · obtain ⟨x, value, lives⟩ := tells.points t among
        have lost : Lost (m.grown t 0 Shape.leaf.width) x :=
          { alive := by simp [Machine.grown, lives]
            unseen := by
              intro r same
              by_cases here : r = t
              · simp [Machine.grown, here] at same
                have under := tells.under x lives
                rw [← same] at under
                simp at under
              · simp [Machine.grown, here] at same
                by_cases inside : r ∈ live
                · exact here (tells.apart r inside t among (same.trans value.symm))
                · have dead := tells.rest r x inside same
                  rw [lives] at dead
                  exact absurd dead (by simp)
            under := by
              have under := tells.under x lives
              simp [Machine.grown]
              omega }
        have stays := lost_stays rest _ final _ x lost ran
        rw [clean x] at stays
        exact absurd stays (by simp)
      · have tells_after : Tells (t :: live) (m.grown t 0 Shape.leaf.width) :=
          { distinct := List.nodup_cons.mpr ⟨among, tells.distinct⟩
            points := by
              intro u inside
              by_cases here : u = t
              · exact ⟨(m.next, 0), by simp [Machine.grown, here], by simp [Machine.grown]⟩
              · have before : u ∈ live := by
                  cases inside with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                obtain ⟨x, value, lives⟩ := tells.points u before
                exact ⟨x, by simp [Machine.grown, here, value], by simp [Machine.grown, lives]⟩
            apart := by
              intro u inside v within same
              by_cases here : u = t
              · by_cases there : v = t
                · rw [here, there]
                · have before : v ∈ live := by
                    cases within with
                    | head => exact absurd rfl there
                    | tail _ further => exact further
                  obtain ⟨x, value, _⟩ := tells.points v before
                  simp [Machine.grown, here, there, value] at same
                  have under := tells.below v x value
                  rw [← same] at under
                  simp at under
              · have before : u ∈ live := by
                  cases inside with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                by_cases there : v = t
                · obtain ⟨x, value, _⟩ := tells.points u before
                  simp [Machine.grown, here, there, value] at same
                  have under := tells.below u x value
                  rw [same] at under
                  simp at under
                · have after : v ∈ live := by
                    cases within with
                    | head => exact absurd rfl there
                    | tail _ further => exact further
                  simp [Machine.grown, here, there] at same
                  exact tells.apart u before v after same
            rest := by
              intro u x outside value
              have other : u ≠ t := fun same => outside (by simp [same])
              have before : u ∉ live := fun inside => outside (by simp [inside])
              simp [Machine.grown, other] at value
              have dead := tells.rest u x before value
              have under := tells.below u x value
              have fresh : x ≠ (m.next, 0) := by
                intro same
                rw [same] at under
                simp at under
              simp [Machine.grown, newKids, fresh, dead]
            below := by
              intro u x value
              by_cases here : u = t
              · simp [Machine.grown, here] at value
                rw [← value]
                simp [Machine.grown]
              · simp [Machine.grown, here] at value
                have under := tells.below u x value
                simp [Machine.grown]
                omega
            under := by
              intro x lives
              simp [Machine.grown, newKids] at lives
              cases lives with
              | inl new =>
                rw [new]
                simp [Machine.grown]
              | inr old =>
                have under := tells.under x old
                simp [Machine.grown]
                omega }
        obtain ⟨last, passed, tells_last⟩ :=
          moves_tell rest (t :: live) _ final _ tells_after ran clean
        exact ⟨last, by simp [steppedAll, stepped, among, passed], tells_last⟩
    | touch t =>
      simp only [Move.act, Machine.step] at ran
      cases target : m.target t with
      | none => simp [target] at ran
      | some b =>
        simp only [target] at ran
        obtain ⟨value, lives⟩ := target_holds target
        have among : t ∈ live := by
          apply Classical.byContradiction
          intro outside
          have dead := tells.rest t b outside value
          rw [lives] at dead
          exact absurd dead (by simp)
        obtain ⟨last, passed, tells_last⟩ := moves_tell rest live m final _ tells ran clean
        exact ⟨last, by simp [steppedAll, stepped, among, passed], tells_last⟩
    | die t =>
      simp only [Move.act, Machine.step] at ran
      cases target : m.target t with
      | none => simp [target] at ran
      | some b =>
        simp only [target] at ran
        obtain ⟨value, lives⟩ := target_holds target
        have among : t ∈ live := by
          apply Classical.byContradiction
          intro outside
          have dead := tells.rest t b outside value
          rw [lives] at dead
          exact absurd dead (by simp)
        cases depth : (luck 0).deep with
        | zero =>
          simp [depth, freeTree, freeAll, freeBlock, lives] at ran
        | succ fuel =>
          rw [depth, freed_leaf _ _ fuel b m.alive lives] at ran
          have tells_after :
              Tells (live.erase t) { m with alive := fun y => y != b && m.alive y } :=
            { distinct := tells.distinct.erase t
              points := by
                intro u inside
                have still := (tells.distinct.mem_erase_iff).mp inside
                obtain ⟨x, has, breathes⟩ := tells.points u still.2
                have other : x ≠ b := by
                  intro same
                  rw [same] at has
                  exact still.1 (tells.apart u still.2 t among (has.trans value.symm))
                exact ⟨x, has, by simp [other, breathes]⟩
              apart := by
                intro u inside v within same
                have first := (tells.distinct.mem_erase_iff).mp inside
                have second := (tells.distinct.mem_erase_iff).mp within
                exact tells.apart u first.2 v second.2 same
              rest := by
                intro u x outside has
                by_cases here : u = t
                · rw [here, value] at has
                  simp at has
                  simp [has]
                · have before : u ∉ live := fun inside =>
                    outside ((tells.distinct.mem_erase_iff).mpr ⟨here, inside⟩)
                  have dead := tells.rest u x before has
                  simp [dead]
              below := tells.below
              under := by
                intro x breathes
                simp at breathes
                exact tells.under x breathes.2 }
          obtain ⟨last, passed, tells_last⟩ :=
            moves_tell rest (live.erase t) _ final _ tells_after ran clean
          exact ⟨last, by simp [steppedAll, stepped, among, passed], tells_last⟩

/-- With a machine that can go one block deep, the acts never stop the program. -/
theorem never_stops :
    ∀ (steps : List Move) (m : Machine) (luck : Nat → Luck), (∀ i, 0 < (luck i).deep) →
      run luck (steps.map Move.act) m ≠ .stopped
  | [], m, luck, _ => by simp [run]
  | move :: rest, m, luck, deep => by
    have further := fun after =>
      never_stops rest after (fun i => luck (i + 1)) (fun i => deep (i + 1))
    simp only [List.map_cons, run]
    cases move with
    | born t =>
      simp only [Move.act, Machine.step]
      exact further _
    | touch t =>
      simp only [Move.act, Machine.step]
      cases target : m.target t with
      | none => simp
      | some b => exact further m
    | die t =>
      simp only [Move.act, Machine.step]
      cases target : m.target t with
      | none => simp
      | some b =>
        obtain ⟨_, lives⟩ := target_holds target
        have some := deep 0
        cases depth : (luck 0).deep with
        | zero => omega
        | succ fuel =>
          simp only [freed_leaf _ _ fuel b m.alive lives]
          exact further _

/-- The claim: when the ledger lets the acts pass that tell the holders as owners, no real
block is touched after it was freed, none is freed twice, and none is alive at the end:
neither a value with a count the program holds, nor a value or a text inside another. -/
theorem told_is_clean (events : List (Event Nat))
    (accepted : Tz.Ledger.accepts (told events) = true) : (Heap.initial.run events).Clean := by
  have clean := accepted_is_clean (told events) accepted
    (fun _ => { count := 0, index := 0, goes := fun _ => true })
  have moving := never_stops (events.flatMap moves) Machine.initial
    (fun _ => { count := 0, index := 0, goes := fun _ => true }) (fun _ => by decide)
  unfold told at clean
  cases ran : run (fun _ => { count := 0, index := 0, goes := fun _ => true })
      ((events.flatMap moves).map Move.act) Machine.initial with
  | error => simp [ran, Outcome.Clean] at clean
  | stopped => exact absurd ran moving
  | done final =>
    simp only [ran, Outcome.Clean] at clean
    obtain ⟨last, passed, tells⟩ :=
      moves_tell (events.flatMap moves) [] Machine.initial final _ tells_initial ran clean
    have none_left : last = [] := by
      cases last with
      | nil => rfl
      | cons t others =>
        obtain ⟨x, _, lives⟩ := tells.points t (by simp)
        rw [clean x] at lives
        exact absurd lives (by simp)
    subst none_left
    rw [steppedAll_events] at passed
    exact inside_is_clean events passed

/-! The examples of `Insides`, told to the ledger: it lets the good ones pass and refuses
the bad ones. -/

example : Tz.Ledger.accepts (told twoHolders) = true := by native_decide
example : Tz.Ledger.accepts (told takenOut) = true := by native_decide
example : Tz.Ledger.accepts (told heldByTwo) = true := by native_decide
example : Tz.Ledger.accepts (told pastTheEnd) = true := by native_decide
example : Tz.Ledger.accepts (told lookedAfter) = false := by native_decide
example : Tz.Ledger.accepts (told usedAfterPut) = false := by native_decide
example : Tz.Ledger.accepts (told putTwice) = false := by native_decide
example : Tz.Ledger.accepts (told droppedTwice) = false := by native_decide
example : Tz.Ledger.accepts (told neverLetGo) = false := by native_decide
example : Tz.Ledger.accepts (told heldOver) = false := by native_decide

end Tz.Ledger.Insides

#print axioms Tz.Ledger.Insides.told_is_clean
