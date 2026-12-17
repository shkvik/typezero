import Tz.Steps

/-!
A call. The called function sees the constants of the module and has variables of its own;
the variables of the caller wait. After the call the facts of the caller are true again, with
one difference: who looked at a constant that the function may have changed is lost.
-/

namespace Tz

variable {kept : Nat → List Nat → Prop}

theorem store_same {m after : Memory n} {x : Fin n} {v : Value}
    (stores : m.store x v = some after) :
    (∀ z, after.value z = if z = x then v else m.value z) ∧ after.items = m.items ∧
      after.next = m.next := by
  simp only [Memory.store, Option.map_eq_some_iff] at stores
  obtain ⟨freed, frees, rfl⟩ := stores
  have same : freed.value = m.value ∧ freed.items = m.items ∧ freed.next = m.next := by
    simp only [Memory.drop, Memory.free] at frees
    split at frees
    · split at frees <;> simp at frees
      rw [← frees]; exact ⟨rfl, rfl, rfl⟩
    · simp at frees; rw [← frees]; exact ⟨rfl, rfl, rfl⟩
  simp [Memory.put, same]

theorem store_value {m after : Memory n} {x : Fin n} {v : Value}
    (stores : m.store x v = some after) (z : Fin n) :
    after.value z = if z = x then v else m.value z :=
  (store_same stores).1 z

theorem close_value : ∀ {xs : List (Fin n)} {m closed : Memory n}, m.close xs = some closed →
    ∀ z, closed.value z = if z ∈ xs then .empty else m.value z := by
  intro xs
  induction xs with
  | nil => intro m closed closes z; simp [Memory.close] at closes; simp [closes]
  | cons x rest again =>
    intro m closed closes z
    simp only [Memory.close, Option.bind_eq_some_iff] at closes
    obtain ⟨after, stores, closes⟩ := closes
    rw [again closes z, store_value stores z]
    by_cases first : z = x <;> by_cases later : z ∈ rest <;> simp [first, later]

theorem close_same : ∀ {xs : List (Fin n)} {m closed : Memory n}, m.close xs = some closed →
    closed.items = m.items ∧ closed.next = m.next := by
  intro xs
  induction xs with
  | nil => intro m closed closes; simp [Memory.close] at closes; simp [closes]
  | cons x rest again =>
    intro m closed closes
    simp only [Memory.close, Option.bind_eq_some_iff] at closes
    obtain ⟨after, stores, closes⟩ := closes
    have first := (store_same stores).2
    have later := again closes
    exact ⟨later.1.trans first.1, later.2.trans first.2⟩

/-- Freeing the variables one by one is safe. -/
theorem close_fits : ∀ (xs : List (Fin n)) {a : Facts n} {m : Memory n}, Fits kept a m →
    ∃ b closed, m.close xs = some closed ∧ Fits kept b closed := by
  intro xs
  induction xs with
  | nil => intro a m fits; exact ⟨a, m, rfl, fits⟩
  | cons x rest again =>
    intro a m fits
    obtain ⟨after, stores, afterFits⟩ := left_fits fits x
    obtain ⟨b, closed, closes, closedFits⟩ := again afterFits
    exact ⟨b, closed, by simp [Memory.close, stores, closes], closedFits⟩

/-- A block has one owner at most, and blocks that were not made yet have none. -/
structure Tidy (m : Memory n) : Prop where
  once : ∀ x y b, m.value x = .own b → m.value y = .own b → x = y
  made : ∀ x b, m.value x = .own b → b < m.next

/-- What a run of the body of `f` does to what is not its own. Each constant is as it was, or
it holds a new value and `f` says that it changes it. Items are added only to the arrays of
its own variables. -/
structure Near (code : Code n) (f : Nat) (before after : Memory n) : Prop where
  next : before.next ≤ after.next
  tidy : Tidy after
  constants : ∀ x, code.isShared x = true →
    after.value x = before.value x ∨ (code.changes f x = true ∧
      ∃ b, after.value x = .own b ∧ before.next ≤ b ∧ after.items b = [])
  items : ∀ b, b < before.next →
    (∀ x, code.isShared x = false → before.value x ≠ .own b) →
    after.items b = before.items b
  locals : ∀ x b, code.isShared x = false → after.value x = .own b →
    (∃ y, code.isShared y = false ∧ before.value y = .own b) ∨ before.next ≤ b

theorem Near.refl {code : Code n} {f : Nat} {m : Memory n} (tidy : Tidy m) : Near code f m m where
  next := Nat.le_refl _
  tidy := tidy
  constants _ _ := .inl rfl
  items _ _ _ := rfl
  locals x _ here owner := .inl ⟨x, here, owner⟩

