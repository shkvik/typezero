/-!
Values with a count: one block that many may hold, with a number in it that says how many
do. The code adds one to the number when a new holder appears and takes one off when a
holder lets go; the block is freed when the number comes to nothing.

The check of the ledger knows no counts. It sees every holder as an owner of its own: a new
holder is a new value, and a holder that lets go is a value that is freed. This file proves
that this is enough. When the holders are used as owners may be used, each made once, used
only while it lives, let go once, and none left at the end, then the real block with its
count is never touched after it was freed, is never freed twice, and is freed at the end.
-/

namespace Tz.Ledger.Counts

/-- What the code does with the holders of one value. -/
inductive Event where
  /-- The value is made; `t` is its first holder. -/
  | make (t : Nat)
  /-- The holder `s` is copied: the count goes up, `t` is a new holder. -/
  | share (t s : Nat)
  /-- The value is read through the holder `t`. -/
  | use (t : Nat)
  /-- The holder `t` lets go: the count goes down, and at nothing the block is freed. -/
  | drop (t : Nat)
  deriving Repr

/-- The real block: whether it was made, whether it is alive, and its count. -/
structure Block where
  made : Bool
  alive : Bool
  count : Nat
  deriving Repr

/-- One step of the machine. `none` is a memory error: the block is touched when it is not
alive. The machine does not know the holders, only the count. -/
def Block.step (b : Block) : Event → Option Block
  | .make _ => if b.made then none else some { made := true, alive := true, count := 1 }
  | .share _ _ => if b.alive then some { b with count := b.count + 1 } else none
  | .use _ => if b.alive then some b else none
  | .drop _ =>
    if b.alive then
      if b.count = 1 then some { b with alive := false, count := 0 }
      else some { b with count := b.count - 1 }
    else none

def Block.run (b : Block) : List Event → Option Block
  | [] => some b
  | event :: rest => (b.step event).bind fun after => after.run rest

/-- What the check knows: whether the value was made, and the holders that live. -/
structure Holders where
  made : Bool
  live : List Nat

/-- One step of the check: a holder is used as an owner may be used. `none`: refused. -/
def Holders.step (h : Holders) : Event → Option Holders
  | .make t => if h.made then none else some { made := true, live := [t] }
  | .share t s =>
    if h.live.contains s && !h.live.contains t then some { h with live := t :: h.live }
    else none
  | .use t => if h.live.contains t then some h else none
  | .drop t => if h.live.contains t then some { h with live := h.live.erase t } else none

def Holders.run (h : Holders) : List Event → Option Holders
  | [] => some h
  | event :: rest => (h.step event).bind fun after => after.run rest

/-- The count is the number of holders that live, and the block lives while one does. -/
structure Fits (h : Holders) (b : Block) : Prop where
  made : b.made = h.made
  distinct : h.live.Nodup
  count : b.count = h.live.length
  alive : b.alive = !h.live.isEmpty

