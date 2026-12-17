import Tz.Meaning

/-!
Every simple statement the check accepts runs without a memory error, and the facts after it
are true of the memory after it.
-/

namespace Tz

variable {kept : Nat → List Nat → Prop}

/-- A value on its way into a variable: nobody owns its block at this moment. -/
structure Flying (kept : Nat → List Nat → Prop) (a : Facts n) (m : Memory n) (v : Value)
    (g : Given n) : Prop where
  reached : a.reached = true
  empty : ∀ x, m.value x = .empty → a.empty x = true
  own : ∀ x b, m.value x = .own b → a.own x = true
  look : ∀ x b, m.value x = .ref b → a.ref x = true
  ref : ∀ x b, m.value x = .ref b → a.lost x = true ∨ m.Seen (a.look x) b
  item : ∀ x b, m.value x = .own b → a.lost x = true ∨ ∀ c ∈ m.items b, m.Seen (a.look x) c
  alive : ∀ x b, m.value x = .own b → m.alive b = true
  once : ∀ x y b, m.value x = .own b → m.value y = .own b → x = y
  fresh : ∀ b, m.alive b = true → b < m.next
  held : ∀ b, m.alive b = true →
    v = .own b ∨ (∃ items, kept b items) ∨ ∃ x, m.value x = .own b
  safe : ∀ b items, kept b items →
    m.alive b = true ∧ m.items b = items ∧ v ≠ .own b ∧ ∀ x, m.value x ≠ .own b
  givenEmpty : v = .empty → g.empty = true
  givenOwn : ∀ b, v = .own b → g.own = true ∧ m.alive b = true ∧ ∀ x, m.value x ≠ .own b
  givenLook : ∀ b, v = .ref b → g.ref = true
  givenRef : ∀ b, v = .ref b → g.lost = true ∨ m.Seen g.look b
  givenItem : ∀ b, v = .own b → g.lost = true ∨ ∀ c ∈ m.items b, m.Seen g.look c

/-- What is seen is still seen after `x` gets a new value, when nobody looked at `x`. -/
theorem seen_stored {m after : Memory n} {look wider : Fin n → Bool} {x : Fin n} {b : Nat}
    (seen : m.Seen look b) (items : after.items = m.items)
    (others : ∀ y, y ≠ x → after.value y = m.value y) (nobody : look x = false)
    (more : ∀ y, y ≠ x → look y = true → wider y = true) : after.Seen wider b := by
  intro d reach
  rw [items] at reach
  obtain ⟨y, looks, owner⟩ := seen d reach
  have other : y ≠ x := by rintro rfl; simp_all
  exact ⟨y, more y other looks, by rw [others y other]; exact owner⟩