theorem Near.trans {code : Code n} {f : Nat} {a b c : Memory n} (first : Near code f a b)
    (second : Near code f b c) : Near code f a c where
  next := Nat.le_trans first.next second.next
  tidy := second.tidy
  constants := by
    intro x shared
    rcases second.constants x shared with same | ⟨changed, d, owner, new, empty⟩
    · rcases first.constants x shared with before | ⟨changed, d, owner, new, empty⟩
      · exact .inl (same.trans before)
      · refine .inr ⟨changed, d, same.trans owner, new, ?_⟩
        rw [second.items d (first.tidy.made x d owner) ?_, empty]
        intro y here other
        have := first.tidy.once x y d owner other
        subst this; simp [shared] at here
    · exact .inr ⟨changed, d, owner, Nat.le_trans first.next new, empty⟩
  items := by
    intro d old nobody
    rw [second.items d (Nat.lt_of_lt_of_le old first.next) ?_, first.items d old nobody]
    intro x here owner
    rcases first.locals x d here owner with ⟨y, there, before⟩ | new
    · exact nobody y there before
    · omega
  locals := by
    intro x d here owner
    rcases second.locals x d here owner with ⟨y, there, before⟩ | new
    · exact first.locals y d there before
    · exact .inr (Nat.le_trans first.next new)

def Outcome.Near (code : Code n) (f : Nat) (before : Memory n) : Outcome n → Prop
  | .done _ after _ => Tz.Near code f before after
  | _ => True

/-- A variable of the function gets a value that is not a block of somebody else. -/
theorem store_near {code : Code n} {f : Nat} {m from_ after : Memory n} {x : Fin n} {v : Value}
    (tidy : Tidy m) (here : code.isShared x = false) (stores : from_.store x v = some after)
    (items : from_.items = m.items) (next : from_.next = m.next)
    (values : ∀ z, from_.value z = m.value z ∨
      (code.isShared z = false ∧ from_.value z = .empty))
    (given : ∀ b, v = .own b → ∃ y, code.isShared y = false ∧ m.value y = .own b ∧
      from_.value y = .empty) : Near code f m after := by
  obtain ⟨stored, sameItems, sameNext⟩ := store_same stores
  have owners : ∀ z b, after.value z = .own b →
      (z ≠ x ∧ m.value z = .own b ∧ from_.value z = .own b) ∨ (z = x ∧ v = .own b) := by
    intro z b owner
    rw [stored z] at owner
    by_cases same : z = x
    · right; simpa [same] using owner
    · left
      simp only [same, ite_false] at owner
      rcases values z with before | ⟨_, empty⟩
      · exact ⟨same, by rw [← before]; exact owner, owner⟩
      · simp [empty] at owner
  constructor
  case next => rw [sameNext, next]; exact Nat.le_refl _
  case tidy =>
    constructor
    · intro y z b one two
      rcases owners y b one with ⟨_, before, now⟩ | ⟨rfl, flying⟩ <;>
        rcases owners z b two with ⟨_, before', now'⟩ | ⟨rfl, flying'⟩
      · exact tidy.once y z b before before'
      · obtain ⟨w, _, owned, empty⟩ := given b flying'
        have := tidy.once y w b before owned
        subst this; simp [empty] at now
      · obtain ⟨w, _, owned, empty⟩ := given b flying
        have := tidy.once z w b before' owned
        subst this; simp [empty] at now'
      · rfl
    · intro z b owner
      rw [sameNext, next]
      rcases owners z b owner with ⟨_, before, _⟩ | ⟨_, flying⟩
      · exact tidy.made z b before
      · obtain ⟨w, _, owned, _⟩ := given b flying
        exact tidy.made w b owned
  case constants =>
    intro z shared
    left
    have notX : z ≠ x := by rintro rfl; simp_all
    rw [stored z, ite_eq_right notX]
    rcases values z with before | ⟨local_, _⟩
    · exact before
    · simp [shared] at local_
  case items => intro b _ _; rw [sameItems, items]
  case locals =>
    intro z b there owner
    left
    rcases owners z b owner with ⟨_, before, _⟩ | ⟨_, flying⟩
    · exact ⟨z, there, before⟩
    · obtain ⟨w, here', owned, _⟩ := given b flying
      exact ⟨w, here', owned⟩

/-- An array of looks of the function gets new items. -/
theorem gain_near {code : Code n} {f : Nat} {m : Memory n} {x : Fin n} {b : Nat}
    (tidy : Tidy m) (here : code.isShared x = false) (owner : m.value x = .own b)
    (added : List Nat) : Near code f m (m.gain b added) where
  next := Nat.le_refl _
  tidy := ⟨tidy.once, tidy.made⟩
  constants _ _ := .inl rfl
  items c _ nobody := by
    have other : c ≠ b := by rintro rfl; exact nobody x here owner
    simp [Memory.gain, other]
  locals z c there holds := .inl ⟨z, there, holds⟩

