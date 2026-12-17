import Tz.Steps

/-!
A call. The called function sees the constants of the module and has variables of its own;
the variables of the caller wait. After the call the facts of the caller are true again, with
one difference: who looked at a constant that the function may have changed is lost.
-/

namespace Tz

variable {kept : Nat → Prop}

theorem store_value {m after : Memory n} {x : Fin n} {v : Value}
    (stores : m.store x v = some after) (z : Fin n) :
    after.value z = if z = x then v else m.value z := by
  simp only [Memory.store, Option.map_eq_some_iff] at stores
  obtain ⟨freed, frees, rfl⟩ := stores
  have same : freed.value = m.value := by
    simp only [Memory.drop, Memory.free] at frees
    split at frees
    · split at frees <;> simp at frees
      rw [← frees]
    · simp at frees; rw [← frees]
  simp [Memory.put, same]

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

/-- What a run of the body of `f` does to the constants: each one is as it was, or it holds a
new value and `f` says that it changes it. -/
def Near (code : Code n) (f : Nat) (before after : Memory n) : Prop :=
  ∀ x, code.isShared x = true →
    after.value x = before.value x ∨ (code.changes f x = true ∧ ∃ b, after.value x = .own b)

theorem Near.refl {code : Code n} {f : Nat} {m : Memory n} : Near code f m m :=
  fun _ _ => .inl rfl

theorem Near.trans {code : Code n} {f : Nat} {a b c : Memory n} (first : Near code f a b)
    (second : Near code f b c) : Near code f a c := by
  intro x shared
  rcases second x shared with same | new
  · rw [same]; exact first x shared
  · exact .inr new

def Outcome.Near (code : Code n) (f : Nat) (before : Memory n) : Outcome n → Prop
  | .done _ after _ => Tz.Near code f before after
  | _ => True

