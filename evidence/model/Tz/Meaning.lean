import Tz.Memory
import Tz.Check

/-!
What the facts of the check say about the real memory, and why joining facts, adding facts
and keeping them in arrays does not break that.
-/

namespace Tz

/-- The facts are true of the memory, and the memory itself is in order: every block that is
alive has exactly one owner. The `kept` blocks belong to the functions that wait for the end
of a call, so nobody here owns them, and they stay alive. -/
structure Fits (kept : Nat → Prop) (a : Facts n) (m : Memory n) : Prop where
  reached : a.reached = true
  empty : ∀ x, m.value x = .empty → a.empty x = true
  own : ∀ x b, m.value x = .own b → a.own x = true
  ref : ∀ x b, m.value x = .ref b →
    a.lost x = true ∨ ∃ y, a.look x y = true ∧ m.value y = .own b
  alive : ∀ x b, m.value x = .own b → m.alive b = true
  once : ∀ x y b, m.value x = .own b → m.value y = .own b → x = y
  fresh : ∀ b, m.alive b = true → b < m.next
  held : ∀ b, m.alive b = true → kept b ∨ ∃ x, m.value x = .own b
  safe : ∀ b, kept b → m.alive b = true ∧ ∀ x, m.value x ≠ .own b

/-- `b` knows everything that `a` knows. -/
structure Covers (a b : Facts n) : Prop where
  reached : a.reached = true → b.reached = true
  empty : ∀ x, a.empty x = true → b.empty x = true
  own : ∀ x, a.own x = true → b.own x = true
  look : ∀ x y, a.look x y = true → b.look x y = true
  lost : ∀ x, a.lost x = true → b.lost x = true

theorem Fits.covered {kept : Nat → Prop} {a b : Facts n} {m : Memory n}
    (fits : Fits kept a m) (covers : Covers a b) : Fits kept b m where
  reached := covers.reached fits.reached
  empty x h := covers.empty x (fits.empty x h)
  own x c h := covers.own x (fits.own x c h)
  ref x c h := by
    rcases fits.ref x c h with lost | ⟨y, look, owner⟩
    · exact .inl (covers.lost x lost)
    · exact .inr ⟨y, covers.look x y look, owner⟩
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

theorem Fits.join_left {kept : Nat → Prop} {a : Facts n} {m : Memory n}
    (fits : Fits kept a m) (b : Facts n) : Fits kept (a.join b) m :=
  fits.covered (covers_join_left a b)

theorem Fits.join_right {kept : Nat → Prop} {b : Facts n} {m : Memory n}
    (fits : Fits kept b m) (a : Facts n) : Fits kept (a.join b) m :=
  fits.covered (covers_join_right a b)

theorem initial_fits : Fits (n := n) (fun _ => False) .initial .initial := by
  constructor <;> simp [Facts.initial, Memory.initial]

end Tz