/-- Freeing the old value and storing the new one is safe. -/
theorem store_fits {a : Facts n} {m : Memory n} {v : Value} {g : Given n}
    (flying : Flying kept a m v g) (x : Fin n) :
    ∃ after, m.store x v = some after ∧ Fits kept (a.put x g) after := by
  have freed : ∃ alive, m.store x v = some ({ m with alive := alive }.put x v) ∧
      ∀ b, alive b = (m.alive b && !decide (m.value x = .own b)) := by
    cases old : m.value x with
    | empty => exact ⟨m.alive, by simp [Memory.store, Memory.drop, old], by simp⟩
    | nothing => exact ⟨m.alive, by simp [Memory.store, Memory.drop, old], by simp⟩
    | ref c => exact ⟨m.alive, by simp [Memory.store, Memory.drop, old], by simp⟩
    | own c =>
      have living := flying.alive x c old
      refine ⟨fun b => b != c && m.alive b, ?_, ?_⟩
      · simp [Memory.store, Memory.drop, Memory.free, old, living]
      · intro b
        by_cases same : b = c
        · simp [same]
        · have : ¬ c = b := fun h => same h.symm
          simp [bne, same, this]
  obtain ⟨living, stores, lives⟩ := freed
  refine ⟨_, stores, ?_⟩
  have atX : ({ m with alive := living }.put x v).value x = v := by simp [Memory.put]
  have others : ∀ y, y ≠ x → ({ m with alive := living }.put x v).value y = m.value y := by
    intro y other; simp [Memory.put, other]
  have items : ({ m with alive := living }.put x v).items = m.items := rfl
  have alives : ({ m with alive := living }.put x v).alive = living := rfl
  obtain ⟨reached, empty, own, look, ref, item, alive, once, fresh, held, safe, givenEmpty,
    givenOwn, givenLook, givenRef, givenItem⟩ := flying
  -- what `z` saw it still sees
  have onward : ∀ {look : Fin n → Bool} {b : Nat}, m.Seen look b → look x = false →
      ({ m with alive := living }.put x v).Seen (fun y => decide (y ≠ x) && look y) b := by
    intro look b seen nobody
    exact seen_stored seen items others nobody (by intro y other looks; simp [other, looks])
  constructor
  case reached => exact reached
  case empty =>
    intro z h
    by_cases same : z = x
    · subst same; rw [atX] at h; simp [Facts.put, givenEmpty h]
    · rw [others z same] at h; simp [Facts.put, same, empty z h]
  case own =>
    intro z b h
    by_cases same : z = x
    · subst same; rw [atX] at h; simp [Facts.put, (givenOwn b h).1]
    · rw [others z same] at h; simp [Facts.put, same, own z b h]
  case look =>
    intro z b h
    by_cases same : z = x
    · subst same; rw [atX] at h; simp [Facts.put, givenLook b h]
    · rw [others z same] at h; simp [Facts.put, same, look z b h]
  case ref =>
    intro z b h
    by_cases same : z = x
    · subst same; rw [atX] at h
      rcases givenRef b h with lost | seen
      · left; simp [Facts.put, lost]
      · cases mine : g.look z with
        | true => left; simp [Facts.put, mine]
        | false => right; simpa [Facts.put] using onward seen mine
    · rw [others z same] at h
      rcases ref z b h with lost | seen
      · left; simp [Facts.put, same, lost]
      · cases mine : a.look z x with
        | true => left; simp [Facts.put, same, mine]
        | false => right; simpa [Facts.put, same] using onward seen mine
  case item =>
    intro z b h
    by_cases same : z = x
    · subst same; rw [atX] at h
      rcases givenItem b h with lost | seen
      · left; simp [Facts.put, lost]
      · cases mine : g.look z with
        | true => left; simp [Facts.put, mine]
        | false => right; intro c mem; simpa [Facts.put] using onward (seen c mem) mine
    · rw [others z same] at h
      rcases item z b h with lost | seen
      · left; simp [Facts.put, same, lost]
      · cases mine : a.look z x with
        | true => left; simp [Facts.put, same, mine]
        | false => right; intro c mem; simpa [Facts.put, same] using onward (seen c mem) mine
  case alive =>
    intro z b h
    rw [alives, lives]
    by_cases same : z = x
    · subst same; rw [atX] at h
      have := givenOwn b h
      simp [this.2.1, this.2.2 z]
    · rw [others z same] at h
      have notX : m.value x ≠ .own b := fun owner => same (once z x b h owner)
      simp [alive z b h, notX]
  case once =>
    intro y z b first second
    by_cases one : y = x <;> by_cases two : z = x
    · rw [one, two]
    · subst one; rw [atX] at first; rw [others z two] at second
      exact absurd second ((givenOwn b first).2.2 z)
    · subst two; rw [atX] at second; rw [others y one] at first
      exact absurd first ((givenOwn b second).2.2 y)
    · rw [others y one] at first; rw [others z two] at second
      exact once y z b first second
  case fresh =>
    intro b h
    rw [alives, lives] at h
    simp only [Bool.and_eq_true] at h
    exact fresh b h.1
  case held =>
    intro b h
    rw [alives, lives] at h
    simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at h
    rcases held b h.1 with given | waits | ⟨y, owner⟩
    · right; exact ⟨x, by rw [atX]; exact given⟩
    · left; exact waits
    · right
      have other : y ≠ x := by rintro rfl; exact h.2 owner
      exact ⟨y, by rw [others y other]; exact owner⟩
  case safe =>
    intro b ds waits
    obtain ⟨living', same, notV, nobody⟩ := safe b ds waits
    refine ⟨by rw [alives, lives]; simp [living', nobody x], same, ?_⟩
    intro z
    by_cases same : z = x
    · subst same; rw [atX]; exact notV
    · rw [others z same]; exact nobody z

/-- A value that is not a block flies in without conditions. -/
theorem Fits.flying {a : Facts n} {m : Memory n} (fits : Fits kept a m) {v : Value}
    {g : Given n} (notOwn : ∀ b, v ≠ .own b) (empty : v = .empty → g.empty = true)
    (ref : ∀ b, v = .ref b → g.ref = true ∧ (g.lost = true ∨ m.Seen g.look b)) :
    Flying kept a m v g where
  reached := fits.reached
  empty := fits.empty
  own := fits.own
  look := fits.look
  ref := fits.ref
  item := fits.item
  alive := fits.alive
  once := fits.once
  fresh := fits.fresh
  held b h := .inr (fits.held b h)
  safe b ds h := ⟨(fits.safe b ds h).1, (fits.safe b ds h).2.1, notOwn b, (fits.safe b ds h).2.2⟩
  givenEmpty := empty
  givenOwn b h := absurd h (notOwn b)
  givenLook b h := (ref b h).1
  givenRef b h := (ref b h).2
  givenItem b h := absurd h (notOwn b)

theorem Fits.flying_empty {a : Facts n} {m : Memory n} (fits : Fits kept a m) :
    Flying kept a m .empty { empty := true } :=
  fits.flying (by simp) (by simp) (by simp)

/-- Closing a block frees its variable. -/
theorem left_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n) :
    ∃ after, m.store x .empty = some after ∧ Fits kept (a.left x) after := by
  simpa [Facts.left, fits.reached] using store_fits fits.flying_empty x