theorem act_near {code : Code n} {f : Nat} {a : Act n} {m after : Memory n}
    (keeping : keeps code f (.act a) = true) (acts : m.act a = some after) :
    Near code f m after := by
  intro z shared
  cases a with
  | make x =>
    have := store_value acts z
    simp only [keeps, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at keeping
    by_cases same : z = x
    · subst same; simp_all
    · simp_all [Memory.allocate]
  | move x y =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    simp only [Memory.act] at acts
    split at acts
    · have := store_value acts z
      have notX : z ≠ x := by rintro rfl; simp_all
      have notY : z ≠ y := by rintro rfl; simp_all
      simp_all [Memory.put]
    · simp at acts
  | look x y =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    have notX : z ≠ x := by rintro rfl; simp_all
    simp only [Memory.act] at acts
    split at acts
    · simp at acts
    all_goals
      split at acts
      · have := store_value acts z; simp_all
      · simp at acts
  | read x =>
    simp only [Memory.act] at acts
    split at acts
    · simp at acts
    all_goals
      split at acts <;> simp at acts
      subst acts; exact .inl rfl
  | give x =>
    simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
    have notX : z ≠ x := by rintro rfl; simp_all
    simp only [Memory.act] at acts
    split at acts
    · have := store_value acts z; simp_all
    · simp at acts

theorem call_near {code : Code n} {f g : Nat} {m after closed : Memory n}
    (keeping : keeps code f (.call g) = true) (inner : Near code g (m.entered code) after)
    (closes : after.close code.locals = some closed) :
    Near code f m (closed.returned code m) := by
  intro x shared
  have same := close_value closes x
  have near := inner x shared
  simp only [keeps, passes, List.all_eq_true, List.mem_finRange, forall_const, Bool.or_eq_true,
    Bool.not_eq_true'] at keeping
  have named := keeping x
  simp_all [Memory.returned, Memory.entered, Code.locals]
  grind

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
def Code.waiting (code : Code n) (kept : Nat → Prop) (m : Memory n) (b : Nat) : Prop :=
  kept b ∨ ∃ x, code.isShared x = false ∧ m.value x = .own b

/-- The facts a body starts with are true when it is called. -/
theorem entered_fits {code : Code n} {f : Nat} {a : Facts n} {m : Memory n}
    (fits : Fits kept a m) (ready : a.ready code f = true) :
    Fits (code.waiting kept m) (.entry code f) (m.entered code) := by
  simp only [Facts.ready, List.all_eq_true, List.mem_finRange, forall_const, Bool.or_eq_true,
    Bool.not_eq_true', Bool.and_eq_true, Facts.usable] at ready
  obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe⟩ := fits
  constructor <;> simp only [Memory.entered, Facts.entry, Code.waiting]
  case ref =>
    intro x b look
    cases shared : code.isShared x with
    | false => simp [shared] at look
    | true =>
      simp only [shared, ite_true] at look
      cases used : code.uses f x with
      | false => left; simp
      | true =>
        right
        have known := ready x
        simp only [shared, used, Bool.and_self, Bool.true_eq_false, false_or] at known
        obtain ⟨⟨⟨_, kept⟩, _⟩, targets⟩ := known
        rcases ref x b look with lost | ⟨y, looking, owner⟩
        · simp_all
        · have := targets y
          simp only [looking, Bool.true_eq_false, false_or] at this
          exact ⟨y, by simp [this.2], by simp [this.1, owner]⟩
  all_goals grind

/-- The body of a function that `keeps` its word changes only the constants it names. -/
theorem run_near {code : Code n} (words : ∀ g, keeps code g (code.body g) = true) :
    ∀ (steps f : Nat) (s : Stmt n) (m : Memory n) (answers : List Bool),
      keeps code f s = true → (run code steps s m answers).Near code f m := by
  intro steps
  induction steps with
  | zero => intro f s m answers _; simp [run, Outcome.Near]
  | succ steps again =>
    intro f s m answers keeping
    cases s with
    | skip => exact Near.refl
    | stop => exact Near.refl
    | again => exact Near.refl
    | act a =>
      simp only [run]
      cases acts : m.act a with
      | none => simp [Outcome.Near]
      | some after =>
        have first := act_near keeping acts
        simp only
        cases runs : m.after code a with
        | none => exact first
        | some g =>
          have second := again f (.call g) after answers (after_keeps keeping runs)
          simp only
          cases ran : run code steps (.call g) after answers with
          | error => simp [Outcome.Near]
          | unfinished => simp [Outcome.Near]
          | done exit last left =>
            rw [ran] at second
            exact first.trans second
    | seq s t =>
      simp only [keeps, Bool.and_eq_true] at keeping
      have first := again f s m answers keeping.1
      simp only [run]
      cases ran : run code steps s m answers with
      | error => simp [Outcome.Near]
      | unfinished => simp [Outcome.Near]
      | done exit after rest =>
        rw [ran] at first
        cases exit with
        | normal =>
          have second := again f t after rest keeping.2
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
      | true :: rest => simpa only [run] using again f s m rest keeping.1
      | false :: rest => simpa only [run] using again f t m rest keeping.2
    | scope x s =>
      simp only [keeps, Bool.and_eq_true, Bool.not_eq_true'] at keeping
      have outside : ∀ {a b : Memory n}, a.store x .empty = some b → Near code f a b := by
        intro a b stores z shared
        have := store_value stores z
        have notX : z ≠ x := by rintro rfl; simp_all
        simp_all
      simp only [run]
      cases opens : m.store x .empty with
      | none => simp [Outcome.Near]
      | some opened =>
        have inner := again f s opened answers keeping.2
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
            have sofar := ((outside opens).trans inner).trans (outside closes)
            simp only
            cases runs : after.disposed code x with
            | none => exact sofar
            | some g =>
              have second := again f (.call g) closed rest (freeing_keeps keeping.1.2 runs)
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
      have first := again f body m answers keeping.1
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
          have second := again f step after rest keeping.2
          cases ranTwo : run code steps step after rest with
          | error => simp [Outcome.Near]
          | unfinished => simp [Outcome.Near]
          | done exit last left =>
            rw [ranTwo] at second
            have sofar : Near code f m last := Near.trans first second
            have more : (run code steps (.loop body step) last left).Near code f m := by
              have next := again f (.loop body step) last left whole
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
      have inner := again g (code.body g) (m.entered code) answers (words g)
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
          exact call_near keeping inner closes

/-- The facts of the caller are true after the call, when those of the called function are. -/
theorem returned_fits {code : Code n} {f : Nat} {a inside : Facts n}
    {m after closed : Memory n} (fits : Fits kept a m)
    (near : Near code f (m.entered code) after) (closes : after.close code.locals = some closed)
    (closedFits : Fits (code.waiting kept m) inside closed) :
    Fits kept (a.called code f) (closed.returned code m) := by
  have values : ∀ x, code.isShared x = true → closed.value x = after.value x := by
    intro x shared
    have := close_value closes x
    simp_all [Code.locals]
  have freed : ∀ x, code.isShared x = false → closed.value x = .empty := by
    intro x shared
    have := close_value closes x
    simp_all [Code.locals]
  have constants : ∀ x, code.isShared x = true → closed.value x = m.value x ∨
      (code.changes f x = true ∧ ∃ b, closed.value x = .own b) := by
    intro x shared
    have := near x shared
    simp_all [Memory.entered]
  obtain ⟨reached, empty, own, ref, alive, once, fresh, held, safe⟩ := fits
  obtain ⟨_, _, _, _, alive', once', fresh', held', safe'⟩ := closedFits
  simp only [Code.waiting] at held' safe'
  constructor
  case ref =>
    intro x b look
    simp only [Memory.returned] at look ⊢
    have before : m.value x = .ref b := by
      cases shared : code.isShared x with
      | true =>
        rcases constants x shared with same | ⟨_, c, new⟩
        · simp_all
        · simp_all
      | false => simp_all
    rcases ref x b before with lost | ⟨y, looking, owner⟩
    · left; simp [Facts.called, lost]
    · cases shared : code.isShared y with
      | false => right; exact ⟨y, looking, by simp [shared, owner]⟩
      | true =>
        rcases constants y shared with same | ⟨changed, _⟩
        · right; exact ⟨y, looking, by simp [shared, same, owner]⟩
        · left
          simp only [Facts.called, Bool.or_eq_true, List.any_eq_true, List.mem_finRange,
            true_and, Bool.and_eq_true]
          exact .inr ⟨y, ⟨shared, changed⟩, looking⟩
  all_goals simp only [Memory.returned, Facts.called]
  all_goals grind

end Tz
