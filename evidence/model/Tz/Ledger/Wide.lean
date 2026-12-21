import Tz.Ledger.Unzooms

/-!
A call with blocks inside values among its arguments is what its signature says, when the
calls with whole values are.
-/

namespace Tz.Ledger

open Check

/-- What the end of a call must be: no memory error; the state the check holds after the
call describes the machine the callee came back with, or the state for a call that gave
nothing does; the call left alone what `Stays` says; and what the caller may not touch
stayed. -/
def Called.Good (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool))
    (origin : Nat → Option Blk) (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
    (m : Machine) (params : List Param) (args : List Nat) (into : Nat) (after : Check)
    (empty : Option Check) : Called → Prop
  | .error => False
  | .stopped => True
  | .back machine result _ =>
    ((∃ moved marks, Fits frame guest origin moved marks after
          { machine with reg := fun x => if x = into then result else m.reg x } ∧
        Stays place tag c m params args moved marks after machine) ∨
      ∃ hollow moved marks, empty = some hollow ∧
        Fits frame guest origin moved marks hollow
          { machine with reg := fun x => if x = into then result else m.reg x } ∧
        Stays place tag c m params args moved marks hollow machine) ∧
      Kept frame guest m machine

/-- What the calls of a program must be when every argument is a whole value. -/
def CallsFlat (sigs : Nat → Option Signature) (calls : Calls) : Prop :=
  ∀ (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool)) (origin : Nat → Option Blk)
    (place : Nat → Blk) (tag : Blk → Option Tag) (c after : Check) (m : Machine) (f : Nat)
    (sig : Signature) (args : List Nat) (into : Nat) (luck : Nat → Luck),
    Fits frame guest origin place tag c m → sigs f = some sig →
    c.callFlat sig args into = some after →
    (calls f (args.map m.reg) luck m).Good frame guest origin place tag c m sig.params args
      into after (c.callNothingFlat sig args into)

section Steps

variable {params : List Param} {args : List Nat} {into : Nat} {flat : Check → Option Check}
  {r : Nat} {left : List Nat} {c : Check}

theorem zoomed_into {tops : List Nat} {s : Shape} (seen : c.seen r = .item tops s)
    (fine : (tops.all c.live && readOnly params args r) = true) :
    zoomed params args into flat (r :: left) c =
      (zoomed params args into flat left (c.focused r tops s)).map
        (c.unfocused tops s args into) := by
  rw [Check.zoomed]
  simp only [seen]
  rw [if_yes fine]

theorem zoomed_skip
    (plain : ∀ tops s, c.seen r = .item tops s →
      (tops.all c.live && readOnly params args r) = false) :
    zoomed params args into flat (r :: left) c = zoomed params args into flat left c := by
  rw [Check.zoomed]
  cases seen : c.seen r with
  | item tops s =>
    dsimp only
    rw [if_no (by rw [plain tops s seen]; exact Bool.false_ne_true)]
  | null => rfl
  | plain => rfl
  | root k => rfl
  | loose tops s => rfl
  | gone => rfl

end Steps