/-- What is seen stays seen when a new block appears: nobody could get to it before. -/
theorem seen_allocated {a : Facts n} {m : Memory n} (fits : Fits kept a m)
    {look : Fin n → Bool} {b : Nat} (seen : m.Seen look b) : m.allocate.Seen look b := by
  intro d reach
  have old : Reach m.items b d := by
    refine Reach.same (fun c first => ?_) reach
    obtain ⟨y, _, owner⟩ := seen c first
    have := fits.fresh c (fits.alive y c owner)
    simp only [Memory.allocate]
    rw [ite_eq_right (by omega)]
  obtain ⟨y, looks, owner⟩ := seen d old
  exact ⟨y, looks, by simpa [Memory.allocate] using owner⟩

theorem make_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n) :
    ∃ after, m.allocate.store x (.own m.next) = some after ∧
      Fits kept (a.put x { own := true }) after := by
  apply store_fits
  have old : ∀ {b}, m.alive b = true → b ≠ m.next := by
    intro b living same; have := fits.fresh b living; omega
  have same : ∀ {b}, m.alive b = true → m.allocate.items b = m.items b := by
    intro b living; simp [Memory.allocate, old living]
  constructor
  case reached => exact fits.reached
  case empty => exact fits.empty
  case own => exact fits.own
  case look => exact fits.look
  case ref =>
    intro z b h
    rcases fits.ref z b h with lost | seen
    · exact .inl lost
    · exact .inr (seen_allocated fits seen)
  case item =>
    intro z b h
    rcases fits.item z b h with lost | seen
    · exact .inl lost
    · refine .inr fun c mem => seen_allocated fits (seen c ?_)
      rwa [same (fits.alive z b h)] at mem
  case alive => intro z b h; simp [Memory.allocate, fits.alive z b h]
  case once => exact fits.once
  case fresh =>
    intro b h
    simp only [Memory.allocate, Bool.or_eq_true, beq_iff_eq] at h ⊢
    rcases h with rfl | h
    · omega
    · have := fits.fresh b h; omega
  case held =>
    intro b h
    simp only [Memory.allocate, Bool.or_eq_true, beq_iff_eq] at h
    rcases h with rfl | h
    · exact .inl rfl
    · exact .inr (fits.held b h)
  case safe =>
    intro b ds waits
    obtain ⟨living, items, nobody⟩ := fits.safe b ds waits
    refine ⟨by simp [Memory.allocate, living], by rw [same living, items], ?_, nobody⟩
    intro h; simp only [Value.own.injEq] at h; exact old living h.symm
  case givenEmpty => simp
  case givenOwn =>
    intro b h
    simp only [Value.own.injEq] at h
    subst h
    refine ⟨rfl, by simp [Memory.allocate], fun z h => ?_⟩
    exact old (fits.alive z _ h) rfl
  case givenLook => simp
  case givenRef => simp
  case givenItem =>
    intro b h
    simp only [Value.own.injEq] at h
    subst h
    right; intro c mem; simp [Memory.allocate] at mem

