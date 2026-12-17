import Tz.Memory
import Tz.Check

/-!
What the facts of the check say about the real memory, and why joining facts, adding facts
and keeping them in arrays does not break that.
-/

namespace Tz

/-- From the block `b` one gets to the block `d`: it is `b` itself, or an item of an array that
one gets to looks at it. -/
inductive Reach (items : Nat → List Nat) (b : Nat) : Nat → Prop where
  | here : Reach items b b
  | item {c d : Nat} : Reach items b c → d ∈ items c → Reach items b d

theorem Reach.first {items : Nat → List Nat} {b c d : Nat} (item : c ∈ items b)
    (reach : Reach items c d) : Reach items b d := by
  induction reach with
  | here => exact .item .here item
  | item _ next again => exact .item again next

/-- When the arrays one gets to have the same items, one gets to nothing new. -/
theorem Reach.same {items other : Nat → List Nat} {b : Nat}
    (same : ∀ c, Reach items b c → other c = items c) {d : Nat} (reach : Reach other b d) :
    Reach items b d := by
  induction reach with
  | here => exact .here
  | item _ next again => exact .item again (by rwa [same _ again] at next)

/-- Every block that one gets to from `b` is owned by a variable that `look` names. -/
def Memory.Seen (m : Memory n) (look : Fin n → Bool) (b : Nat) : Prop :=
  ∀ d, Reach m.items b d → ∃ y, look y = true ∧ m.value y = .own d

/-- The facts are true of the memory, and the memory itself is in order: every block that is
alive has exactly one owner. The `kept` blocks belong to the functions that wait for the end
of a call, so nobody here owns them, they stay alive, and their items stay the same. -/
structure Fits (kept : Nat → List Nat → Prop) (a : Facts n) (m : Memory n) : Prop where
  reached : a.reached = true
  empty : ∀ x, m.value x = .empty → a.empty x = true
  own : ∀ x b, m.value x = .own b → a.own x = true
  look : ∀ x b, m.value x = .ref b → a.ref x = true
  ref : ∀ x b, m.value x = .ref b → a.lost x = true ∨ m.Seen (a.look x) b
  item : ∀ x b, m.value x = .own b → a.lost x = true ∨ ∀ c ∈ m.items b, m.Seen (a.look x) c
  alive : ∀ x b, m.value x = .own b → m.alive b = true
  once : ∀ x y b, m.value x = .own b → m.value y = .own b → x = y
  fresh : ∀ b, m.alive b = true → b < m.next
  held : ∀ b, m.alive b = true → (∃ items, kept b items) ∨ ∃ x, m.value x = .own b
  safe : ∀ b items, kept b items →
    m.alive b = true ∧ m.items b = items ∧ ∀ x, m.value x ≠ .own b

/-- `b` knows everything that `a` knows. -/
structure Covers (a b : Facts n) : Prop where
  reached : a.reached = true → b.reached = true
  empty : ∀ x, a.empty x = true → b.empty x = true
  own : ∀ x, a.own x = true → b.own x = true
  ref : ∀ x, a.ref x = true → b.ref x = true
  look : ∀ x y, a.look x y = true → b.look x y = true
  lost : ∀ x, a.lost x = true → b.lost x = true

theorem Covers.refl (a : Facts n) : Covers a a := by
  constructor <;> simp

theorem Covers.trans {a b c : Facts n} (first : Covers a b) (second : Covers b c) :
    Covers a c := by
  obtain ⟨_, _, _, _, _, _⟩ := first
  obtain ⟨_, _, _, _, _, _⟩ := second
  constructor <;> grind

theorem Memory.Seen.wider {m : Memory n} {look wider : Fin n → Bool} {b : Nat}
    (seen : m.Seen look b) (more : ∀ y, look y = true → wider y = true) : m.Seen wider b := by
  intro d reach
  obtain ⟨y, looks, owner⟩ := seen d reach
  exact ⟨y, more y looks, owner⟩

theorem Fits.covered {kept : Nat → List Nat → Prop} {a b : Facts n} {m : Memory n}
    (fits : Fits kept a m) (covers : Covers a b) : Fits kept b m where
  reached := covers.reached fits.reached
  empty x h := covers.empty x (fits.empty x h)
  own x c h := covers.own x (fits.own x c h)
  look x c h := covers.ref x (fits.look x c h)
  ref x c h := by
    rcases fits.ref x c h with lost | seen
    · exact .inl (covers.lost x lost)
    · exact .inr (seen.wider (covers.look x))
  item x c h := by
    rcases fits.item x c h with lost | seen
    · exact .inl (covers.lost x lost)
    · exact .inr fun d mem => (seen d mem).wider (covers.look x)
  alive := fits.alive
  once := fits.once
  fresh := fits.fresh
  held := fits.held
  safe := fits.safe

theorem covers_join_left (a b : Facts n) : Covers a (a.join b) := by
  constructor <;> simp_all [Facts.join]

theorem covers_join_right (a b : Facts n) : Covers b (a.join b) := by
  constructor <;> simp_all [Facts.join]

theorem covers_of_within {a b : Facts n} (h : a.within b = true) : Covers a b := by
  simp only [Facts.within, Bool.and_eq_true, List.all_eq_true, List.mem_finRange,
    forall_const, Bool.or_eq_true, Bool.not_eq_true'] at h
  constructor <;> grind

@[simp] theorem kept_eq (a : Facts n) : a.kept = a := by
  simp [Facts.kept]

theorem Fits.join_left {kept : Nat → List Nat → Prop} {a : Facts n} {m : Memory n}
    (fits : Fits kept a m) (b : Facts n) : Fits kept (a.join b) m :=
  fits.covered (covers_join_left a b)

theorem Fits.join_right {kept : Nat → List Nat → Prop} {b : Facts n} {m : Memory n}
    (fits : Fits kept b m) (a : Facts n) : Fits kept (a.join b) m :=
  fits.covered (covers_join_right a b)

theorem initial_fits : Fits (n := n) (fun _ _ => False) .initial .initial := by
  constructor <;> simp [Facts.initial, Memory.initial]

end Tz