theorem make_near {code : Code n} {f : Nat} {m after : Memory n} {x : Fin n} (tidy : Tidy m)
    (allowed : code.isShared x = false ∨ code.changes f x = true)
    (stores : m.allocate.store x (.own m.next) = some after) : Near code f m after := by
  obtain ⟨stored, sameItems, sameNext⟩ := store_same stores
  have values : ∀ z, after.value z = if z = x then .own m.next else m.value z := stored
  constructor
  case next => rw [sameNext]; simp [Memory.allocate]
  case tidy =>
    constructor
    · intro y z b one two
      rw [values] at one two
      by_cases first : y = x <;> by_cases second : z = x <;>
        simp only [first, second, ite_true, ite_false, Value.own.injEq] at one two ⊢
      · subst one; have := tidy.made z _ two; omega
      · subst two; have := tidy.made y _ one; omega
      · exact tidy.once y z b one two
    · intro z b owner
      rw [values] at owner
      rw [sameNext]
      simp only [Memory.allocate]
      by_cases same : z = x <;> simp only [same, ite_true, ite_false, Value.own.injEq] at owner
      · omega
      · have := tidy.made z b owner; omega
  case constants =>
    intro z shared
    rw [values]
    by_cases same : z = x
    · subst same
      right
      refine ⟨allowed.resolve_left (by simp [shared]), m.next, by simp, Nat.le_refl _, ?_⟩
      rw [sameItems]; simp [Memory.allocate]
    · left; simp [same]
  case items =>
    intro b old _
    rw [sameItems]
    simp only [Memory.allocate]
    rw [ite_eq_right (by omega)]
  case locals =>
    intro z b here owner
    rw [values] at owner
    by_cases same : z = x <;> simp only [same, ite_true, ite_false, Value.own.injEq] at owner
    · right; omega
    · left; exact ⟨z, here, owner⟩