theorem usable_iff {a : Facts n} {x : Fin n} :
    a.usable x = true ↔ a.empty x = false ∧ a.lost x = false := by
  simp [Facts.usable]

/-- A usable variable holds `undefined`, or a block from which one gets only to blocks of the
variables that its facts name. -/
theorem usable_sees {a : Facts n} {m : Memory n} {x : Fin n} (fits : Fits kept a m)
    (usable : a.usable x = true) :
    m.value x = .nothing ∨
    (∃ b, m.value x = .own b ∧ m.alive b = true ∧ m.Seen (a.through x) b ∧
      ∀ c ∈ m.items b, m.Seen (a.look x) c) ∨
    (∃ b, m.value x = .ref b ∧ m.alive b = true ∧ a.ref x = true ∧ m.Seen (a.look x) b) := by
  obtain ⟨full, here⟩ := usable_iff.mp usable
  cases held : m.value x with
  | empty => have := fits.empty x held; simp_all
  | nothing => exact .inl rfl
  | own b =>
    have seen := (fits.item x b held).resolve_left (by simp [here])
    refine .inr (.inl ⟨b, rfl, fits.alive x b held, ?_, seen⟩)
    intro d reach
    have split : d = b ∨ ∃ c ∈ m.items b, Reach m.items c d := by
      clear held seen
      induction reach with
      | here => exact .inl rfl
      | item _ next again =>
        rcases again with rfl | ⟨c, mem, rest⟩
        · exact .inr ⟨_, next, .here⟩
        · exact .inr ⟨c, mem, .item rest next⟩
    rcases split with rfl | ⟨c, mem, rest⟩
    · exact ⟨x, by simp [Facts.through, fits.own x d held], held⟩
    · obtain ⟨y, looks, owner⟩ := seen c mem d rest
      exact ⟨y, by simp [Facts.through, looks], owner⟩
  | ref b =>
    have seen := (fits.ref x b held).resolve_left (by simp [here])
    obtain ⟨y, _, owner⟩ := seen b .here
    exact .inr (.inr ⟨b, rfl, fits.alive y b owner, fits.look x b held, seen⟩)

/-- Reading is safe, however deep it goes, when everything one gets to is owned. -/
theorem seen_touch {a : Facts n} {m : Memory n} (fits : Fits kept a m) :
    ∀ (deep : Nat) {look : Fin n → Bool} {b : Nat}, m.Seen look b → m.touch deep b = true := by
  intro deep
  induction deep with
  | zero =>
    intro look b seen
    obtain ⟨y, _, owner⟩ := seen b .here
    exact fits.alive y b owner
  | succ deep again =>
    intro look b seen
    obtain ⟨y, _, owner⟩ := seen b .here
    simp only [Memory.touch, fits.alive y b owner, Bool.true_and, List.all_eq_true]
    intro c mem
    exact again (look := look) fun d reach => seen d (reach.first mem)

theorem seen_through {a : Facts n} {m : Memory n} {y : Fin n} {b : Nat}
    (seen : m.Seen (a.look y) b) : m.Seen (a.through y) b :=
  seen.wider (by intro z looks; simp [Facts.through, looks])

theorem look_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (usable : a.usable y = true) :
    ∃ after, m.act (.look x y) = some after ∧
      Fits kept (a.put x { ref := true, look := a.through y }) after := by
  rcases usable_sees fits usable with none | ⟨b, holds, living, seen, _⟩ |
    ⟨b, holds, living, _, seen⟩
  · simpa [Memory.act, none] using store_fits (fits.flying (by simp) (by simp) (by simp)) x
  · simpa [Memory.act, holds, living] using store_fits (v := .ref b)
      (g := { ref := true, look := a.through y })
      (fits.flying (by simp) (by simp) (by intro c h; simp_all)) x
  · simpa [Memory.act, holds, living] using store_fits (v := .ref b)
      (g := { ref := true, look := a.through y })
      (fits.flying (by simp) (by simp)
        (by intro c h; simp only [Value.ref.injEq] at h; subst h
            exact ⟨rfl, .inr (seen_through seen)⟩)) x