/-- A call judged with blocks held for roots ends well when the call with whole values
does, however many of its arguments are such blocks. -/
theorem zoomed_good {calls : Calls} {f : Nat} {sig : Signature} {args : List Nat} {into : Nat}
    {luck : Nat → Luck}
    (flat : ∀ (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool))
      (origin : Nat → Option Blk) (place : Nat → Blk) (tag : Blk → Option Tag)
      (c after : Check) (m : Machine), Fits frame guest origin place tag c m →
      c.callFlat sig args into = some after →
      (calls f (args.map m.reg) luck m).Good frame guest origin place tag c m sig.params args
        into after (c.callNothingFlat sig args into)) :
    ∀ (left : List Nat) (frame : Blk → Prop) (guest : Blk → Option (Shape × Bool))
      (origin : Nat → Option Blk) (place : Nat → Blk) (tag : Blk → Option Tag)
      (c after : Check) (m : Machine), Fits frame guest origin place tag c m →
      zoomed sig.params args into (fun inner => inner.callFlat sig args into) left c =
        some after →
      (calls f (args.map m.reg) luck m).Good frame guest origin place tag c m sig.params args
        into after
        (zoomed sig.params args into (fun inner => inner.callNothingFlat sig args into) left
          c)
  | [], frame, guest, origin, place, tag, c, after, m, fits, called =>
    flat frame guest origin place tag c after m fits called
  | r :: left, frame, guest, origin, place, tag, c, after, m, fits, called => by
    by_cases wide : ∃ tops s, c.seen r = .item tops s ∧
        (tops.all c.live && readOnly sig.params args r) = true
    · obtain ⟨tops, s, seen, fine⟩ := wide
      rw [zoomed_into seen fine] at called
      rw [zoomed_into seen fine]
      obtain ⟨judged, inner_called, same⟩ := Option.map_eq_some_iff.mp called
      subst same
      simp only [Bool.and_eq_true] at fine
      obtain ⟨live, reads⟩ := fine
      have living : ∀ t ∈ tops, c.Live t := fun t among =>
        live_iff.mp (List.all_eq_true.mp live t among)
      obtain ⟨b, tb, value, known_b, shape_b, on_b⟩ := fits.aimed seen living
      subst shape_b
      have inner := zoomed_good flat left _ _ _ _ _ _ judged m
        (fits.focused (r := r) living value known_b on_b) inner_called
      generalize calls f (args.map m.reg) luck m = ended at inner
      cases ended with
      | error => exact inner
      | stopped => trivial
      | back machine result rest =>
        obtain ⟨either, kept⟩ := inner
        refine ⟨?_, kept.unfocused fits known_b on_b⟩
        rcases either with ⟨moved, marks, fits_inner, stays⟩ |
          ⟨hollow, moved, marks, is, fits_inner, stays⟩
        · have both := fits.unfocused living reads known_b on_b fits_inner stays kept
          exact Or.inl ⟨_, _, both.1, both.2⟩
        · have both := fits.unfocused living reads known_b on_b fits_inner stays kept
          exact Or.inr ⟨_, _, _, by rw [is]; rfl, both.1, both.2⟩
    · have plain : ∀ tops s, c.seen r = .item tops s →
          (tops.all c.live && readOnly sig.params args r) = false := by
        intro tops s seen
        cases value : (tops.all c.live && readOnly sig.params args r) with
        | false => rfl
        | true => exact absurd ⟨tops, s, seen, value⟩ wide
      rw [zoomed_skip plain] at called
      rw [zoomed_skip plain]
      exact zoomed_good flat left frame guest origin place tag c after m fits called

/-- The calls of a program are what their signatures say, blocks inside values among the
arguments or not, when the calls with whole values are. -/
theorem calls_wide {sigs : Nat → Option Signature} {calls : Calls}
    (flat : CallsFlat sigs calls) : CallsGood sigs calls := by
  intro frame guest origin place tag c after m f sig args into luck fits known called
  have outcome := zoomed_good (calls := calls) (f := f) (luck := luck)
    (fun frame guest origin place tag c after m fits called =>
      flat frame guest origin place tag c after m f sig args into luck fits known called)
    args frame guest origin place tag c after m fits called
  generalize calls f (args.map m.reg) luck m = ended at outcome
  cases ended with
  | error => exact outcome
  | stopped => trivial
  | back machine result rest =>
    obtain ⟨either, kept⟩ := outcome
    refine ⟨?_, kept⟩
    rcases either with ⟨moved, marks, fits_after, _⟩ | ⟨hollow, moved, marks, is, fits_after, _⟩
    · exact Or.inl ⟨moved, marks, fits_after⟩
    · exact Or.inr ⟨hollow, moved, marks, is, fits_after⟩

end Tz.Ledger
