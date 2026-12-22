import Tz.Ledger.Relents

/-!
A call with blocks inside values lent for a change among its arguments is what its
signature says, when the calls without such arguments are.
-/

namespace Tz.Ledger

open Check

/-- What the end of a call must be: no memory error; the state the check holds after the
call describes the machine the callee came back with, or the state for a call that gave
nothing does; the call left alone what `Stays` says; and what the caller may not touch
stayed. -/
def Called.Good (frame : Blk → Prop) (guest : Blk → Option Shape)
    (origin : Nat → Option (Blk × Shape)) (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check)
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

/-- What the calls of a program must be when every argument that may be changed or taken is
a whole value. -/
def CallsFlat (sigs : Nat → Option Signature) (calls : Calls) : Prop :=
  ∀ (frame : Blk → Prop) (guest : Blk → Option Shape) (origin : Nat → Option (Blk × Shape))
    (place : Nat → Blk) (tag : Blk → Option Tag) (c after : Check) (m : Machine) (f : Nat)
    (sig : Signature) (args : List Nat) (into : Nat) (luck : Nat → Luck),
    Fits frame guest origin place tag c m → sigs f = some sig →
    c.callFlat sig args into = some after →
    (calls f (args.map m.reg) luck m).Good frame guest origin place tag c m sig.params args
      into after (c.callNothingFlat sig args into)

section Steps

variable {params : List Param} {args : List Nat} {into : Nat} {flat : Check → Option Check}
  {r : Nat} {left : List Nat} {c : Check}

theorem zoomed_lent {tops : List Nat} {s : Shape} {n : Nat} (seen : c.seen r = .item tops s)
    (may : c.lendable params args r tops s = some n) :
    zoomed params args into flat (r :: left) c =
      (zoomed params args into flat left (c.focused r [n] s)).map
        (c.relent r n s args into) := by
  rw [Check.zoomed]
  simp only [seen, may]

theorem zoomed_skip
    (plain : ∀ tops s, c.seen r = .item tops s → c.lendable params args r tops s = none) :
    zoomed params args into flat (r :: left) c = zoomed params args into flat left c := by
  rw [Check.zoomed]
  cases seen : c.seen r with
  | item tops s =>
    have never := plain tops s seen
    dsimp only
    simp only [never]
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
    (flat : ∀ (frame : Blk → Prop) (guest : Blk → Option Shape)
      (origin : Nat → Option (Blk × Shape)) (place : Nat → Blk) (tag : Blk → Option Tag)
      (c after : Check) (m : Machine), Fits frame guest origin place tag c m →
      c.callFlat sig args into = some after →
      (calls f (args.map m.reg) luck m).Good frame guest origin place tag c m sig.params args
        into after (c.callNothingFlat sig args into)) :
    ∀ (left : List Nat), (∀ r ∈ left, r ∈ args) → ∀ (frame : Blk → Prop)
      (guest : Blk → Option Shape) (origin : Nat → Option (Blk × Shape)) (place : Nat → Blk)
      (tag : Blk → Option Tag) (c after : Check) (m : Machine),
      Fits frame guest origin place tag c m →
      zoomed sig.params args into (fun inner => inner.callFlat sig args into) left c =
        some after →
      (calls f (args.map m.reg) luck m).Good frame guest origin place tag c m sig.params args
        into after
        (zoomed sig.params args into (fun inner => inner.callNothingFlat sig args into) left
          c)
  | [], _, frame, guest, origin, place, tag, c, after, m, fits, called =>
    flat frame guest origin place tag c after m fits called
  | r :: left, among, frame, guest, origin, place, tag, c, after, m, fits, called => by
    have among_left : ∀ a ∈ left, a ∈ args := fun a inside =>
      among a (List.mem_cons_of_mem r inside)
    have among_r : r ∈ args := among r (List.mem_cons_self ..)
    by_cases soft : ∃ tops s n, c.seen r = .item tops s ∧
        c.lendable sig.params args r tops s = some n
    · obtain ⟨tops, s, n, seen, may⟩ := soft
      rw [zoomed_lent seen may] at called
      rw [zoomed_lent seen may]
      obtain ⟨judged, inner_called, same⟩ := Option.map_eq_some_iff.mp called
      subst same
      obtain ⟨one, ⟨top, known_n, alive_n, loose⟩, plain, unfixed, given⟩ := lendable_some may
      subst one
      have living : ∀ t ∈ [n], c.Live t := by
        intro t among_t
        rw [List.mem_singleton.mp among_t]
        exact ⟨top, known_n, alive_n⟩
      have soft_all : ∀ t ∈ [n], ∀ root, c.root t = some root → root.frozen = false := by
        intro t among_t root found
        rw [List.mem_singleton.mp among_t, known_n] at found
        cases found
        exact loose
      have agree := fits.regs r
      rw [seen] at agree
      obtain ⟨_, b, value, inside⟩ := agree
      obtain ⟨k, among_k, within⟩ := inside living
      rw [List.mem_singleton.mp among_k] at within
      obtain ⟨tb, known_b, shape_b, top_b⟩ := within.soft known_n loose
      subst shape_b
      have inner := zoomed_good flat left among_left _ _ _ _ _ _ judged m
        (fits.focused (r := r) living soft_all value known_b
          ⟨n, List.mem_singleton.mpr rfl, top_b⟩ unfixed) inner_called
      generalize calls f (args.map m.reg) luck m = ended at inner
      cases ended with
      | error => exact inner
      | stopped => trivial
      | back machine result rest =>
        obtain ⟨either, kept⟩ := inner
        refine ⟨?_, kept.unfocused_lent fits known_n alive_n loose known_b top_b unfixed⟩
        rcases either with ⟨moved, marks, fits_inner, stays⟩ |
          ⟨hollow, moved, marks, is, fits_inner, stays⟩
        · have both := fits.relent among_r seen known_n alive_n loose given plain unfixed
            known_b top_b value fits_inner stays kept
          exact Or.inl ⟨_, _, both.1, both.2⟩
        · have both := fits.relent among_r seen known_n alive_n loose given plain unfixed
            known_b top_b value fits_inner stays kept
          exact Or.inr ⟨_, _, _, by rw [is]; rfl, both.1, both.2⟩
    · have plain : ∀ tops s, c.seen r = .item tops s →
          c.lendable sig.params args r tops s = none := by
        intro tops s seen
        cases value : c.lendable sig.params args r tops s with
        | none => rfl
        | some n => exact absurd ⟨tops, s, n, seen, value⟩ soft
      rw [zoomed_skip plain] at called
      rw [zoomed_skip plain]
      exact zoomed_good flat left among_left frame guest origin place tag c after m fits called

/-- The calls of a program are what their signatures say, blocks inside values among the
arguments or not, when the calls with whole values are. -/
theorem calls_wide {sigs : Nat → Option Signature} {calls : Calls}
    (flat : CallsFlat sigs calls) : CallsGood sigs calls := by
  intro frame guest origin place tag c after m f sig args into luck fits known called
  have outcome := zoomed_good (calls := calls) (f := f) (luck := luck)
    (fun frame guest origin place tag c after m fits called =>
      flat frame guest origin place tag c after m f sig args into luck fits known called)
    args (fun _ inside => inside) frame guest origin place tag c after m fits called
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