theorem pick_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (place : Nat) (usable : a.usable y = true) :
    ∃ after, m.act (.pick x y place) = some after ∧
      Fits kept (a.put x { ref := true, look := a.look y }) after := by
  have found : ∀ {b}, (∀ c ∈ m.items b, m.Seen (a.look y) c) →
      Flying kept a m (m.itemAt b place) { ref := true, look := a.look y } := by
    intro b seen
    simp only [Memory.itemAt]
    split
    · rename_i c at_
      refine fits.flying (by simp) (by simp) (fun d h => ?_)
      simp only [Value.ref.injEq] at h
      subst h
      exact ⟨rfl, .inr (seen c (List.mem_of_getElem? at_))⟩
    · exact fits.flying (by simp) (by simp) (by simp)
  rcases usable_sees fits usable with none | ⟨b, holds, living, _, seen⟩ |
    ⟨b, holds, living, _, seen⟩
  · simpa [Memory.act, none] using store_fits (fits.flying (by simp) (by simp) (by simp)) x
  · simpa [Memory.act, holds, living] using store_fits (found seen) x
  · simpa [Memory.act, holds, living] using
      store_fits (found fun c mem d reach => seen d (reach.first mem)) x

theorem move_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (usable : a.usable y = true) (owner : a.ref y = false) :
    ∃ after, m.act (.move x y) = some after ∧
      Fits kept ((a.taken y).put x { own := true, look := a.look y, lost := a.look y y })
        after := by
  -- what is seen without `y` is seen after `y` is empty
  have onward : ∀ {look wider : Fin n → Bool} {b : Nat}, m.Seen look b → look y = false →
      (∀ z, z ≠ y → look z = true → wider z = true) → (m.put y .empty).Seen wider b := by
    intro look wider b seen nobody more
    exact seen_stored seen rfl (by intro z other; simp [Memory.put, other]) nobody more
  have flying : ∀ v, m.value y = v → (∀ b, v ≠ .ref b) → v ≠ .empty →
      Flying kept (a.taken y) (m.put y .empty) v
        { own := true, look := a.look y, lost := a.look y y } := by
    intro v holds notRef full
    have values : ∀ {z w}, (m.put y .empty).value z = w → w ≠ .empty →
        z ≠ y ∧ m.value z = w := by
      intro z w h some
      by_cases same : z = y
      · subst same; simp [Memory.put] at h; exact absurd h.symm some
      · exact ⟨same, by simpa [Memory.put, same] using h⟩
    constructor
    case reached => exact fits.reached
    case empty =>
      intro z h
      by_cases same : z = y
      · simp [Facts.taken, same]
      · simp [Memory.put, same] at h; simp [Facts.taken, same, fits.empty z h]
    case own =>
      intro z b h
      obtain ⟨other, h⟩ := values h (by simp)
      simp [Facts.taken, other, fits.own z b h]
    case look =>
      intro z b h
      obtain ⟨other, h⟩ := values h (by simp)
      simp [Facts.taken, fits.look z b h]
    case ref =>
      intro z b h
      obtain ⟨other, h⟩ := values h (by simp)
      rcases fits.ref z b h with lost | seen
      · left; simp [Facts.taken, lost]
      · cases mine : a.look z y with
        | true => left; simp [Facts.taken, mine]
        | false =>
          right
          exact onward seen mine (by intro w other looks; simp [Facts.taken, other, looks])
    case item =>
      intro z b h
      obtain ⟨other, h⟩ := values h (by simp)
      rcases fits.item z b h with lost | seen
      · left; simp [Facts.taken, lost]
      · cases mine : a.look z y with
        | true => left; simp [Facts.taken, mine]
        | false =>
          right; intro c mem
          exact onward (seen c mem) mine
            (by intro w other looks; simp [Facts.taken, other, looks])
    case alive => intro z b h; exact fits.alive z b (values h (by simp)).2
    case once =>
      intro z w b one two
      exact fits.once z w b (values one (by simp)).2 (values two (by simp)).2
    case fresh => exact fits.fresh
    case held =>
      intro b h
      rcases fits.held b h with waits | ⟨z, holds'⟩
      · exact .inr (.inl waits)
      · by_cases same : z = y
        · subst same; left; rw [← holds, holds']
        · right; right; exact ⟨z, by simpa [Memory.put, same] using holds'⟩
    case safe =>
      intro b ds waits
      obtain ⟨living, items, nobody⟩ := fits.safe b ds waits
      refine ⟨living, items, by rw [← holds]; exact nobody y, fun z h => ?_⟩
      exact nobody z (values h (by simp)).2
    case givenEmpty => intro h; exact absurd h full
    case givenOwn =>
      intro b h
      subst h
      refine ⟨rfl, fits.alive y b holds, fun z h => ?_⟩
      obtain ⟨other, h⟩ := values h (by simp)
      exact other (fits.once z y b h holds)
    case givenLook => intro b h; exact absurd h (notRef b)
    case givenRef => intro b h; exact absurd h (notRef b)
    case givenItem =>
      intro b h
      subst h
      rcases fits.item y b holds with lost | seen
      · simp [(usable_iff.mp usable).2] at lost
      · cases mine : a.look y y with
        | true => left; rfl
        | false => right; intro c mem; exact onward (seen c mem) mine (by intro _ _ h; exact h)
  rcases usable_sees fits usable with none | ⟨b, holds, _⟩ | ⟨b, _, _, look, _⟩
  · simpa [Memory.act, none] using store_fits (flying _ none (by simp) (by simp)) x
  · simpa [Memory.act, holds] using store_fits (flying _ holds (by simp) (by simp)) x
  · simp [owner] at look

theorem give_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n)
    (usable : a.usable x = true) (owner : a.ref x = false) :
    ∃ after, m.act (.give x) = some after ∧ Fits kept (a.put x { empty := true }) after := by
  rcases usable_sees fits usable with none | ⟨b, holds, _⟩ | ⟨b, _, _, look, _⟩
  · simpa [Memory.act, none] using store_fits fits.flying_empty x
  · simpa [Memory.act, holds] using store_fits fits.flying_empty x
  · simp [owner] at look

