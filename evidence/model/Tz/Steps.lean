import Tz.Meaning

/-!
Every simple statement the check accepts runs without a memory error, and the facts after it
are true of the memory after it.
-/

namespace Tz

variable {kept : Nat → Prop}

/-- A value on its way into a variable: nobody owns its block at this moment. -/
structure Flying (kept : Nat → Prop) (a : Facts n) (m : Memory n) (v : Value) (g : Given n) :
    Prop where
  reached : a.reached = true
  empty : ∀ x, m.value x = .empty → a.empty x = true
  own : ∀ x b, m.value x = .own b → a.own x = true
  ref : ∀ x b, m.value x = .ref b →
    a.lost x = true ∨ ∃ y, a.look x y = true ∧ m.value y = .own b
  alive : ∀ x b, m.value x = .own b → m.alive b = true
  once : ∀ x y b, m.value x = .own b → m.value y = .own b → x = y
  fresh : ∀ b, m.alive b = true → b < m.next
  held : ∀ b, m.alive b = true → v = .own b ∨ kept b ∨ ∃ x, m.value x = .own b
  safe : ∀ b, kept b → m.alive b = true ∧ v ≠ .own b ∧ ∀ x, m.value x ≠ .own b
  givenEmpty : v = .empty → g.empty = true
  givenOwn : ∀ b, v = .own b → g.own = true ∧ m.alive b = true ∧ ∀ x, m.value x ≠ .own b
  givenRef : ∀ b, v = .ref b →
    g.lost = true ∨ ∃ y, g.look y = true ∧ m.value y = .own b

/-- Freeing the old value and storing the new one is safe. -/
theorem store_fits {a : Facts n} {m : Memory n} {v : Value} {g : Given n}
    (flying : Flying kept a m v g) (x : Fin n) :
    ∃ after, m.store x v = some after ∧ Fits kept (a.put x g) after := by
  obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe, givenEmpty, givenOwn,
    givenRef⟩ :=
    flying
  cases old : m.value x with
  | empty =>
    refine ⟨m.put x v, by simp [Memory.store, Memory.drop, old], ?_⟩
    constructor <;> simp only [Memory.put, Facts.put] <;> grind
  | ref c =>
    refine ⟨m.put x v, by simp [Memory.store, Memory.drop, old], ?_⟩
    constructor <;> simp only [Memory.put, Facts.put] <;> grind
  | own c =>
    have living := alive x c old
    refine ⟨{ m with alive := fun b => b != c && m.alive b }.put x v, ?_, ?_⟩
    · simp [Memory.store, Memory.drop, Memory.free, old, living]
    · constructor <;> simp only [Memory.put, Facts.put] <;> grind

theorem Fits.flying_empty {a : Facts n} {m : Memory n} (fits : Fits kept a m) :
    Flying kept a m .empty { empty := true } := by
  obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe⟩ := fits
  constructor <;> grind

/-- Closing a block frees its variable. -/
theorem left_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n) :
    ∃ after, m.store x .empty = some after ∧ Fits kept (a.left x) after := by
  simpa [Facts.left, fits.reached] using store_fits fits.flying_empty x

theorem make_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n) :
    ∃ after, m.allocate.store x (.own m.next) = some after ∧
      Fits kept (a.put x { own := true }) after := by
  apply store_fits
  obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe⟩ := fits
  constructor <;> (try simp only [Memory.allocate]) <;> grind

theorem usable_iff {a : Facts n} {x : Fin n} :
    a.usable x = true ↔ a.empty x = false ∧ a.lost x = false := by
  simp [Facts.usable]