theorem act_near {code : Code n} {f : Nat} {a : Act n} {m after : Memory n} (tidy : Tidy m)
    (keeping : keeps code f (.act a) = true) (acts : m.act a = some after) :
    Near code f m after := by
  have stores : ∀ {x : Fin n} {v : Value}, code.isShared x = false → (∀ b, v ≠ .own b) →
      m.store x v = some after → Near code f m after := by
    intro x v here notOwn stores
    exact store_near tidy here stores rfl rfl (fun _ => .inl rfl)
      (fun b h => absurd h (notOwn b))
  cases a with
  | make x =>
    simp only [keeps, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at keeping
    exact make_near tidy keeping.1 acts
  | move x y =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    have values : ∀ z, (m.put y .empty).value z = m.value z ∨
        (code.isShared z = false ∧ (m.put y .empty).value z = .empty) := by
      intro z
      by_cases same : z = y
      · subst same; right; simp [Memory.put, keeping.1.2]
      · left; simp [Memory.put, same]
    simp only [Memory.act] at acts
    split at acts
    · rename_i b holds
      refine store_near tidy keeping.1.1 acts rfl rfl values (fun c h => ?_)
      simp only [Value.own.injEq] at h
      subst h
      exact ⟨y, keeping.1.2, holds, by simp [Memory.put]⟩
    · exact store_near tidy keeping.1.1 acts rfl rfl values (by simp)
    · simp at acts
  | look x y =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    simp only [Memory.act] at acts
    split at acts
    · simp at acts
    · exact stores keeping.1 (by simp) acts
    all_goals
      split at acts
      · exact stores keeping.1 (by simp) acts
      · simp at acts
  | read x deep =>
    simp only [Memory.act] at acts
    split at acts
    · simp at acts
    · simp only [Option.some.injEq] at acts; subst acts; exact .refl tidy
    all_goals
      split at acts <;> simp at acts
      subst acts; exact .refl tidy
  | give x =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    simp only [Memory.act] at acts
    split at acts
    · exact stores keeping.1 (by simp) acts
    · exact stores keeping.1 (by simp) acts
    · simp at acts
  | gather x y =>
    simp only [keeps, Bool.not_eq_true'] at keeping
    simp only [Memory.act] at acts
    split at acts
    · rename_i b holds
      split at acts
      · split at acts
        · simp at acts
        · simp only [Option.some.injEq] at acts; subst acts; exact .refl tidy
        all_goals
          split at acts <;> simp at acts
          subst acts; exact gain_near tidy keeping holds _
      · simp at acts
    · simp only [Option.some.injEq] at acts; subst acts; exact .refl tidy
    · simp at acts
  | spread x y =>
    simp only [keeps, Bool.not_eq_true'] at keeping
    simp only [Memory.act] at acts
    split at acts
    · rename_i b holds
      split at acts
      · split at acts
        · simp at acts
        · simp only [Option.some.injEq] at acts; subst acts; exact .refl tidy
        all_goals
          split at acts <;> simp at acts
          subst acts; exact gain_near tidy keeping holds _
      · simp at acts
    · simp only [Option.some.injEq] at acts; subst acts; exact .refl tidy
    · simp at acts
  | clear x =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    exact stores keeping.1 (by simp) acts
  | pick x y place =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    have notOwn : ∀ b c, m.itemAt b place ≠ .own c := by
      intro b c; simp only [Memory.itemAt]; split <;> simp
    simp only [Memory.act] at acts
    split at acts
    · simp at acts
    · exact stores keeping.1 (by simp) acts
    all_goals
      split at acts
      · exact stores keeping.1 (notOwn _) acts
      · simp at acts

theorem Tidy.entered {code : Code n} {m : Memory n} (tidy : Tidy m) : Tidy (m.entered code) := by
  constructor <;> simp only [Memory.entered]
  · intro x y b one two
    split at one <;> split at two <;> first | exact tidy.once x y b one two | simp_all
  · intro x b owner
    split at owner <;> first | exact tidy.made x b owner | simp_all

theorem call_near {code : Code n} {f g : Nat} {m after closed : Memory n} (tidy : Tidy m)
    (keeping : keeps code f (.call g) = true) (inner : Near code g (m.entered code) after)
    (closes : after.close code.locals = some closed) :
    Near code f m (closed.returned code m) := by
  obtain ⟨sameItems, sameNext⟩ := close_same closes
  have outside : ∀ x, code.isShared x = true →
      (closed.returned code m).value x = after.value x := by
    intro x shared
    have := close_value closes x
    simp_all [Memory.returned, Code.locals]
  have inside : ∀ x, code.isShared x = false →
      (closed.returned code m).value x = m.value x := by
    intro x here; simp [Memory.returned, here]
  have constants : ∀ x, code.isShared x = true →
      (closed.returned code m).value x = m.value x ∨ (code.changes f x = true ∧
        ∃ b, (closed.returned code m).value x = .own b ∧ m.next ≤ b ∧ after.items b = []) := by
    intro x shared
    rw [outside x shared]
    rcases inner.constants x shared with same | ⟨changed, b, owner, new, empty⟩
    · left; simpa [Memory.entered, shared] using same
    · right
      simp only [keeps, passes, List.all_eq_true, List.mem_finRange, forall_const,
        Bool.or_eq_true, Bool.not_eq_true', Bool.and_eq_false_iff] at keeping
      have named := keeping x
      simp only [shared, changed, Bool.true_eq_false, or_self, false_or] at named
      exact ⟨named, b, owner, new, empty⟩
  have next : m.next ≤ closed.next := by rw [sameNext]; exact inner.next
  constructor
  case next => exact next
  case tidy =>
    have owners : ∀ x b, (closed.returned code m).value x = .own b →
        m.value x = .own b ∨ (code.isShared x = true ∧ m.next ≤ b ∧ after.value x = .own b) := by
      intro x b owner
      cases shared : code.isShared x with
      | false => left; rwa [inside x shared] at owner
      | true =>
        rcases constants x shared with same | ⟨_, c, holds, new, _⟩
        · left; rwa [same] at owner
        · right
          rw [holds] at owner
          simp only [Value.own.injEq] at owner
          subst owner
          exact ⟨rfl, new, by rw [← outside x shared]; exact holds⟩
    constructor
    · intro x y b one two
      rcases owners x b one with first | ⟨_, new, first⟩ <;>
        rcases owners y b two with second | ⟨_, new', second⟩
      · exact tidy.once x y b first second
      · have := tidy.made x b first; omega
      · have := tidy.made y b second; omega
      · exact inner.tidy.once x y b first second
    · intro x b owner
      show b < closed.next
      rcases owners x b owner with first | ⟨_, _, second⟩
      · have := tidy.made x b first; omega
      · rw [sameNext]; exact inner.tidy.made x b second
  case constants =>
    intro x shared
    rcases constants x shared with same | ⟨changed, b, owner, new, empty⟩
    · exact .inl same
    · exact .inr ⟨changed, b, owner, new, by simpa [Memory.returned, sameItems] using empty⟩
  case items =>
    intro b old _
    have := inner.items b old (by intro x here; simp [Memory.entered, here])
    simpa [Memory.returned, Memory.entered, sameItems] using this
  case locals =>
    intro x b here owner
    rw [inside x here] at owner
    exact .inl ⟨x, here, owner⟩

/-- The code that runs when the value of `x` is freed changes what `f` says it changes. -/
theorem freeing_keeps {code : Code n} {f g : Nat} {x : Fin n} {m : Memory n}
    (free : freeing code f x = true) (runs : m.disposed code x = some g) :
    keeps code f (.call g) = true := by
  simp only [Memory.disposed] at runs
  split at runs
  · simpa [freeing, runs, keeps] using free
  · simp at runs

/-- The same for the code that runs after a simple statement. -/
theorem after_keeps {code : Code n} {f g : Nat} {a : Act n} {m : Memory n}
    (keeping : keeps code f (.act a) = true) (runs : m.after code a = some g) :
    keeps code f (.call g) = true := by
  simp only [Memory.after, Option.bind_eq_some_iff] at runs
  obtain ⟨x, target, runs⟩ := runs
  have free : freeing code f x = true := by
    cases a <;> simp only [Act.frees, Option.some.injEq, reduceCtorEq] at target
    all_goals
      subst target
      simp only [keeps, Bool.and_eq_true] at keeping
      exact keeping.2
  exact freeing_keeps free runs

/-- The blocks that nobody touches while a called function runs: those that waited before,
and those of the caller's own variables. -/
def Code.waiting (code : Code n) (kept : Nat → List Nat → Prop) (m : Memory n) (b : Nat)
    (items : List Nat) : Prop :=
  kept b items ∨ (m.items b = items ∧ ∃ x, code.isShared x = false ∧ m.value x = .own b)

theorem Fits.tidy {a : Facts n} {m : Memory n} (fits : Fits kept a m) : Tidy m where
  once := fits.once
  made x b owner := fits.fresh b (fits.alive x b owner)

/-- The facts a body starts with are true when it is called. -/
theorem entered_fits {code : Code n} {f : Nat} {a : Facts n} {m : Memory n}
    (fits : Fits kept a m) (ready : a.ready code f = true) :
    Fits (code.waiting kept m) (.entry code f) (m.entered code) := by
  simp only [Facts.ready, List.all_eq_true, List.mem_finRange, forall_const, Bool.or_eq_true,
    Bool.not_eq_true', Bool.and_eq_true, Facts.usable] at ready
  have values : ∀ {x v}, (m.entered code).value x = v → v ≠ .empty →
      code.isShared x = true ∧ m.value x = v := by
    intro x v h some
    simp only [Memory.entered] at h
    split at h
    · rename_i shared; exact ⟨shared, h⟩
    · exact absurd h.symm some
  -- what a constant sees is owned by the constants that the code names
  have seen : ∀ {x b}, code.isShared x = true → code.uses f x = true → m.Seen (a.look x) b →
      (m.entered code).Seen ((Facts.entry code f).look x) b := by
    intro x b shared used sees d reach
    obtain ⟨y, looks, owner⟩ := sees d reach
    have known := ready x
    simp only [shared, used, Bool.and_self, Bool.true_eq_false, false_or] at known
    have target := known.2 y
    simp only [looks, Bool.true_eq_false, false_or] at target
    exact ⟨y, by simp [Facts.entry, shared, target.2], by
      simp [Memory.entered, target.1, owner]⟩
  have here : ∀ {x}, code.isShared x = true → code.uses f x = true → a.lost x = false := by
    intro x shared used
    have known := ready x
    simp only [shared, used, Bool.and_self, Bool.true_eq_false, false_or] at known
    exact known.1.1.1.2
  constructor
  case reached => rfl
  case empty =>
    intro x h
    simp only [Memory.entered] at h
    cases shared : code.isShared x with
    | false => simp [Facts.entry, shared]
    | true =>
      simp only [shared, ite_true] at h
      cases used : code.uses f x with
      | false => simp [Facts.entry, used]
      | true =>
        have known := ready x
        simp only [shared, used, Bool.and_self, Bool.true_eq_false, false_or] at known
        simp [fits.empty x h] at known
  case own =>
    intro x b h
    obtain ⟨shared, h⟩ := values h (by simp)
    cases used : code.uses f x with
    | false => simp [Facts.entry, shared, used]
    | true =>
      have known := ready x
      simp only [shared, used, Bool.and_self, Bool.true_eq_false, false_or,
        fits.own x b h] at known
      simp [Facts.entry, shared, known.1.1.2]
  case look =>
    intro x b h
    obtain ⟨shared, h⟩ := values h (by simp)
    cases used : code.uses f x with
    | false => simp [Facts.entry, shared, used]
    | true =>
      have known := ready x
      simp only [shared, used, Bool.and_self, Bool.true_eq_false, false_or,
        fits.look x b h] at known
      simp [Facts.entry, shared, known.1.2]
  case ref =>
    intro x b h
    obtain ⟨shared, h⟩ := values h (by simp)
    cases used : code.uses f x with
    | false => left; simp [Facts.entry, shared, used]
    | true =>
      right
      exact seen shared used ((fits.ref x b h).resolve_left (by simp [here shared used]))
  case item =>
    intro x b h
    obtain ⟨shared, h⟩ := values h (by simp)
    cases used : code.uses f x with
    | false => left; simp [Facts.entry, shared, used]
    | true =>
      right; intro c mem
      exact seen shared used
        ((fits.item x b h).resolve_left (by simp [here shared used]) c mem)
  case alive => intro x b h; exact fits.alive x b (values h (by simp)).2
  case once =>
    intro x y b one two
    exact fits.once x y b (values one (by simp)).2 (values two (by simp)).2
  case fresh => exact fits.fresh
  case held =>
    intro b h
    rcases fits.held b h with ⟨ds, waits⟩ | ⟨x, owner⟩
    · exact .inl ⟨ds, .inl waits⟩
    · cases shared : code.isShared x with
      | true => right; exact ⟨x, by simp [Memory.entered, shared, owner]⟩
      | false => left; exact ⟨_, .inr ⟨rfl, x, shared, owner⟩⟩
  case safe =>
    intro b ds waits
    rcases waits with waits | ⟨items, y, there, owner⟩
    · obtain ⟨living, items, nobody⟩ := fits.safe b ds waits
      exact ⟨living, items, fun x h => nobody x (values h (by simp)).2⟩
    · refine ⟨fits.alive y b owner, items, fun x h => ?_⟩
      obtain ⟨shared, h⟩ := values h (by simp)
      have := fits.once x y b h owner
      subst this
      simp [shared] at there

/-- The body of a function that `keeps` its word changes only the constants it names. -/
theorem run_near {code : Code n} (words : ∀ g, keeps code g (code.body g) = true) :
    ∀ (steps f : Nat) (s : Stmt n) (m : Memory n) (answers : List Bool), Tidy m →
      keeps code f s = true → (run code steps s m answers).Near code f m := by
  intro steps
  induction steps with
  | zero => intro f s m answers _ _; simp [run, Outcome.Near]
  | succ steps again =>
    intro f s m answers tidy keeping
    cases s with
    | skip => exact Near.refl tidy
    | stop => exact Near.refl tidy
    | again => exact Near.refl tidy
    | act a =>
      simp only [run]
      cases acts : m.act a with
      | none => simp [Outcome.Near]
      | some after =>
        have first := act_near tidy keeping acts
        simp only
        cases runs : m.after code a with
        | none => exact first
        | some g =>
          have second := again f (.call g) after answers first.tidy (after_keeps keeping runs)
          simp only
          cases ran : run code steps (.call g) after answers with
          | error => simp [Outcome.Near]
          | unfinished => simp [Outcome.Near]
          | done exit last left =>
            rw [ran] at second
            exact first.trans second
    | seq s t =>
      simp only [keeps, Bool.and_eq_true] at keeping
      have first := again f s m answers tidy keeping.1
      simp only [run]
      cases ran : run code steps s m answers with
      | error => simp [Outcome.Near]
      | unfinished => simp [Outcome.Near]
      | done exit after rest =>
        rw [ran] at first
        cases exit with
        | normal =>
          have second := again f t after rest first.tidy keeping.2
          simp only
          cases ranTwo : run code steps t after rest with
          | error => simp [Outcome.Near]
          | unfinished => simp [Outcome.Near]
          | done exit last left =>
            rw [ranTwo] at second
            exact Near.trans first second
        | stopped => exact first
        | continued => exact first
    | ite s t =>
      simp only [keeps, Bool.and_eq_true] at keeping
      match answers with
      | [] => simp [run, Outcome.Near]
      | true :: rest => simpa only [run] using again f s m rest tidy keeping.1
      | false :: rest => simpa only [run] using again f t m rest tidy keeping.2
    | scope x s =>
      simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
      have outside : ∀ {a b : Memory n}, Tidy a → a.store x .empty = some b →
          Near code f a b := by
        intro a b tidy stores
        exact store_near tidy keeping.1.1 stores rfl rfl (fun _ => .inl rfl) (by simp)
      simp only [run]
      cases opens : m.store x .empty with
      | none => simp [Outcome.Near]
      | some opened =>
        have first := outside tidy opens
        have inner := again f s opened answers first.tidy keeping.2
        simp only
        cases ran : run code steps s opened answers with
        | error => simp [Outcome.Near]
        | unfinished => simp [Outcome.Near]
        | done exit after rest =>
          rw [ran] at inner
          simp only
          cases closes : after.store x .empty with
          | none => simp [Outcome.Near]
          | some closed =>
            have sofar := (first.trans inner).trans (outside inner.tidy closes)
            simp only
            cases runs : after.disposed code x with
            | none => exact sofar
            | some g =>
              have second := again f (.call g) closed rest sofar.tidy
                (freeing_keeps keeping.1.2 runs)
              simp only
              cases ranCode : run code steps (.call g) closed rest with
              | error => simp [Outcome.Near]
              | unfinished => simp [Outcome.Near]
              | done other last left =>
                rw [ranCode] at second
                exact sofar.trans second
    | loop body step =>
      have whole := keeping
      simp only [keeps, Bool.and_eq_true] at keeping
      have first := again f body m answers tidy keeping.1
      simp only [run]
      cases ran : run code steps body m answers with
      | error => simp [Outcome.Near]
      | unfinished => simp [Outcome.Near]
      | done exit after rest =>
        rw [ran] at first
        have onward : (match run code steps step after rest with
            | .done .stopped last left => Outcome.done .normal last left
            | .done _ last left => run code steps (.loop body step) last left
            | other => other).Near code f m := by
          have second := again f step after rest first.tidy keeping.2
          cases ranTwo : run code steps step after rest with
          | error => simp [Outcome.Near]
          | unfinished => simp [Outcome.Near]
          | done exit last left =>
            rw [ranTwo] at second
            have sofar : Near code f m last := Near.trans first second
            have more : (run code steps (.loop body step) last left).Near code f m := by
              have next := again f (.loop body step) last left sofar.tidy whole
              cases ranMore : run code steps (.loop body step) last left with
              | error => simp [Outcome.Near]
              | unfinished => simp [Outcome.Near]
              | done exit final other =>
                rw [ranMore] at next
                exact sofar.trans next
            cases exit with
            | stopped => exact sofar
            | normal => exact more
            | continued => exact more
        cases exit with
        | stopped => exact first
        | normal => exact onward
        | continued => exact onward
    | call g =>
      have inner := again g (code.body g) (m.entered code) answers tidy.entered (words g)
      simp only [run]
      cases ran : run code steps (code.body g) (m.entered code) answers with
      | error => simp [Outcome.Near]
      | unfinished => simp [Outcome.Near]
      | done exit after rest =>
        rw [ran] at inner
        simp only
        cases closes : after.close code.locals with
        | none => simp [Outcome.Near]
        | some closed =>
          exact call_near tidy keeping inner closes

/-- The facts of the caller are true after the call, when those of the called function are. -/
theorem returned_fits {code : Code n} {f : Nat} {a inside : Facts n}
    {m after closed : Memory n} (fits : Fits kept a m)
    (near : Near code f (m.entered code) after) (closes : after.close code.locals = some closed)
    (closedFits : Fits (code.waiting kept m) inside closed) :
    Fits kept (a.called code f) (closed.returned code m) := by
  obtain ⟨sameItems, _⟩ := close_same closes
  have values : ∀ x, code.isShared x = true → closed.value x = after.value x := by
    intro x shared
    have := close_value closes x
    simp_all [Code.locals]
  have freed : ∀ x, code.isShared x = false → closed.value x = .empty := by
    intro x shared
    have := close_value closes x
    simp_all [Code.locals]
  have constants : ∀ x, code.isShared x = true → closed.value x = m.value x ∨
      (code.changes f x = true ∧ ∃ b, closed.value x = .own b ∧ closed.items b = []) := by
    intro x shared
    rw [values x shared, sameItems]
    rcases near.constants x shared with same | ⟨changed, b, owner, _, empty⟩
    · left; simpa [Memory.entered, shared] using same
    · exact .inr ⟨changed, b, owner, empty⟩
  -- a variable holds what it held, or it is a constant with a new value that has no items
  have now : ∀ x, (closed.returned code m).value x = m.value x ∨ (code.isShared x = true ∧
      code.changes f x = true ∧ ∃ b, (closed.returned code m).value x = .own b ∧
        closed.items b = []) := by
    intro x
    cases shared : code.isShared x with
    | false => left; simp [Memory.returned, shared]
    | true =>
      rcases constants x shared with same | ⟨changed, b, owner, empty⟩
      · left; simp [Memory.returned, shared, same]
      · right; exact ⟨rfl, changed, b, by simp [Memory.returned, shared, owner], empty⟩
  have old : ∀ {b}, b < m.next → closed.items b = m.items b := by
    intro b before
    rw [sameItems]
    exact near.items b before (by intro x here; simp [Memory.entered, here])
  -- what is seen is still seen, or somebody it looks at may have changed
  have onward : ∀ {x b}, m.Seen (a.look x) b → (a.called code f).lost x = true ∨
      (closed.returned code m).Seen ((a.called code f).look x) b := by
    intro x b sees
    by_cases touched : ∃ y, code.isShared y = true ∧ code.changes f y = true ∧ a.look x y = true
    · left
      obtain ⟨y, shared, changed, looks⟩ := touched
      simp only [Facts.called, Bool.or_eq_true, List.any_eq_true, List.mem_finRange, true_and,
        Bool.and_eq_true]
      exact .inr ⟨y, ⟨shared, changed⟩, looks⟩
    · right
      intro d reach
      have before : Reach m.items b d := by
        refine Reach.same (fun c first => ?_) reach
        obtain ⟨y, _, owner⟩ := sees c first
        exact old (fits.fresh c (fits.alive y c owner))
      obtain ⟨y, looks, owner⟩ := sees d before
      refine ⟨y, looks, ?_⟩
      rcases now y with same | ⟨shared, changed, _⟩
      · rw [same]; exact owner
      · exact absurd ⟨y, shared, changed, looks⟩ touched
  have quiet : ∀ {x}, a.lost x = true → (a.called code f).lost x = true := by
    intro x lost; simp [Facts.called, lost]
  have waiting := closedFits.safe
  simp only [Code.waiting] at waiting
  constructor
  case reached => exact fits.reached
  case empty =>
    intro x h
    rcases now x with same | ⟨_, _, b, owner, _⟩
    · rw [same] at h; exact fits.empty x h
    · simp [owner] at h
  case own =>
    intro x b h
    rcases now x with same | ⟨shared, changed, _⟩
    · rw [same] at h; simp [Facts.called, fits.own x b h]
    · simp [Facts.called, shared, changed]
  case look =>
    intro x b h
    rcases now x with same | ⟨_, _, c, owner, _⟩
    · rw [same] at h; exact fits.look x b h
    · simp [owner] at h
  case ref =>
    intro x b h
    rcases now x with same | ⟨_, _, c, owner, _⟩
    · rw [same] at h
      rcases fits.ref x b h with lost | sees
      · exact .inl (quiet lost)
      · exact onward sees
    · simp [owner] at h
  case item =>
    intro x b h
    rcases now x with same | ⟨_, _, c, owner, empty⟩
    · rw [same] at h
      rcases fits.item x b h with lost | sees
      · exact .inl (quiet lost)
      · by_cases gone : (a.called code f).lost x = true
        · exact .inl gone
        · right; intro c mem
          have : c ∈ m.items b := by
            rw [← old (fits.fresh b (fits.alive x b h))]; exact mem
          exact (onward (sees c this)).resolve_left gone
    · right; intro d mem
      rw [owner] at h
      simp only [Value.own.injEq] at h
      subst h
      have : d ∈ closed.items c := mem
      simp [empty] at this
  case alive =>
    intro x b h
    simp only [Memory.returned] at h ⊢
    cases shared : code.isShared x with
    | true => simp only [shared, ite_true] at h; exact closedFits.alive x b h
    | false =>
      simp only [shared] at h
      exact (waiting b _ (.inr ⟨rfl, x, shared, h⟩)).1
  case once =>
    intro x y b one two
    simp only [Memory.returned] at one two
    cases first : code.isShared x <;> cases second : code.isShared y <;>
      simp only [first, second, ite_true, Bool.false_eq_true, ite_false] at one two
    · exact fits.once x y b one two
    · exact absurd two ((waiting b _ (.inr ⟨rfl, x, first, one⟩)).2.2 y)
    · exact absurd one ((waiting b _ (.inr ⟨rfl, y, second, two⟩)).2.2 x)
    · exact closedFits.once x y b one two
  case fresh => exact closedFits.fresh
  case held =>
    intro b h
    rcases closedFits.held b h with ⟨ds, waits | ⟨_, x, here, owner⟩⟩ | ⟨x, owner⟩
    · exact .inl ⟨ds, waits⟩
    · right; exact ⟨x, by simp [Memory.returned, here, owner]⟩
    · right
      cases shared : code.isShared x with
      | true => exact ⟨x, by simp [Memory.returned, shared, owner]⟩
      | false => simp [freed x shared] at owner
  case safe =>
    intro b ds waits
    obtain ⟨living, items, nobody⟩ := waiting b ds (.inl waits)
    refine ⟨living, items, fun x h => ?_⟩
    simp only [Memory.returned] at h
    cases shared : code.isShared x with
    | true => simp only [shared, ite_true] at h; exact nobody x h
    | false =>
      simp only [shared] at h
      exact (fits.safe b ds waits).2.2 x h

end Tz