/-- An array of looks gets new items, and everything one gets to from them is owned by the
variables that `new` names. -/
theorem gain_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) {x : Fin n} {b : Nat}
    (holds : m.value x = .own b) (added : List Nat) (new : Fin n → Bool)
    (seen : ∀ c ∈ added, m.Seen new c) :
    Fits kept (a.gained x new) (m.gain b added) := by
  -- whoever does not look at `x` gets to the same blocks as before
  have onward : ∀ {look wider : Fin n → Bool} {c : Nat}, m.Seen look c → look x = false →
      (∀ z, look z = true → wider z = true) → (m.gain b added).Seen wider c := by
    intro look wider c sees nobody more d reach
    have old : Reach m.items c d := by
      refine Reach.same (fun e first => ?_) reach
      obtain ⟨y, looks, owner⟩ := sees e first
      have other : e ≠ b := by
        rintro rfl
        have := fits.once y x e owner holds
        subst this
        simp [looks] at nobody
      simp [Memory.gain, other]
    obtain ⟨y, looks, owner⟩ := sees d old
    exact ⟨y, more y looks, owner⟩
  constructor
  case reached => exact fits.reached
  case empty => exact fits.empty
  case own => exact fits.own
  case look => exact fits.look
  case ref =>
    intro z c h
    rcases fits.ref z c h with lost | sees
    · left; simp [Facts.gained, lost]
    · cases mine : a.look z x with
      | true => left; simp [Facts.gained, mine]
      | false =>
        right; exact onward sees mine (by intro w looks; simp [Facts.gained, looks])
  case item =>
    intro z c h
    rcases fits.item z c h with lost | sees
    · left; simp [Facts.gained, lost]
    · cases mine : a.look z x with
      | true => left; simp [Facts.gained, mine]
      | false =>
        have before : ∀ d ∈ m.items c, (m.gain b added).Seen ((a.gained x new).look z) d :=
          fun d mem => onward (sees d mem) mine (by intro w looks; simp [Facts.gained, looks])
        by_cases same : z = x
        · subst same
          have : b = c := by simpa [holds] using show m.value z = .own c from h
          subst this
          cases itself : new z with
          | true => left; simp [Facts.gained, itself]
          | false =>
            right
            intro d mem
            simp only [Memory.gain, ite_true, List.mem_append] at mem
            rcases mem with mem | mem
            · exact before d mem
            · exact onward (seen d mem) itself (by intro w looks; simp [Facts.gained, looks])
        · right
          intro d mem
          have other : c ≠ b := by rintro rfl; exact same (fits.once z x c h holds)
          simp only [Memory.gain, other, ite_false] at mem
          exact before d mem
  case alive => exact fits.alive
  case once => exact fits.once
  case fresh => exact fits.fresh
  case held => exact fits.held
  case safe =>
    intro c ds waits
    obtain ⟨living, items, nobody⟩ := fits.safe c ds waits
    have other : c ≠ b := by rintro rfl; exact nobody x holds
    exact ⟨living, by simp [Memory.gain, other, items], nobody⟩