/-- The block that a usable variable holds or looks at is alive. -/
theorem usable_touch {a : Facts n} {m : Memory n} {x : Fin n} (fits : Fits kept a m)
    (usable : a.usable x = true) :
    (∃ b, m.value x = .own b ∧ m.alive b = true) ∨
    (∃ b y, m.value x = .ref b ∧ m.alive b = true ∧ a.look x y = true ∧ m.value y = .own b) := by
  obtain ⟨full, kept⟩ := usable_iff.mp usable
  cases held : m.value x with
  | empty => have := fits.empty x held; simp_all
  | own b => exact .inl ⟨b, rfl, fits.alive x b held⟩
  | ref b =>
    rcases fits.ref x b held with lost | ⟨y, look, owner⟩
    · simp_all
    · exact .inr ⟨b, y, rfl, fits.alive y b owner, look, owner⟩

theorem look_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (usable : a.usable y = true) :
    ∃ after, m.act (.look x y) = some after ∧
      Fits kept (a.put x { look := fun w => a.look y w || (a.own y && w == y) }) after := by
  have flying : ∀ b, m.alive b = true →
      (∃ w, (a.look y w || (a.own y && w == y)) = true ∧ m.value w = .own b) →
      Flying kept a m (.ref b) { look := fun w => a.look y w || (a.own y && w == y) } := by
    intro b _ target
    obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe⟩ := fits
    constructor <;> grind
  rcases usable_touch fits usable with ⟨b, holds, living⟩ | ⟨b, w, holds, living, look, owner⟩
  · have := store_fits (flying b living ⟨y, by simp [fits.own y b holds], holds⟩) x
    simpa [Memory.act, holds, living] using this
  · have := store_fits (flying b living ⟨w, by simp [look], owner⟩) x
    simpa [Memory.act, holds, living] using this

theorem move_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (usable : a.usable y = true) (looks : a.looksNowhere y = true) :
    ∃ after, m.act (.move x y) = some after ∧
      Fits kept ((a.taken y).put x { own := true }) after := by
  rcases usable_touch fits usable with ⟨b, holds, living⟩ | ⟨b, w, _, _, look, _⟩
  · have flying : Flying kept (a.taken y) (m.put y .empty) (.own b) { own := true } := by
      obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe⟩ := fits
      constructor <;> (try simp only [Memory.put, Facts.taken]) <;> grind
    simpa [Memory.act, holds] using store_fits flying x
  · simp [Facts.looksNowhere] at looks
    simp_all

theorem give_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n)
    (usable : a.usable x = true) (looks : a.looksNowhere x = true) :
    ∃ after, m.act (.give x) = some after ∧ Fits kept (a.put x { empty := true }) after := by
  rcases usable_touch fits usable with ⟨b, holds, _⟩ | ⟨b, w, _, _, look, _⟩
  · simpa [Memory.act, holds] using store_fits fits.flying_empty x
  · simp [Facts.looksNowhere] at looks
    simp_all

/-- A simple statement that the check accepts makes no memory error. -/
theorem act_fits {a b : Facts n} {m : Memory n} (s : Act n) (fits : Fits kept a m)
    (accepted : a.act s = some b) : ∃ after, m.act s = some after ∧ Fits kept b after := by
  cases s with
  | make x =>
    simp only [Facts.act, Option.some.injEq] at accepted
    subst accepted
    exact make_fits fits x
  | move x y =>
    simp only [Facts.act] at accepted
    split at accepted <;> simp at accepted
    subst accepted
    exact move_fits fits x y (by simp_all) (by simp_all)
  | look x y =>
    simp only [Facts.act] at accepted
    split at accepted <;> simp at accepted
    subst accepted
    exact look_fits fits x y (by assumption)
  | read x =>
    simp only [Facts.act] at accepted
    split at accepted <;> simp at accepted
    subst accepted
    refine ⟨m, ?_, fits⟩
    rcases usable_touch fits (by assumption) with ⟨b, holds, living⟩ | ⟨b, w, holds, living, _⟩
    all_goals simp [Memory.act, holds, living]
  | give x =>
    simp only [Facts.act] at accepted
    split at accepted <;> simp at accepted
    subst accepted
    exact give_fits fits x (by simp_all) (by simp_all)

end Tz