theorem step_fits {h after : Holders} {b : Block} (fits : Fits h b) (event : Event)
    (passed : h.step event = some after) :
    ∃ next, b.step event = some next ∧ Fits after next := by
  have living : ∀ {t : Nat}, t ∈ h.live → b.alive = true := by
    intro t among
    rw [fits.alive]
    cases live : h.live with
    | nil => simp [live] at among
    | cons first rest => rfl
  cases event with
  | make t =>
    simp [Holders.step] at passed
    obtain ⟨not_yet, same⟩ := passed
    subst same
    have not_made : b.made = false := fits.made.trans not_yet
    refine ⟨{ made := true, alive := true, count := 1 }, by simp [Block.step, not_made], ?_⟩
    exact { made := rfl, distinct := by simp, count := rfl, alive := rfl }
  | share t s =>
    simp [Holders.step] at passed
    obtain ⟨⟨among, fresh⟩, same⟩ := passed
    subst same
    refine ⟨{ b with count := b.count + 1 }, by simp [Block.step, living among], ?_⟩
    exact { made := fits.made, distinct := List.nodup_cons.mpr ⟨fresh, fits.distinct⟩,
            count := by simp [fits.count], alive := living among }
  | use t =>
    simp [Holders.step] at passed
    obtain ⟨among, same⟩ := passed
    subst same
    exact ⟨b, by simp [Block.step, living among], fits⟩
  | drop t =>
    simp [Holders.step] at passed
    obtain ⟨among, same⟩ := passed
    subst same
    have shorter : (h.live.erase t).length = h.live.length - 1 :=
      List.length_erase_of_mem among
    have count := fits.count
    have some : 0 < h.live.length := List.length_pos_of_mem among
    by_cases last : b.count = 1
    · refine ⟨{ b with alive := false, count := 0 }, by simp [Block.step, living among, last],
        ?_⟩
      have none_left : (h.live.erase t).length = 0 := by omega
      have empty : h.live.erase t = [] := List.eq_nil_of_length_eq_zero none_left
      exact { made := fits.made, distinct := fits.distinct.erase t,
              count := by simp [empty], alive := by simp [empty] }
    · refine ⟨{ b with count := b.count - 1 }, by simp [Block.step, living among, last], ?_⟩
      have more : 0 < (h.live.erase t).length := by omega
      have full : (h.live.erase t).isEmpty = false := by
        cases left : h.live.erase t with
        | nil => simp [left] at more
        | cons first rest => rfl
      exact { made := fits.made, distinct := fits.distinct.erase t,
              count := by show b.count - 1 = (h.live.erase t).length; omega,
              alive := by show b.alive = !(h.live.erase t).isEmpty; rw [full, living among]; rfl }

theorem run_fits : ∀ (events : List Event) {h last : Holders} {b : Block}, Fits h b →
    h.run events = some last → ∃ final, b.run events = some final ∧ Fits last final
  | [], h, last, b, fits, passed => by
    simp only [Holders.run, Option.some.injEq] at passed
    subst passed
    exact ⟨b, rfl, fits⟩
  | event :: rest, h, last, b, fits, passed => by
    unfold Holders.run at passed
    cases stepped : h.step event with
    | none => simp [stepped] at passed
    | some after =>
      simp only [stepped, Option.bind] at passed
      obtain ⟨next, moved, fits_next⟩ := step_fits fits event stepped
      obtain ⟨final, ran, fits_final⟩ := run_fits rest fits_next passed
      exact ⟨final, by simp [Block.run, moved, ran], fits_final⟩

/-- The claim: when the holders of a value are used as owners may be used, and none is
left at the end, the block with its count is never touched after it was freed, is not
freed twice, and is not alive at the end. -/
theorem counted_is_clean (events : List Event) (last : Holders)
    (passed : (Holders.mk false []).run events = some last) (none_left : last.live = []) :
    ∃ final, (Block.mk false false 0).run events = some final ∧ final.alive = false := by
  obtain ⟨final, ran, fits⟩ :=
    run_fits events (b := Block.mk false false 0) ⟨rfl, List.nodup_nil, rfl, rfl⟩ passed
  refine ⟨final, ran, ?_⟩
  rw [fits.alive, none_left]
  rfl

/-- `const a = make(); const b = a; use(a); drop(a); use(b); drop(b);` -/
def twoHolders : List Event := [.make 0, .share 1 0, .use 0, .drop 0, .use 1, .drop 1]

/-- The second holder is used after both let go. -/
def usedAfter : List Event := [.make 0, .share 1 0, .drop 0, .drop 1, .use 1]

/-- One holder lets go twice while the other still reads. -/
def droppedTwice : List Event := [.make 0, .share 1 0, .drop 0, .drop 0, .use 1]

/-- The check lets the events pass and no holder is left. -/
def accepts (events : List Event) : Bool :=
  match (Holders.mk false []).run events with
  | some last => last.live.isEmpty
  | none => false

/-- The real block is touched when it is not alive, or is alive at the end. -/
def breaks (events : List Event) : Bool :=
  match (Block.mk false false 0).run events with
  | some final => final.alive
  | none => true

example : accepts twoHolders = true := by decide
example : breaks twoHolders = false := by decide
example : accepts usedAfter = false := by decide
example : breaks usedAfter = true := by decide
example : accepts droppedTwice = false := by decide
example : breaks droppedTwice = true := by decide

end Tz.Ledger.Counts

#print axioms Tz.Ledger.Counts.counted_is_clean