theorem covers_gained (a : Facts n) (x : Fin n) (new : Fin n → Bool) :
    Covers a (a.gained x new) := by
  constructor <;> simp_all [Facts.gained]

theorem gather_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (list : a.usable x = true) (owner : a.ref x = false) (usable : a.usable y = true) :
    ∃ after, m.act (.gather x y) = some after ∧
      Fits kept (a.gained x (a.through y)) after := by
  have quiet := fits.covered (covers_gained a x (a.through y))
  rcases usable_sees fits list with none | ⟨b, holds, living, _⟩ | ⟨b, _, _, look, _⟩
  · exact ⟨m, by simp [Memory.act, none], quiet⟩
  · rcases usable_sees fits usable with none | ⟨c, item, there, seen, _⟩ |
      ⟨c, item, there, _, seen⟩
    · exact ⟨m, by simp [Memory.act, holds, living, none], quiet⟩
    · exact ⟨_, by simp [Memory.act, holds, living, item, there],
        gain_fits fits holds [c] _ (by simpa using seen)⟩
    · exact ⟨_, by simp [Memory.act, holds, living, item, there],
        gain_fits fits holds [c] _ (by simpa using seen_through seen)⟩
  · simp [owner] at look

theorem spread_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x y : Fin n)
    (list : a.usable x = true) (owner : a.ref x = false) (usable : a.usable y = true) :
    ∃ after, m.act (.spread x y) = some after ∧ Fits kept (a.gained x (a.look y)) after := by
  have quiet := fits.covered (covers_gained a x (a.look y))
  rcases usable_sees fits list with none | ⟨b, holds, living, _⟩ | ⟨b, _, _, look, _⟩
  · exact ⟨m, by simp [Memory.act, none], quiet⟩
  · rcases usable_sees fits usable with none | ⟨c, other, there, _, seen⟩ |
      ⟨c, other, there, _, seen⟩
    · exact ⟨m, by simp [Memory.act, holds, living, none], quiet⟩
    · exact ⟨_, by simp [Memory.act, holds, living, other, there],
        gain_fits fits holds _ _ seen⟩
    · exact ⟨_, by simp [Memory.act, holds, living, other, there],
        gain_fits fits holds _ _ fun d mem e reach => seen e (reach.first mem)⟩
  · simp [owner] at look

theorem read_fits {a : Facts n} {m : Memory n} (fits : Fits kept a m) (x : Fin n) (deep : Nat)
    (usable : a.usable x = true) : m.act (.read x deep) = some m := by
  rcases usable_sees fits usable with none | ⟨b, holds, _, seen, _⟩ | ⟨b, holds, _, _, seen⟩
  · simp [Memory.act, none]
  · simp [Memory.act, holds, seen_touch fits deep seen]
  · simp [Memory.act, holds, seen_touch fits deep seen]

/-- A simple statement that the check accepts makes no memory error. -/
theorem act_fits {a b : Facts n} {m : Memory n} (s : Act n) (fits : Fits kept a m)
    (accepted : a.act s = some b) : ∃ after, m.act s = some after ∧ Fits kept b after := by
  cases s <;> simp only [Facts.act] at accepted
  case make x =>
    simp only [Option.some.injEq] at accepted
    subst accepted
    exact make_fits fits x
  case clear x =>
    simp only [Option.some.injEq] at accepted
    subst accepted
    exact store_fits (fits.flying (by simp) (by simp) (by simp)) x
  all_goals
    split at accepted <;> simp at accepted
    subst accepted
    rename_i allowed
    try simp only [Bool.and_eq_true, Bool.not_eq_true'] at allowed
  case move x y => exact move_fits fits x y allowed.1.1 allowed.1.2
  case look x y => exact look_fits fits x y allowed
  case read x deep => exact ⟨m, read_fits fits x deep allowed, fits⟩
  case give x => exact give_fits fits x allowed.1 allowed.2
  case gather x y => exact gather_fits fits x y allowed.1.1 allowed.1.2 allowed.2
  case spread x y => exact spread_fits fits x y allowed.1.1 allowed.1.2 allowed.2
  case pick x y place => exact pick_fits fits x y place allowed

end Tz
