import Tz.Ledger.Shares

/-!
The check of `Shares`, function by function.

`Shares` proves its claim for a whole run of a program: its check knows every holder and
every look that lives at each event. A compiler does not see a whole run. It checks one
function at a time, and of a function that is called it knows the signature only. This
file proves that so much is enough.

A run is written as code with calls in it: an event, or a call with what is passed to the
callee, what the callee is told of it, and the events of the callee. The check of a
function (`passes`) knows the holders and the looks of this function alone. Of its callers
it knows three things: the names they use, the holders and looks they passed and want back
as they were, and the classes whose soft blocks the function has said it may change.

The rules for a call:

* a holder is given, or lent, only while no look of the caller goes under it, and each
  holder is passed once;
* what the callee is told of a holder or a look says no more than the caller knows;
* the callee has said which classes of soft blocks it may change: the caller has said so
  of the same classes, and no look the caller keeps for itself passes a soft block of one
  of them;
* the callee gives the lent holders and the passed looks back as they came: it does not
  let them go, close them, or tell more or less of them; at its end it holds the lent
  holders and the ones it gives back, and the only looks of its own that are left are the
  ones it gives back;
* a look that is given back goes under a holder that was lent, or under the holder a
  passed look goes under, and the caller is told no less of the classes it passes than
  the callee knows.

After the call the caller goes on from the signature alone: the given holders are gone,
the holders and looks given back live, with what the signature says of them.

The claim (`framed_is_safe`): when the code passes this check, function by function, the
events of the whole run pass the check of `Shares`, so no block is touched after it was
freed and none is freed twice.
-/

namespace Tz.Ledger.Shares

open Tz.Ledger.Insides (gone)

variable {τ : Type} [DecidableEq τ]

/-- What a function is told of a look that is passed to it: the classes of the soft blocks
the look may pass, whether it may pass any class, and what the block it leads to is. -/
structure View where
  wide : Bool
  deps : List Nat
  kind : Kind
  deriving Repr

/-- A call, as the signature of the callee writes it: the names are those of the caller. -/
structure Call (τ : Type) where
  /-- The holders given to the callee, with what the callee is told of each. -/
  own : List (τ × Kind)
  /-- The holders lent to the callee: they come back as they were. -/
  lend : List (τ × Kind)
  /-- The looks passed to the callee. -/
  see : List (τ × View)
  /-- The holders the callee gives back, with what the caller is told of each. -/
  back : List (τ × Kind)
  /-- The looks the callee gives back: what the caller is told of each, and the lent holder
  or the passed look it goes under. -/
  peek : List (τ × View × τ)
  /-- The classes whose soft blocks the callee may change. -/
  may : List Nat

/-- A run with its calls: an event of the function itself, or a call with the run of the
callee, and what follows. -/
inductive Code (τ : Type) where
  | done
  | does (event : Event τ) (next : Code τ)
  | call (c : Call τ) (body next : Code τ)

/-- The events of the whole run, one after another: the calls are opened. -/
def Code.flat : Code τ → List (Event τ)
  | .done => []
  | .does event next => event :: next.flat
  | .call _ body next => body.flat ++ next.flat

/-- What a function knows of its callers. -/
structure Frame (τ : Type) where
  /-- The holders of the callers: names the function does not take. -/
  away : List τ
  /-- The looks of the callers. -/
  afar : List τ
  /-- The holders lent to the function. -/
  lent : List τ
  /-- The looks passed to the function. -/
  shown : List τ
  /-- The classes whose soft blocks the function may change. -/
  may : List Nat

/-- The function the program starts with: it has no callers. -/
def Frame.top (may : List Nat) : Frame τ := ⟨[], [], [], [], may⟩

/-- A soft block is changed only when the function has said it changes that class. -/
def Frame.changes (f : Frame τ) (k : Known τ) (r : Ref τ) : Bool :=
  match k.kindOf r with
  | some (.known g) => if g.state = .soft then f.may.contains g.cls else true
  | _ => true

/-- What a function may not do because of its callers: take a name they use, let go of
what was lent to it or tell something else of it, close a look that was passed to it, and
change a soft block of a class it has not named. -/
def Frame.lets (f : Frame τ) (k : Known τ) : Event τ → Bool
  | .make t _ kids => !f.away.contains t && kids.all fun c => !f.lent.contains c
  | .share t _ => !f.away.contains t
  | .use _ => true
  | .drop t => !f.lent.contains t
  | .look v _ _ _ => !f.afar.contains v
  | .close v => !f.shown.contains v
  | .put r c => !f.lent.contains c && f.changes k r
  | .take t r _ _ => !f.away.contains t && f.changes k r
  | .freeze t => !f.lent.contains t
  | .forget (.held t) => !f.lent.contains t
  | .forget (.seen v) => !f.shown.contains v
  | .narrow (.held t) _ => !f.lent.contains t
  | .narrow (.seen v) _ => !f.shown.contains v

/-- What is told says no more than what is known: nothing, the same, or only that many may
hold the block when it is known to be one that is not sole. -/
def Kind.covers : Kind → Kind → Bool
  | .unknown, _ => true
  | .many, .many => true
  | .many, .known g => decide (g.state ≠ .sole)
  | .known a, .known b => decide (a = b)
  | _, _ => false

/-- What the list says of the name: the first pair with it. -/
def found {α : Type} : List (τ × α) → τ → Option α
  | [], _ => none
  | (t, a) :: rest, x => if x = t then some a else found rest x

namespace Call

/-- The holders given. -/
def owned (c : Call τ) : List τ := c.own.map (·.1)

/-- The holders lent. -/
def lended (c : Call τ) : List τ := c.lend.map (·.1)

/-- The holders passed: given or lent. -/
def passed (c : Call τ) : List τ := (c.own ++ c.lend).map (·.1)

/-- The looks passed. -/
def seen (c : Call τ) : List τ := c.see.map (·.1)

/-- The holders given back. -/
def given (c : Call τ) : List τ := c.back.map (·.1)

/-- The looks given back. -/
def peeked (c : Call τ) : List τ := c.peek.map (·.1)

/-- The holder a look that is given back goes under: the lent holder that is named, or the
holder the named look goes under. -/
def under (c : Call τ) (k : Known τ) (source : τ) : τ :=
  if c.lended.contains source then source else (k.look source).root

/-- The caller may make the call. -/
def fine (c : Call τ) (f : Frame τ) (k : Known τ) : Bool :=
  decide c.passed.Nodup && decide c.seen.Nodup &&
    c.passed.all (fun t => k.live.contains t && !k.rooted t) &&
    c.owned.all (fun t => !f.lent.contains t) &&
    (c.own ++ c.lend).all (fun p => p.2.covers (k.kind p.1)) &&
    c.see.all (fun p =>
      k.looks.contains p.1 && p.2.kind.covers (k.look p.1).kind &&
        (p.2.wide || (!(k.look p.1).wide && (k.look p.1).deps.all p.2.deps.contains))) &&
    c.may.all f.may.contains &&
    k.looks.all (fun v =>
      c.seen.contains v ||
        c.may.all fun cls => !((k.look v).wide || (k.look v).deps.contains cls))

/-- What the callee knows when it starts: the holders and the looks that were passed, and
of each what its signature says. Where a look is rooted is no part of a signature: a
look that is passed goes under a holder of the callers, and no rule of the callee asks
which one. -/
def inside (c : Call τ) (k : Known τ) : Known τ :=
  { live := c.passed
    kind := fun t => (found (c.own ++ c.lend) t).getD (k.kind t)
    looks := c.seen
    look := fun v =>
      match found c.see v with
      | some told =>
        { root := (k.look v).root, deps := told.deps, wide := told.wide,
          inner := (k.look v).inner, kind := told.kind }
      | none => k.look v }

/-- What the callee knows of its callers. -/
def frame (c : Call τ) (f : Frame τ) (k : Known τ) : Frame τ :=
  { away := f.away ++ k.live.filter fun t => !c.passed.contains t
    afar := f.afar ++ k.looks.filter fun v => !c.seen.contains v
    lent := c.lended
    shown := c.seen
    may := c.may }

/-- The callee ends as its signature says: it holds the lent holders and the ones it gives
back, each once; its looks are the ones that were passed and the ones it gives back; what
the caller is told of a holder given back says no more than the callee knows; and a look
given back goes under what the signature names, and passes no class the caller is not
told of. -/
def ends (c : Call τ) (k out : Known τ) : Bool :=
  decide (c.lended ++ c.given).Nodup && out.live.all (c.lended ++ c.given).contains &&
    (c.lended ++ c.given).all out.live.contains &&
    decide (c.seen ++ c.peeked).Nodup && out.looks.all (c.seen ++ c.peeked).contains &&
    (c.back.all fun p => p.2.covers (out.kind p.1)) &&
    c.peek.all fun p =>
      out.looks.contains p.1 && decide ((out.look p.1).root = c.under k p.2.2) &&
        p.2.1.kind.covers (out.look p.1).kind &&
        (p.2.1.wide || (!(out.look p.1).wide && (out.look p.1).deps.all p.2.1.deps.contains))

/-- What the caller knows after the call: the given holders are gone, the holders and the
looks given back live, with what the signature says of them. A look given back is taken
for one that passes blocks. -/
def after (c : Call τ) (k : Known τ) : Known τ :=
  { live := c.given ++ k.live.filter fun t => !c.owned.contains t
    kind := fun t => (found c.back t).getD (k.kind t)
    looks := c.peeked ++ k.looks
    look := fun v =>
      match found c.peek v with
      | some (told, source) =>
        { root := c.under k source, deps := told.deps, wide := told.wide, inner := true,
          kind := told.kind }
      | none => k.look v }

end Call

/-- The check of one function, with its calls: each callee is checked the same way, from
what its signature says, and the caller goes on from the signature. `none`: refused. -/
def passes (f : Frame τ) (k : Known τ) : Code τ → Option (Known τ)
  | .done => some k
  | .does event next =>
    if f.lets k event then
      match allowed k event with
      | some after => passes f after next
      | none => none
    else none
  | .call c body next =>
    if c.fine f k then
      match passes (c.frame f k) (c.inside k) body with
      | some out => if c.ends k out then passes f (c.after k) next else none
      | none => none
    else none

/-! What a function knows, against what the check of the whole run knows. -/

/-- What the function is told of a block says no more than what the whole check knows:
nothing, the same, or only that many may hold a block that is known and is not sole. -/
def Tells (real told : Kind) : Prop :=
  told = .unknown ∨ real = told ∨ (told = .many ∧ ∃ g, real = .known g ∧ g.state ≠ .sole)

theorem Tells.same (kd : Kind) : Tells kd kd := .inr (.inl rfl)

theorem Tells.known {real : Kind} {g : Tag} (tells : Tells real (.known g)) :
    real = .known g := by
  rcases tells with no | same | ⟨no, _⟩
  · cases no
  · exact same
  · cases no

/-- What a signature tells of a block the caller passes is no more than the whole check
knows of it. -/
theorem covers_tells {real known told : Kind} (tells : Tells real known)
    (covers : told.covers known = true) : Tells real told := by
  cases told with
  | unknown => exact .inl rfl
  | many =>
    cases known with
    | unknown => simp [Kind.covers] at covers
    | many => exact tells
    | known g =>
      exact .inr (.inr ⟨rfl, g, tells.known, by simpa [Kind.covers] using covers⟩)
  | known a =>
    cases known with
    | unknown => simp [Kind.covers] at covers
    | many => simp [Kind.covers] at covers
    | known b =>
      have same : a = b := by simpa [Kind.covers] using covers
      subst same
      exact tells

/-- The look as the function knows it says no less than the look as the whole check knows
it: the same holder above it, no fewer classes on its way, and no more of the block it
leads to. -/
structure Wider (real told : Look τ) : Prop where
  root : real.root = told.root
  inner : real.inner = true → told.inner = true
  kind : Tells real.kind told.kind
  wide : real.wide = true → told.wide = true
  deps : told.wide = true ∨ ∀ c ∈ real.deps, c ∈ told.deps

omit [DecidableEq τ] in
/-- One part deeper the look of the function still says no less. -/
theorem Wider.deeper {real told : Look τ} (wider : Wider real told) (kd : Kind) :
    Wider (real.deeper kd) (told.deeper kd) := by
  rcases wider.kind with no | same | ⟨many, g, is, _⟩
  · exact
      { root := wider.root, inner := fun _ => rfl, kind := Tells.same kd
        wide := by intro _; simp [Look.deeper, no]
        deps := .inl (by simp [Look.deeper, no]) }
  · cases told_is : told.kind with
    | unknown =>
      exact
        { root := wider.root, inner := fun _ => rfl, kind := Tells.same kd
          wide := by intro _; simp [Look.deeper, told_is]
          deps := .inl (by simp [Look.deeper, told_is]) }
    | many =>
      exact
        { root := wider.root, inner := fun _ => rfl, kind := Tells.same kd
          wide := by intro _; simp [Look.deeper, told_is]
          deps := .inl (by simp [Look.deeper, told_is]) }
    | known tag =>
      have real_is : real.kind = .known tag := same.trans told_is
      exact
        { root := wider.root, inner := fun _ => rfl, kind := Tells.same kd
          wide := by
            intro wide
            simp only [Look.deeper, real_is] at wide
            simp only [Look.deeper, told_is]
            exact wider.wide wide
          deps := by
            rcases wider.deps with wide | inside
            · left
              simp only [Look.deeper, told_is]
              exact wide
            · right
              intro c among
              simp only [Look.deeper, real_is] at among
              simp only [Look.deeper, told_is]
              by_cases soft : tag.state = .soft
              · simp only [soft, ite_true, List.mem_cons] at among ⊢
                rcases among with first | later
                · exact .inl first
                · exact .inr (inside c later)
              · simp only [soft, ite_false] at among ⊢
                exact inside c among }
  · exact
      { root := wider.root, inner := fun _ => rfl, kind := Tells.same kd
        wide := by intro _; simp [Look.deeper, many]
        deps := .inl (by simp [Look.deeper, many]) }

/-- What the function knows fits what the check of the whole run knows: the holders and
looks of the whole run are those of the function and those of its callers, each once; of
its own the function knows no more than the whole check; the looks of the callers go under
holders of the callers and pass no soft block of a class the function may change; and what
was lent and passed to the function is still there. -/
structure Fills (f : Frame τ) (k K : Known τ) : Prop where
  live : ∀ t, t ∈ K.live ↔ t ∈ k.live ∨ t ∈ f.away
  looks : ∀ v, v ∈ K.looks ↔ v ∈ k.looks ∨ v ∈ f.afar
  apart : ∀ t ∈ k.live, t ∉ f.away
  aside : ∀ v ∈ k.looks, v ∉ f.afar
  whole : K.live.Nodup
  single : k.live.Nodup
  clear : K.looks.Nodup
  plain : k.looks.Nodup
  kinds : ∀ t ∈ k.live, Tells (K.kind t) (k.kind t)
  views : ∀ v ∈ k.looks, Wider (K.look v) (k.look v)
  based : ∀ v ∈ K.looks, (K.look v).root ∈ K.live
  roots : ∀ v ∈ f.afar, (K.look v).root ∈ f.away
  calm : ∀ v ∈ f.afar, ∀ c ∈ f.may, (K.look v).wide = false ∧ c ∉ (K.look v).deps
  held : ∀ t ∈ f.lent, t ∈ k.live
  seen : ∀ v ∈ f.shown, v ∈ k.looks

/-- What the events of a function leave as it was: what the whole check knows of the
holders and the looks of the callers, and of those lent and passed to the function. -/
structure Stays (f : Frame τ) (K after : Known τ) : Prop where
  kinds : ∀ t, t ∈ f.away ∨ t ∈ f.lent → after.kind t = K.kind t
  looks : ∀ v, v ∈ f.afar ∨ v ∈ f.shown → after.look v = K.look v

omit [DecidableEq τ] in
theorem Stays.same (f : Frame τ) (K : Known τ) : Stays f K K :=
  ⟨fun _ _ => rfl, fun _ _ => rfl⟩

omit [DecidableEq τ] in
theorem Stays.then {f : Frame τ} {K mid after : Known τ} (first : Stays f K mid)
    (second : Stays f mid after) : Stays f K after :=
  ⟨fun t among => (second.kinds t among).trans (first.kinds t among),
    fun v among => (second.looks v among).trans (first.looks v among)⟩

/-- A reference the function may use is one the whole check lets use, and the function
knows no more of its block. -/
theorem Fills.kindOf {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {r : Ref τ}
    {kd : Kind} (told : k.kindOf r = some kd) :
    ∃ real, K.kindOf r = some real ∧ Tells real kd := by
  cases r with
  | held t =>
    simp only [Known.kindOf] at told
    by_cases among : k.live.contains t = true
    · simp only [among, ite_true, Option.some.injEq] at told
      have inside : t ∈ k.live := by simpa using among
      have outside : t ∈ K.live := (fills.live t).mpr (.inl inside)
      refine ⟨K.kind t, by simp [Known.kindOf, outside], ?_⟩
      rw [← told]
      exact fills.kinds t inside
    · simp at told among
      exact absurd told.1 among
  | seen v =>
    simp only [Known.kindOf] at told
    by_cases among : k.looks.contains v = true
    · simp only [among, ite_true, Option.some.injEq] at told
      have inside : v ∈ k.looks := by simpa using among
      have outside : v ∈ K.looks := (fills.looks v).mpr (.inl inside)
      refine ⟨(K.look v).kind, by simp [Known.kindOf, outside], ?_⟩
      rw [← told]
      exact (fills.views v inside).kind
    · simp at told among
      exact absurd told.1 among

/-- No look of the function goes under the holder: no look of the whole run does. -/
theorem Fills.rooted {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {t : τ}
    (among : t ∈ k.live) (free : k.rooted t = false) : K.rooted t = false := by
  unfold Known.rooted
  apply List.any_eq_false.mpr
  intro v inside
  simp only [decide_eq_true_eq]
  intro under
  rcases (fills.looks v).mp inside with own | callers
  · have same := (fills.views v own).root
    exact not_rooted free own (same.symm.trans under)
  · have outer := fills.roots v callers
    rw [under] at outer
    exact fills.apart t among outer

/-- The way to the block of a reference, as the function and as the whole check know it. -/
theorem Fills.path {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {r : Ref τ}
    {kd : Kind} (told : k.kindOf r = some kd) : Wider (K.path r) (k.path r) := by
  cases r with
  | held t =>
    simp only [Known.kindOf] at told
    by_cases among : k.live.contains t = true
    · have inside : t ∈ k.live := by simpa using among
      exact
        { root := rfl, inner := fun inner => inner, kind := fills.kinds t inside
          wide := fun wide => wide, deps := .inr (fun _ among => among) }
    · simp at told among
      exact absurd told.1 among
  | seen v =>
    simp only [Known.kindOf] at told
    by_cases among : k.looks.contains v = true
    · have inside : v ∈ k.looks := by simpa using among
      exact fills.views v inside
    · simp at told among
      exact absurd told.1 among

/-- The function may change the block, and it has named the class: the whole check lets
the block be changed. -/
theorem Fills.changeable {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {r : Ref τ}
    (may : k.changeable r = true) (named : f.changes k r = true) : K.changeable r = true := by
  obtain ⟨g, told, either⟩ := changeable_cases may
  obtain ⟨real, knows, tells⟩ := fills.kindOf told
  have same := tells.known
  subst same
  unfold Known.changeable
  simp only [knows]
  rcases either with ⟨soft, free⟩ | ⟨sole, s, is, free⟩
  · simp only [soft]
    have listed : g.cls ∈ f.may := by
      simpa [Frame.changes, told, soft] using named
    have quiet : K.watched g.cls = false := by
      unfold Known.watched
      apply List.any_eq_false.mpr
      intro v inside
      rcases (fills.looks v).mp inside with own | callers
      · have none := not_watched free own
        have wider := fills.views v own
        have narrow : (K.look v).wide = false := by
          cases wide : (K.look v).wide with
          | false => rfl
          | true =>
            have also := wider.wide wide
            rw [none.1] at also
            exact absurd also (by simp)
        have off : g.cls ∉ (K.look v).deps := by
          intro dep
          rcases wider.deps with wide | inside_deps
          · rw [none.1] at wide
            exact absurd wide (by simp)
          · exact none.2 (inside_deps _ dep)
        simp [narrow, off]
      · have still := fills.calm v callers g.cls listed
        simp [still.1, still.2]
    simp [quiet]
  · subst is
    simp only [sole]
    have lives : s ∈ k.live := by
      simp only [Known.kindOf] at told
      by_cases inside : k.live.contains s = true
      · simpa using inside
      · simp at told inside
        exact absurd told.1 inside
    have loose : K.gripped s = false := by
      unfold Known.gripped
      apply List.any_eq_false.mpr
      intro v inside
      rcases (fills.looks v).mp inside with own | callers
      · have wider := fills.views v own
        by_cases under : (K.look v).root = s
        · have flat := not_gripped free own (wider.root.symm.trans under)
          have shallow : (K.look v).inner = false := by
            cases deep : (K.look v).inner with
            | false => rfl
            | true =>
              have also := wider.inner deep
              rw [flat] at also
              exact absurd also (by simp)
          simp [shallow]
        · simp [under]
      · have outer := fills.roots v callers
        have other : (K.look v).root ≠ s := by
          intro under
          rw [under] at outer
          exact fills.apart s lives outer
        simp [other]
    simp [loose]

/-! What an event does to what the function knows and to what the whole check knows. -/

/-- A new holder, of which the function is told no more than the whole check knows. -/
theorem Fills.born {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {t : τ}
    (fresh : t ∉ k.live) (free : t ∉ f.away) {real told : Kind} (tells : Tells real told) :
    Fills f { k with live := t :: k.live, kind := fun x => if x = t then told else k.kind x }
        { K with live := t :: K.live, kind := fun x => if x = t then real else K.kind x } ∧
      Stays f K
        { K with live := t :: K.live, kind := fun x => if x = t then real else K.kind x } := by
  have new : t ∉ K.live := fun among => ((fills.live t).mp among).elim fresh free
  refine ⟨?_, ?_⟩
  · exact
      { live := by
          intro x
          simp only [List.mem_cons, fills.live x]
          exact or_assoc.symm
        looks := fills.looks
        apart := by
          intro x among
          rcases List.mem_cons.mp among with first | later
          · rw [first]
            exact free
          · exact fills.apart x later
        aside := fills.aside
        whole := List.nodup_cons.mpr ⟨new, fills.whole⟩
        single := List.nodup_cons.mpr ⟨fresh, fills.single⟩
        clear := fills.clear
        plain := fills.plain
        kinds := by
          intro x among
          by_cases here : x = t
          · simpa [here] using tells
          · have inside : x ∈ k.live := by
              rcases List.mem_cons.mp among with first | later
              · exact absurd first here
              · exact later
            simpa [here] using fills.kinds x inside
        views := fills.views
        based := fun v among => List.mem_cons_of_mem _ (fills.based v among)
        roots := fills.roots
        calm := fills.calm
        held := fun x among => List.mem_cons_of_mem _ (fills.held x among)
        seen := fills.seen }
  · refine ⟨?_, fun _ _ => rfl⟩
    intro x among
    have other : x ≠ t := by
      intro same
      rcases among with callers | lent
      · exact free (same ▸ callers)
      · exact fresh (same ▸ fills.held x lent)
    simp [other]

/-- A holder of the function is no more: it was let go, or it moved into a block. -/
theorem Fills.left {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {c : τ}
    (among : c ∈ k.live) (free : k.rooted c = false) (kept : c ∉ f.lent) :
    c ∈ K.live ∧ K.rooted c = false ∧
      Fills f { k with live := k.live.erase c } { K with live := K.live.erase c } ∧
      Stays f K { K with live := K.live.erase c } := by
  have outside : c ∈ K.live := (fills.live c).mpr (.inl among)
  have loose := fills.rooted among free
  refine ⟨outside, loose, ?_, ⟨fun _ _ => rfl, fun _ _ => rfl⟩⟩
  exact
    { live := by
        intro x
        rw [fills.whole.mem_erase_iff, fills.single.mem_erase_iff, fills.live x]
        constructor
        · rintro ⟨other, own | callers⟩
          · exact .inl ⟨other, own⟩
          · exact .inr callers
        · rintro (⟨other, own⟩ | callers)
          · exact ⟨other, .inl own⟩
          · exact ⟨fun same => fills.apart c among (same ▸ callers), .inr callers⟩
      looks := fills.looks
      apart := fun x inside => fills.apart x (List.mem_of_mem_erase inside)
      aside := fills.aside
      whole := fills.whole.erase c
      single := fills.single.erase c
      clear := fills.clear
      plain := fills.plain
      kinds := fun x inside => fills.kinds x (List.mem_of_mem_erase inside)
      views := fills.views
      based := by
        intro v inside
        have under : (K.look v).root ≠ c := by
          intro same
          have none := List.any_eq_false.mp loose v inside
          simp [same] at none
        exact (fills.whole.mem_erase_iff).mpr ⟨under, fills.based v inside⟩
      roots := fills.roots
      calm := fills.calm
      held := by
        intro x lent
        have other : x ≠ c := fun same => kept (same ▸ lent)
        exact (fills.single.mem_erase_iff).mpr ⟨other, fills.held x lent⟩
      seen := fills.seen }

/-- Something else is told of a holder of the function that was not lent to it. -/
theorem Fills.retold {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {t : τ}
    (among : t ∈ k.live) (kept : t ∉ f.lent) {real told : Kind} (tells : Tells real told) :
    Fills f { k with kind := fun x => if x = t then told else k.kind x }
        { K with kind := fun x => if x = t then real else K.kind x } ∧
      Stays f K { K with kind := fun x => if x = t then real else K.kind x } := by
  refine ⟨?_, ?_⟩
  · exact
      { live := fills.live, looks := fills.looks, apart := fills.apart, aside := fills.aside
        whole := fills.whole, single := fills.single, clear := fills.clear
        plain := fills.plain
        kinds := by
          intro x inside
          by_cases here : x = t
          · simpa [here] using tells
          · simpa [here] using fills.kinds x inside
        views := fills.views, based := fills.based, roots := fills.roots, calm := fills.calm
        held := fills.held, seen := fills.seen }
  · refine ⟨?_, fun _ _ => rfl⟩
    intro x inside
    have other : x ≠ t := by
      intro same
      rcases inside with callers | lent
      · exact fills.apart t among (same ▸ callers)
      · exact kept (same ▸ lent)
    simp [other]

/-- A new look, which the function knows no less wide than the whole check does. -/
theorem Fills.viewed {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {v : τ}
    (fresh : v ∉ k.looks) (free : v ∉ f.afar) {real told : Look τ} (wider : Wider real told)
    (under : real.root ∈ K.live) :
    Fills f { k with looks := v :: k.looks, look := fun x => if x = v then told else k.look x }
        { K with looks := v :: K.looks, look := fun x => if x = v then real else K.look x } ∧
      Stays f K
        { K with looks := v :: K.looks, look := fun x => if x = v then real else K.look x } := by
  have new : v ∉ K.looks := fun among => ((fills.looks v).mp among).elim fresh free
  refine ⟨?_, ?_⟩
  · exact
      { live := fills.live
        looks := by
          intro x
          simp only [List.mem_cons, fills.looks x]
          exact or_assoc.symm
        apart := fills.apart
        aside := by
          intro x among
          rcases List.mem_cons.mp among with first | later
          · rw [first]
            exact free
          · exact fills.aside x later
        whole := fills.whole
        single := fills.single
        clear := List.nodup_cons.mpr ⟨new, fills.clear⟩
        plain := List.nodup_cons.mpr ⟨fresh, fills.plain⟩
        kinds := fills.kinds
        views := by
          intro x among
          by_cases here : x = v
          · simpa [here] using wider
          · have inside : x ∈ k.looks := by
              rcases List.mem_cons.mp among with first | later
              · exact absurd first here
              · exact later
            simpa [here] using fills.views x inside
        based := by
          intro x among
          by_cases here : x = v
          · simpa [here] using under
          · have inside : x ∈ K.looks := by
              rcases List.mem_cons.mp among with first | later
              · exact absurd first here
              · exact later
            simpa [here] using fills.based x inside
        roots := by
          intro x callers
          have other : x ≠ v := fun same => free (same ▸ callers)
          simpa [other] using fills.roots x callers
        calm := by
          intro x callers
          have other : x ≠ v := fun same => free (same ▸ callers)
          simpa [other] using fills.calm x callers
        held := fills.held
        seen := fun x among => List.mem_cons_of_mem _ (fills.seen x among) }
  · refine ⟨fun _ _ => rfl, ?_⟩
    intro x among
    have other : x ≠ v := by
      intro same
      rcases among with callers | shown
      · exact free (same ▸ callers)
      · exact fresh (same ▸ fills.seen x shown)
    simp [other]

/-- Something else is told of the block a look of the function leads to; the look was not
passed to the function. -/
theorem Fills.reviewed {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {v : τ}
    (among : v ∈ k.looks) (kept : v ∉ f.shown) {real told : Look τ} (wider : Wider real told)
    (under : real.root = (K.look v).root) :
    Fills f { k with look := fun x => if x = v then told else k.look x }
        { K with look := fun x => if x = v then real else K.look x } ∧
      Stays f K { K with look := fun x => if x = v then real else K.look x } := by
  have off : v ∉ f.afar := fills.aside v among
  refine ⟨?_, ?_⟩
  · exact
      { live := fills.live, looks := fills.looks, apart := fills.apart, aside := fills.aside
        whole := fills.whole, single := fills.single, clear := fills.clear
        plain := fills.plain, kinds := fills.kinds
        views := by
          intro x inside
          by_cases here : x = v
          · simpa [here] using wider
          · simpa [here] using fills.views x inside
        based := by
          intro x inside
          by_cases here : x = v
          · have old := fills.based v (here ▸ inside)
            rw [← under] at old
            simpa [here] using old
          · simpa [here] using fills.based x inside
        roots := by
          intro x callers
          have other : x ≠ v := fun same => off (same ▸ callers)
          simpa [other] using fills.roots x callers
        calm := by
          intro x callers
          have other : x ≠ v := fun same => off (same ▸ callers)
          simpa [other] using fills.calm x callers
        held := fills.held, seen := fills.seen }
  · refine ⟨fun _ _ => rfl, ?_⟩
    intro x inside
    have other : x ≠ v := by
      intro same
      rcases inside with callers | shown
      · exact off (same ▸ callers)
      · exact kept (same ▸ shown)
    simp [other]

/-- A look of the function ends; it was not passed to the function. -/
theorem Fills.closed {f : Frame τ} {k K : Known τ} (fills : Fills f k K) {v : τ}
    (among : v ∈ k.looks) (kept : v ∉ f.shown) :
    Fills f { k with looks := k.looks.erase v } { K with looks := K.looks.erase v } := by
  exact
    { live := fills.live
      looks := by
        intro x
        rw [fills.clear.mem_erase_iff, fills.plain.mem_erase_iff, fills.looks x]
        constructor
        · rintro ⟨other, own | callers⟩
          · exact .inl ⟨other, own⟩
          · exact .inr callers
        · rintro (⟨other, own⟩ | callers)
          · exact ⟨other, .inl own⟩
          · exact ⟨fun same => fills.aside v among (same ▸ callers), .inr callers⟩
      apart := fills.apart
      aside := fun x inside => fills.aside x (List.mem_of_mem_erase inside)
      whole := fills.whole
      single := fills.single
      clear := fills.clear.erase v
      plain := fills.plain.erase v
      kinds := fills.kinds
      views := fun x inside => fills.views x (List.mem_of_mem_erase inside)
      based := fun x inside => fills.based x (List.mem_of_mem_erase inside)
      roots := fills.roots
      calm := fills.calm
      held := fills.held
      seen := by
        intro x shown
        have other : x ≠ v := fun same => kept (same ▸ shown)
        exact (fills.plain.mem_erase_iff).mpr ⟨other, fills.seen x shown⟩ }

/-- The holders a function gives away are holders of the whole run: the whole check lets
them go too. -/
theorem gone_more :
    ∀ (kids live left big : List τ), live.Nodup → (∀ x ∈ live, x ∈ big) →
      gone live kids = some left → ∃ rest, gone big kids = some rest
  | [], _, _, big, _, _, _ => ⟨big, rfl⟩
  | c :: others, live, left, big, distinct, inside, went => by
    unfold gone at went
    by_cases among : live.contains c = true
    · simp only [among, ite_true] at went
      have lives : c ∈ live := by simpa using among
      have outside : c ∈ big := inside c lives
      have further := gone_more others (live.erase c) left (big.erase c) (distinct.erase c)
        (by
          intro x still
          have both := (distinct.mem_erase_iff).mp still
          exact (List.mem_erase_of_ne both.1).mpr (inside x both.2))
        went
      unfold gone
      simpa [outside] using further
    · simp at went among
      exact absurd went.1 among

/-- The holders that are left are each there once. -/
theorem gone_nodup :
    ∀ (kids live left : List τ), live.Nodup → gone live kids = some left → left.Nodup
  | [], live, left, distinct, went => by
    simp only [gone, Option.some.injEq] at went
    subst went
    exact distinct
  | c :: others, live, left, distinct, went => by
    unfold gone at went
    by_cases among : live.contains c = true
    · simp only [among, ite_true] at went
      exact gone_nodup others (live.erase c) left (distinct.erase c) went
    · simp at went among
      exact absurd went.1 among

theorem make_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {t : τ}
    {tag : Tag} {kids : List τ} (lets : f.lets k (.make t tag kids) = true)
    (passed : allowed k (.make t tag kids) = some after) :
    ∃ real, allowed K (.make t tag kids) = some real ∧ Fills f after real ∧ Stays f K real := by
  obtain ⟨free, kept⟩ : t ∉ f.away ∧ ∀ c ∈ kids, c ∉ f.lent := by
    simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases under : kids.any k.rooted = true
  · rw [ite_eq_left under] at passed
    cases passed
  · rw [ite_eq_right under] at passed
    cases left_is : gone k.live kids with
    | none => simp [left_is] at passed
    | some left =>
      simp only [left_is] at passed
      by_cases taken : left.contains t = true
      · rw [ite_eq_left taken] at passed
        cases passed
      · rw [ite_eq_right taken] at passed
        simp only [Option.some.injEq] at passed
        subst passed
        have fresh : t ∉ left := by simpa using taken
        have lived := gone_mem kids k.live left left_is
        have members := gone_left kids k.live left fills.single left_is
        obtain ⟨rest, rest_is⟩ := gone_more kids k.live left K.live fills.single
          (fun x among => (fills.live x).mpr (.inl among)) left_is
        have outer := gone_left kids K.live rest fills.whole rest_is
        have loose : ∀ c ∈ kids, K.rooted c = false := by
          intro c among
          have none : k.rooted c = false := by
            have all := List.any_eq_false.mp (by simpa using under) c among
            simpa using all
          exact fills.rooted (lived c among) none
        have quiet : kids.any K.rooted = false := by
          apply List.any_eq_false.mpr
          intro c among
          simp [loose c among]
        have new : t ∉ rest := by
          intro among
          obtain ⟨inside, off⟩ := (outer t).mp among
          rcases (fills.live t).mp inside with own | callers
          · exact fresh ((members t).mpr ⟨own, off⟩)
          · exact free callers
        refine ⟨{ K with live := t :: rest
                         kind := fun x => if x = t then .known tag else K.kind x }, ?_, ?_, ?_⟩
        · simp [allowed, quiet, rest_is, new]
        · exact
            { live := by
                intro x
                simp only [List.mem_cons, outer x, members x, fills.live x]
                constructor
                · rintro (first | ⟨own | callers, off⟩)
                  · exact .inl (.inl first)
                  · exact .inl (.inr ⟨own, off⟩)
                  · exact .inr callers
                · rintro ((first | ⟨own, off⟩) | callers)
                  · exact .inl first
                  · exact .inr ⟨.inl own, off⟩
                  · exact .inr ⟨.inr callers,
                      fun among => fills.apart x (lived x among) callers⟩
              looks := fills.looks
              apart := by
                intro x among
                rcases List.mem_cons.mp among with first | later
                · rw [first]
                  exact free
                · exact fills.apart x ((members x).mp later).1
              aside := fills.aside
              whole := List.nodup_cons.mpr
                ⟨new, gone_nodup kids K.live rest fills.whole rest_is⟩
              single := List.nodup_cons.mpr
                ⟨fresh, gone_nodup kids k.live left fills.single left_is⟩
              clear := fills.clear
              plain := fills.plain
              kinds := by
                intro x among
                by_cases here : x = t
                · simpa [here] using Tells.same (Kind.known tag)
                · have inside : x ∈ left := by
                    rcases List.mem_cons.mp among with first | later
                    · exact absurd first here
                    · exact later
                  simpa [here] using fills.kinds x ((members x).mp inside).1
              views := fills.views
              based := by
                intro v among
                have lives := fills.based v among
                have off : (K.look v).root ∉ kids := by
                  intro inside
                  have none := List.any_eq_false.mp (loose _ inside) v among
                  simp at none
                exact List.mem_cons_of_mem _ ((outer _).mpr ⟨lives, off⟩)
              roots := fills.roots
              calm := fills.calm
              held := by
                intro x lent
                exact List.mem_cons_of_mem _
                  ((members x).mpr ⟨fills.held x lent, fun among => kept x among lent⟩)
              seen := fills.seen }
        · refine ⟨?_, fun _ _ => rfl⟩
          intro x among
          have other : x ≠ t := by
            intro same
            rcases among with callers | lent
            · exact free (same ▸ callers)
            · exact fresh (same ▸ (members x).mpr
                ⟨fills.held x lent, fun inside => kept x inside lent⟩)
          simp [other]

theorem share_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {t : τ}
    {r : Ref τ} (lets : f.lets k (.share t r) = true)
    (passed : allowed k (.share t r) = some after) :
    ∃ real, allowed K (.share t r) = some real ∧ Fills f after real ∧ Stays f K real := by
  have free : t ∉ f.away := by simpa [Frame.lets] using lets
  simp only [allowed] at passed
  cases knows : k.kindOf r with
  | none => simp [knows] at passed
  | some kd =>
    obtain ⟨real, also, tells⟩ := fills.kindOf knows
    cases kd with
    | unknown => simp [knows] at passed
    | many =>
      simp only [knows] at passed
      by_cases taken : k.live.contains t = true
      · rw [ite_eq_left taken] at passed
        cases passed
      · rw [ite_eq_right taken] at passed
        simp only [Option.some.injEq] at passed
        subst passed
        have fresh : t ∉ k.live := fun among => taken (by simpa using among)
        have new : t ∉ K.live := fun among => ((fills.live t).mp among).elim fresh free
        rcases tells with no | same | ⟨_, g, is, loose⟩
        · cases no
        · subst same
          obtain ⟨grown, stays⟩ := fills.born fresh free (Tells.same Kind.many)
          exact ⟨_, by simp [allowed, also, new], grown, stays⟩
        · subst is
          obtain ⟨grown, stays⟩ :=
            fills.born fresh free (.inr (.inr ⟨rfl, g, rfl, loose⟩) : Tells (.known g) .many)
          exact ⟨_, by simp [allowed, also, new, loose], grown, stays⟩
    | known g =>
      simp only [knows] at passed
      by_cases bad : g.state = .sole ∨ k.live.contains t = true
      · rw [ite_eq_left bad] at passed
        cases passed
      · rw [ite_eq_right bad] at passed
        simp only [Option.some.injEq] at passed
        subst passed
        have loose : g.state ≠ .sole := fun one => bad (.inl one)
        have fresh : t ∉ k.live := fun among => bad (.inr (by simpa using among))
        have new : t ∉ K.live := fun among => ((fills.live t).mp among).elim fresh free
        have same := tells.known
        subst same
        obtain ⟨grown, stays⟩ := fills.born fresh free (Tells.same (Kind.known g))
        exact ⟨_, by simp [allowed, also, new, loose], grown, stays⟩

theorem use_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {r : Ref τ}
    (passed : allowed k (.use r) = some after) :
    ∃ real, allowed K (.use r) = some real ∧ Fills f after real ∧ Stays f K real := by
  simp only [allowed] at passed
  cases knows : k.kindOf r with
  | none => simp [knows] at passed
  | some kd =>
    simp only [knows, Option.isSome_some, ite_true, Option.some.injEq] at passed
    subst passed
    obtain ⟨real, also, _⟩ := fills.kindOf knows
    exact ⟨K, by simp [allowed, also], fills, Stays.same f K⟩

theorem drop_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {t : τ}
    (lets : f.lets k (.drop t) = true) (passed : allowed k (.drop t) = some after) :
    ∃ real, allowed K (.drop t) = some real ∧ Fills f after real ∧ Stays f K real := by
  have kept : t ∉ f.lent := by simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases fine : (k.live.contains t && !k.rooted t) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨among, free⟩ := fine
    obtain ⟨outside, loose, less, stays⟩ := fills.left among free kept
    exact ⟨_, by simp [allowed, outside, loose], less, stays⟩
  · rw [ite_eq_right fine] at passed
    cases passed

/-- The way to the block of a reference goes under a holder that lives. -/
theorem path_based {K : Known τ} (based : ∀ v ∈ K.looks, (K.look v).root ∈ K.live)
    {r : Ref τ} {kd : Kind} (told : K.kindOf r = some kd) : (K.path r).root ∈ K.live := by
  cases r with
  | held t =>
    simp only [Known.kindOf] at told
    by_cases among : K.live.contains t = true
    · show t ∈ K.live
      simpa using among
    · simp at told among
      exact absurd told.1 among
  | seen v =>
    simp only [Known.kindOf] at told
    by_cases among : K.looks.contains v = true
    · exact based v (by simpa using among)
    · simp at told among
      exact absurd told.1 among

theorem look_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {v : τ}
    {r : Ref τ} {part : Option Nat} {told : Kind} (lets : f.lets k (.look v r part told) = true)
    (passed : allowed k (.look v r part told) = some after) :
    ∃ real, allowed K (.look v r part told) = some real ∧ Fills f after real ∧
      Stays f K real := by
  have free : v ∉ f.afar := by simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases fine : ((k.kindOf r).isSome && !k.looks.contains v) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨known, fresh⟩ := fine
    obtain ⟨kd, knows⟩ := Option.isSome_iff_exists.mp known
    obtain ⟨real, also, _⟩ := fills.kindOf knows
    have wider := fills.path knows
    have under := path_based fills.based also
    have new : v ∉ K.looks := fun among => ((fills.looks v).mp among).elim fresh free
    cases part with
    | none =>
      obtain ⟨grown, stays⟩ := fills.viewed fresh free wider under
      exact ⟨_, by simp [allowed, also, new], grown, stays⟩
    | some i =>
      obtain ⟨grown, stays⟩ := fills.viewed fresh free (wider.deeper told) under
      exact ⟨_, by simp [allowed, also, new], grown, stays⟩
  · rw [ite_eq_right fine] at passed
    cases passed

theorem close_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {v : τ}
    (lets : f.lets k (.close v) = true) (passed : allowed k (.close v) = some after) :
    ∃ real, allowed K (.close v) = some real ∧ Fills f after real ∧ Stays f K real := by
  have kept : v ∉ f.shown := by simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases fine : k.looks.contains v = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    have among : v ∈ k.looks := by simpa using fine
    have outside : v ∈ K.looks := (fills.looks v).mpr (.inl among)
    exact ⟨_, by simp [allowed, outside], fills.closed among kept,
      ⟨fun _ _ => rfl, fun _ _ => rfl⟩⟩
  · rw [ite_eq_right fine] at passed
    cases passed

theorem put_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {r : Ref τ}
    {c : τ} (lets : f.lets k (.put r c) = true) (passed : allowed k (.put r c) = some after) :
    ∃ real, allowed K (.put r c) = some real ∧ Fills f after real ∧ Stays f K real := by
  obtain ⟨kept, named⟩ : c ∉ f.lent ∧ f.changes k r = true := by
    simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases fine : (k.live.contains c && !k.rooted c && k.changeable r) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨⟨among, free⟩, may⟩ := fine
    have able := fills.changeable may named
    obtain ⟨outside, loose, less, stays⟩ := fills.left among free kept
    exact ⟨_, by simp [allowed, outside, loose, able], less, stays⟩
  · rw [ite_eq_right fine] at passed
    cases passed

theorem take_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {t : τ}
    {r : Ref τ} {i : Nat} {told : Kind} (lets : f.lets k (.take t r i told) = true)
    (passed : allowed k (.take t r i told) = some after) :
    ∃ real, allowed K (.take t r i told) = some real ∧ Fills f after real ∧
      Stays f K real := by
  obtain ⟨free, named⟩ : t ∉ f.away ∧ f.changes k r = true := by
    simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases fine : (!k.live.contains t && k.changeable r) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨fresh, may⟩ := fine
    have able := fills.changeable may named
    have new : t ∉ K.live := fun among => ((fills.live t).mp among).elim fresh free
    obtain ⟨grown, stays⟩ := fills.born fresh free (Tells.same told)
    exact ⟨_, by simp [allowed, new, able], grown, stays⟩
  · rw [ite_eq_right fine] at passed
    cases passed

theorem freeze_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {t : τ}
    (lets : f.lets k (.freeze t) = true) (passed : allowed k (.freeze t) = some after) :
    ∃ real, allowed K (.freeze t) = some real ∧ Fills f after real ∧ Stays f K real := by
  have kept : t ∉ f.lent := by simpa [Frame.lets] using lets
  simp only [allowed] at passed
  by_cases fine : (k.live.contains t && !k.rooted t) = true
  · simp only [fine, ite_true] at passed
    cases knows : k.kind t with
    | unknown => simp [knows] at passed
    | many => simp [knows] at passed
    | known g =>
      simp only [knows] at passed
      by_cases one : g.state = .sole
      · simp only [one, ite_true, Option.some.injEq] at passed
        subst passed
        simp at fine
        obtain ⟨among, free⟩ := fine
        have outside : t ∈ K.live := (fills.live t).mpr (.inl among)
        have loose := fills.rooted among free
        have real_is : K.kind t = .known g := by
          have tells := fills.kinds t among
          rw [knows] at tells
          exact tells.known
        obtain ⟨again, stays⟩ :=
          fills.retold among kept (Tells.same (Kind.known { g with state := .fixed }))
        exact ⟨_, by simp [allowed, outside, loose, real_is, one], again, stays⟩
      · rw [ite_eq_right one] at passed
        cases passed
  · rw [ite_eq_right fine] at passed
    cases passed

theorem forget_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {r : Ref τ}
    (lets : f.lets k (.forget r) = true) (passed : allowed k (.forget r) = some after) :
    ∃ real, allowed K (.forget r) = some real ∧ Fills f after real ∧ Stays f K real := by
  cases r with
  | held t =>
    have kept : t ∉ f.lent := by simpa [Frame.lets] using lets
    simp only [allowed] at passed
    by_cases fine : k.live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : t ∈ k.live := by simpa using fine
      have outside : t ∈ K.live := (fills.live t).mpr (.inl among)
      obtain ⟨again, stays⟩ := fills.retold among kept (Tells.same Kind.unknown)
      exact ⟨_, by simp [allowed, outside], again, stays⟩
    · rw [ite_eq_right fine] at passed
      cases passed
  | seen v =>
    have kept : v ∉ f.shown := by simpa [Frame.lets] using lets
    simp only [allowed] at passed
    by_cases fine : k.looks.contains v = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : v ∈ k.looks := by simpa using fine
      have outside : v ∈ K.looks := (fills.looks v).mpr (.inl among)
      have wider := fills.views v among
      obtain ⟨again, stays⟩ :=
        fills.reviewed among kept (real := { K.look v with kind := .unknown })
          (told := { k.look v with kind := .unknown })
          ⟨wider.root, wider.inner, Tells.same _, wider.wide, wider.deps⟩ rfl
      exact ⟨_, by simp [allowed, outside], again, stays⟩
    · rw [ite_eq_right fine] at passed
      cases passed

theorem narrow_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K) {r : Ref τ}
    {tag : Tag} (lets : f.lets k (.narrow r tag) = true)
    (passed : allowed k (.narrow r tag) = some after) :
    ∃ real, allowed K (.narrow r tag) = some real ∧ Fills f after real ∧ Stays f K real := by
  cases r with
  | held t =>
    have kept : t ∉ f.lent := by simpa [Frame.lets] using lets
    simp only [allowed] at passed
    by_cases fine : k.live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : t ∈ k.live := by simpa using fine
      have outside : t ∈ K.live := (fills.live t).mpr (.inl among)
      obtain ⟨again, stays⟩ := fills.retold among kept (Tells.same (Kind.known tag))
      exact ⟨_, by simp [allowed, outside], again, stays⟩
    · rw [ite_eq_right fine] at passed
      cases passed
  | seen v =>
    have kept : v ∉ f.shown := by simpa [Frame.lets] using lets
    simp only [allowed] at passed
    by_cases fine : k.looks.contains v = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : v ∈ k.looks := by simpa using fine
      have outside : v ∈ K.looks := (fills.looks v).mpr (.inl among)
      have wider := fills.views v among
      obtain ⟨again, stays⟩ :=
        fills.reviewed among kept (real := { K.look v with kind := .known tag })
          (told := { k.look v with kind := .known tag })
          ⟨wider.root, wider.inner, Tells.same _, wider.wide, wider.deps⟩ rfl
      exact ⟨_, by simp [allowed, outside], again, stays⟩
    · rw [ite_eq_right fine] at passed
      cases passed

/-- One event of a function: when its own check lets the event pass, the check of the
whole run does, what the function knows still fits it, and the callers are as they were. -/
theorem step_fills {f : Frame τ} {k K after : Known τ} (fills : Fills f k K)
    (event : Event τ) (lets : f.lets k event = true) (passed : allowed k event = some after) :
    ∃ real, allowed K event = some real ∧ Fills f after real ∧ Stays f K real := by
  cases event with
  | make t tag kids => exact make_fills fills lets passed
  | share t r => exact share_fills fills lets passed
  | use r => exact use_fills fills passed
  | drop t => exact drop_fills fills lets passed
  | look v r part told => exact look_fills fills lets passed
  | close v => exact close_fills fills lets passed
  | put r c => exact put_fills fills lets passed
  | take t r i told => exact take_fills fills lets passed
  | freeze t => exact freeze_fills fills lets passed
  | forget r => exact forget_fills fills lets passed
  | narrow r tag => exact narrow_fills fills lets passed

/-! Calls. -/

/-- What the list says of a name that is in it once. -/
theorem found_mem {α : Type} :
    ∀ (pairs : List (τ × α)), (pairs.map (·.1)).Nodup → ∀ p ∈ pairs, found pairs p.1 = some p.2
  | [], _, p, among => by simp at among
  | (t, a) :: rest, distinct, p, among => by
    simp only [List.map_cons, List.nodup_cons] at distinct
    rcases List.mem_cons.mp among with first | later
    · subst first
      simp [found]
    · have other : p.1 ≠ t := by
        intro same
        exact distinct.1 (same ▸ List.mem_map_of_mem later)
      simp only [found, other, ite_false]
      exact found_mem rest distinct.2 p later

/-- The list says nothing of a name that is not in it. -/
theorem found_none {α : Type} :
    ∀ (pairs : List (τ × α)) (x : τ), x ∉ pairs.map (·.1) → found pairs x = none
  | [], _, _ => rfl
  | (t, a) :: rest, x, off => by
    simp only [List.map_cons, List.mem_cons, not_or] at off
    simp only [found, off.1, ite_false]
    exact found_none rest x off.2

omit [DecidableEq τ] in
/-- A look the function knows passes no soft block of a class: the look itself does not. -/
theorem Wider.quiet {real told : Look τ} (wider : Wider real told) {c : Nat}
    (narrow : told.wide = false) (off : c ∉ told.deps) :
    real.wide = false ∧ c ∉ real.deps := by
  constructor
  · cases wide : real.wide with
    | false => rfl
    | true =>
      have also := wider.wide wide
      rw [narrow] at also
      exact absurd also (by simp)
  · intro dep
    rcases wider.deps with wide | inside
    · rw [narrow] at wide
      exact absurd wide (by simp)
    · exact off (inside c dep)

/-- What the check of a call asks of the caller. -/
structure Call.Fine (c : Call τ) (f : Frame τ) (k : Known τ) : Prop where
  once : c.passed.Nodup
  each : c.seen.Nodup
  free : ∀ t ∈ c.passed, t ∈ k.live ∧ k.rooted t = false
  kept : ∀ t ∈ c.owned, t ∉ f.lent
  kinds : ∀ p ∈ c.own ++ c.lend, p.2.covers (k.kind p.1) = true
  views : ∀ p ∈ c.see, p.1 ∈ k.looks ∧ p.2.kind.covers (k.look p.1).kind = true ∧
    (p.2.wide = true ∨ ((k.look p.1).wide = false ∧ ∀ d ∈ (k.look p.1).deps, d ∈ p.2.deps))
  named : ∀ cls ∈ c.may, cls ∈ f.may
  calm : ∀ v ∈ k.looks, v ∈ c.seen ∨
    ∀ cls ∈ c.may, (k.look v).wide = false ∧ cls ∉ (k.look v).deps

theorem Call.fine_is (c : Call τ) {f : Frame τ} {k : Known τ} (fine : c.fine f k = true) :
    c.Fine f k := by
  simp only [Call.fine, Bool.and_eq_true] at fine
  obtain ⟨⟨⟨⟨⟨⟨⟨once, each⟩, free⟩, kept⟩, kinds⟩, views⟩, named⟩, calm⟩ := fine
  exact
    { once := of_decide_eq_true once
      each := of_decide_eq_true each
      free := by
        intro t among
        have both := List.all_eq_true.mp free t among
        simpa using both
      kept := by
        intro t among
        have none := List.all_eq_true.mp kept t among
        simpa using none
      kinds := fun p among => List.all_eq_true.mp kinds p among
      views := by
        intro p among
        have all := List.all_eq_true.mp views p among
        simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.all_eq_true,
          List.contains_iff_mem] at all
        obtain ⟨⟨has, covers⟩, wide⟩ := all
        refine ⟨has, covers, ?_⟩
        rcases wide with open_wide | ⟨narrow, deps⟩
        · exact .inl open_wide
        · exact .inr ⟨narrow, deps⟩
      named := by
        intro cls among
        have has := List.all_eq_true.mp named cls among
        simpa using has
      calm := by
        intro v among
        have either := List.all_eq_true.mp calm v among
        simp only [Bool.or_eq_true, List.all_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff,
          List.contains_iff_mem] at either
        rcases either with passed | quiet
        · exact .inl passed
        · right
          intro cls inside
          have both := quiet cls inside
          exact ⟨both.1, by simpa using both.2⟩ }

omit [DecidableEq τ] in
/-- The holders that are passed are those that are given and those that are lent. -/
theorem Call.passed_is (c : Call τ) (t : τ) : t ∈ c.passed ↔ t ∈ c.owned ∨ t ∈ c.lended := by
  simp [Call.passed, Call.owned, Call.lended]

/-- When the call starts, what the callee knows fits the whole check. -/
theorem Call.enters (c : Call τ) {f : Frame τ} {k K : Known τ} (fills : Fills f k K)
    (fine : c.Fine f k) : Fills (c.frame f k) (c.inside k) K :=
  { live := by
      intro t
      simp only [Call.frame, Call.inside, List.mem_append, List.mem_filter, fills.live t]
      constructor
      · rintro (own | callers)
        · by_cases given : t ∈ c.passed
          · exact .inl given
          · exact .inr (.inr ⟨own, by simpa using given⟩)
        · exact .inr (.inl callers)
      · rintro (given | callers | ⟨own, _⟩)
        · exact .inl (fine.free t given).1
        · exact .inr callers
        · exact .inl own
    looks := by
      intro v
      simp only [Call.frame, Call.inside, List.mem_append, List.mem_filter, fills.looks v]
      constructor
      · rintro (own | callers)
        · by_cases given : v ∈ c.seen
          · exact .inl given
          · exact .inr (.inr ⟨own, by simpa using given⟩)
        · exact .inr (.inl callers)
      · rintro (given | callers | ⟨own, _⟩)
        · obtain ⟨p, among, same⟩ := List.mem_map.mp given
          exact .inl (same ▸ (fine.views p among).1)
        · exact .inr callers
        · exact .inl own
    apart := by
      intro t given
      simp only [Call.frame, Call.inside, List.mem_append, List.mem_filter, not_or] at given ⊢
      exact ⟨fills.apart t (fine.free t given).1, fun both => by simp [given] at both⟩
    aside := by
      intro v given
      simp only [Call.frame, Call.inside, List.mem_append, List.mem_filter, not_or] at given ⊢
      obtain ⟨p, among, same⟩ := List.mem_map.mp given
      exact ⟨fills.aside v (same ▸ (fine.views p among).1),
        fun both => by simp [given] at both⟩
    whole := fills.whole
    single := fine.once
    clear := fills.clear
    plain := fine.each
    kinds := by
      intro t given
      obtain ⟨p, among, same⟩ := List.mem_map.mp given
      have said := found_mem (c.own ++ c.lend) fine.once p among
      subst same
      simp only [Call.inside, said, Option.getD_some]
      exact covers_tells (fills.kinds p.1 (fine.free p.1 given).1) (fine.kinds p among)
    views := by
      intro v given
      obtain ⟨p, among, same⟩ := List.mem_map.mp given
      have said := found_mem c.see fine.each p among
      subst same
      obtain ⟨has, covers, wide⟩ := fine.views p among
      have wider := fills.views p.1 has
      simp only [Call.inside, said]
      exact
        { root := wider.root
          inner := wider.inner
          kind := covers_tells wider.kind covers
          wide := by
            intro real_wide
            rcases wide with open_wide | ⟨narrow, _⟩
            · exact open_wide
            · have also := wider.wide real_wide
              rw [narrow] at also
              exact absurd also (by simp)
          deps := by
            rcases wide with open_wide | ⟨narrow, inside⟩
            · exact .inl open_wide
            · right
              intro d dep
              rcases wider.deps with known_wide | deeper
              · rw [narrow] at known_wide
                exact absurd known_wide (by simp)
              · exact inside d (deeper d dep) }
    based := fills.based
    roots := by
      intro v outer
      simp only [Call.frame, List.mem_append, List.mem_filter] at outer ⊢
      rcases outer with callers | ⟨own, kept⟩
      · exact .inl (fills.roots v callers)
      · have same := (fills.views v own).root
        have lives := fills.based v ((fills.looks v).mpr (.inl own))
        rcases (fills.live _).mp lives with mine | callers
        · right
          refine ⟨mine, ?_⟩
          have off : (K.look v).root ∉ c.passed := by
            intro given
            exact not_rooted (fine.free _ given).2 own same.symm
          simpa using off
        · exact .inl callers
    calm := by
      intro v outer cls among
      simp only [Call.frame, List.mem_append, List.mem_filter] at outer
      rcases outer with callers | ⟨own, kept⟩
      · exact fills.calm v callers cls (fine.named cls among)
      · rcases fine.calm v own with given | quiet
        · simp [given] at kept
        · have both := quiet cls among
          exact (fills.views v own).quiet both.1 both.2
    held := by
      intro t lent
      exact (c.passed_is t).mpr (.inr lent)
    seen := fun _ shown => shown }

/-- What the check of the end of a call asks of the callee. -/
structure Call.Ends (c : Call τ) (k out : Known τ) : Prop where
  once : (c.lended ++ c.given).Nodup
  only : ∀ t ∈ out.live, t ∈ c.lended ∨ t ∈ c.given
  all : ∀ t, t ∈ c.lended ∨ t ∈ c.given → t ∈ out.live
  each : (c.seen ++ c.peeked).Nodup
  closed : ∀ v ∈ out.looks, v ∈ c.seen ∨ v ∈ c.peeked
  kinds : ∀ p ∈ c.back, p.2.covers (out.kind p.1) = true
  views : ∀ p ∈ c.peek, p.1 ∈ out.looks ∧ (out.look p.1).root = c.under k p.2.2 ∧
    p.2.1.kind.covers (out.look p.1).kind = true ∧
    (p.2.1.wide = true ∨
      ((out.look p.1).wide = false ∧ ∀ d ∈ (out.look p.1).deps, d ∈ p.2.1.deps))

theorem Call.ends_is (c : Call τ) {k out : Known τ} (ends : c.ends k out = true) :
    c.Ends k out := by
  simp only [Call.ends, Bool.and_eq_true] at ends
  obtain ⟨⟨⟨⟨⟨⟨once, only⟩, all⟩, each⟩, closed⟩, kinds⟩, views⟩ := ends
  exact
    { once := of_decide_eq_true once
      only := by
        intro t among
        have has := List.all_eq_true.mp only t among
        simpa using has
      all := by
        intro t among
        have has := List.all_eq_true.mp all t (by simpa using among)
        simpa using has
      each := of_decide_eq_true each
      closed := by
        intro v among
        have has := List.all_eq_true.mp closed v among
        simpa using has
      kinds := fun p among => List.all_eq_true.mp kinds p among
      views := by
        intro p among
        have all := List.all_eq_true.mp views p among
        simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.all_eq_true,
          List.contains_iff_mem, decide_eq_true_eq] at all
        obtain ⟨⟨⟨has, under⟩, covers⟩, wide⟩ := all
        refine ⟨has, under, covers, ?_⟩
        rcases wide with open_wide | ⟨narrow, deps⟩
        · exact .inl open_wide
        · exact .inr ⟨narrow, deps⟩ }

/-- When the call ends, what the caller knows from the signature fits the whole check, and
the callers of the caller are as they were. -/
theorem Call.leaves (c : Call τ) {f : Frame τ} {k K out last : Known τ} (fills : Fills f k K)
    (fine : c.Fine f k) (ended : Fills (c.frame f k) out last)
    (stays : Stays (c.frame f k) K last) (ends : c.Ends k out) :
    Fills f (c.after k) last ∧ Stays f K last := by
  have lent_own : ∀ t, t ∈ c.lended → t ∉ c.owned := by
    intro t lent own
    have distinct := fine.once
    simp only [Call.passed, List.map_append] at distinct
    exact (List.nodup_append.mp distinct).2.2 t own t lent rfl
  have given_new : ∀ t, t ∈ c.given → t ∉ c.lended := by
    intro t given lent
    exact (List.nodup_append.mp ends.once).2.2 t lent t given rfl
  have outer_kind : ∀ t, t ∈ k.live → t ∉ c.owned → last.kind t = K.kind t := by
    intro t own kept
    apply stays.kinds t
    by_cases lent : t ∈ c.lended
    · exact .inr lent
    · left
      simp only [Call.frame, List.mem_append, List.mem_filter]
      right
      refine ⟨own, ?_⟩
      have off : t ∉ c.passed := fun given =>
        ((c.passed_is t).mp given).elim kept lent
      simpa using off
  have outer_look : ∀ v, v ∈ k.looks ∨ v ∈ f.afar → last.look v = K.look v := by
    intro v among
    apply stays.looks v
    rcases among with own | callers
    · by_cases shown : v ∈ c.seen
      · exact .inr shown
      · left
        simp only [Call.frame, List.mem_append, List.mem_filter]
        exact .inr ⟨own, by simpa using shown⟩
    · left
      simp only [Call.frame, List.mem_append]
      exact .inl callers
  have given_off : ∀ t, t ∈ c.given → ¬(t ∈ k.live ∧ t ∉ c.owned) := by
    intro t given ⟨own, kept⟩
    have lives := ends.all t (.inr given)
    have off := ended.apart t lives
    simp only [Call.frame, List.mem_append, List.mem_filter, not_or] at off
    have passed : t ∈ c.passed := by
      have none := off.2
      simp only [own, true_and, Bool.not_eq_true'] at none
      simpa using none
    rcases (c.passed_is t).mp passed with mine | lent
    · exact kept mine
    · exact given_new t given lent
  have peeked_out : ∀ v, v ∈ c.peeked → v ∈ out.looks := by
    intro v back
    obtain ⟨p, among, same⟩ := List.mem_map.mp back
    exact same ▸ (ends.views p among).1
  have peeked_new : ∀ v, v ∈ c.peeked → v ∉ k.looks := by
    intro v back own
    by_cases shown : v ∈ c.seen
    · exact (List.nodup_append.mp ends.each).2.2 v shown v back rfl
    · have off := ended.aside v (peeked_out v back)
      simp only [Call.frame, List.mem_append, List.mem_filter, not_or] at off
      exact off.2 ⟨own, by simpa using shown⟩
  refine ⟨?_, ?_⟩
  · exact
      { live := by
          intro t
          rw [ended.live t]
          simp only [Call.frame, Call.after, List.mem_append, List.mem_filter]
          constructor
          · rintro (inside | callers | ⟨own, kept⟩)
            · rcases ends.only t inside with lent | given
              · have passed := (c.passed_is t).mpr (.inr lent)
                exact .inl (.inr ⟨(fine.free t passed).1, by simpa using lent_own t lent⟩)
              · exact .inl (.inl given)
            · exact .inr callers
            · have off : t ∉ c.owned := fun mine =>
                absurd ((c.passed_is t).mpr (.inl mine)) (by simpa using kept)
              exact .inl (.inr ⟨own, by simpa using off⟩)
          · rintro ((given | ⟨own, kept⟩) | callers)
            · exact .inl (ends.all t (.inr given))
            · have off : t ∉ c.owned := by simpa using kept
              by_cases lent : t ∈ c.lended
              · exact .inl (ends.all t (.inl lent))
              · have none : t ∉ c.passed := fun given =>
                  ((c.passed_is t).mp given).elim off lent
                exact .inr (.inr ⟨own, by simpa using none⟩)
            · exact .inr (.inl callers)
        looks := by
          intro v
          rw [ended.looks v]
          simp only [Call.frame, Call.after, List.mem_append, List.mem_filter]
          constructor
          · rintro (inside | callers | ⟨own, _⟩)
            · rcases ends.closed v inside with shown | back
              · obtain ⟨p, among, same⟩ := List.mem_map.mp shown
                exact .inl (.inr (same ▸ (fine.views p among).1))
              · exact .inl (.inl back)
            · exact .inr callers
            · exact .inl (.inr own)
          · rintro ((back | own) | callers)
            · obtain ⟨p, among, same⟩ := List.mem_map.mp back
              exact .inl (same ▸ (ends.views p among).1)
            · by_cases shown : v ∈ c.seen
              · exact .inl (ended.seen v shown)
              · exact .inr (.inr ⟨own, by simpa using shown⟩)
            · exact .inr (.inl callers)
        apart := by
          intro t among
          simp only [Call.after, List.mem_append, List.mem_filter] at among
          rcases among with given | ⟨own, _⟩
          · have off := ended.apart t (ends.all t (.inr given))
            simp only [Call.frame, List.mem_append, not_or] at off
            exact off.1
          · exact fills.apart t own
        aside := by
          intro v among
          simp only [Call.after, List.mem_append] at among
          rcases among with back | own
          · have off := ended.aside v (peeked_out v back)
            simp only [Call.frame, List.mem_append, not_or] at off
            exact off.1
          · exact fills.aside v own
        whole := ended.whole
        single := by
          simp only [Call.after]
          refine List.nodup_append.mpr
            ⟨(List.nodup_append.mp ends.once).2.1, fills.single.filter _, ?_⟩
          intro a given b among same
          subst same
          simp only [List.mem_filter] at among
          exact given_off a given ⟨among.1, by simpa using among.2⟩
        clear := ended.clear
        plain := by
          simp only [Call.after]
          refine List.nodup_append.mpr
            ⟨(List.nodup_append.mp ends.each).2.1, fills.plain, ?_⟩
          intro a back b own same
          subst same
          exact peeked_new a back own
        kinds := by
          intro t among
          simp only [Call.after, List.mem_append, List.mem_filter] at among
          by_cases given : t ∈ c.given
          · obtain ⟨p, inside, same⟩ := List.mem_map.mp given
            have said := found_mem c.back (List.nodup_append.mp ends.once).2.1 p inside
            subst same
            simp only [Call.after, said, Option.getD_some]
            exact covers_tells (ended.kinds p.1 (ends.all p.1 (.inr given)))
              (ends.kinds p inside)
          · have said := found_none c.back t given
            simp only [Call.after, said, Option.getD_none]
            rcases among with back | ⟨own, kept⟩
            · exact absurd back given
            · rw [outer_kind t own (by simpa using kept)]
              exact fills.kinds t own
        views := by
          intro v among
          simp only [Call.after, List.mem_append] at among
          by_cases back : v ∈ c.peeked
          · obtain ⟨p, inside, same⟩ := List.mem_map.mp back
            have said := found_mem c.peek (List.nodup_append.mp ends.each).2.1 p inside
            subst same
            obtain ⟨has, under, covers, wide⟩ := ends.views p inside
            have wider := ended.views p.1 has
            simp only [Call.after, said]
            exact
              { root := wider.root.trans under
                inner := fun _ => rfl
                kind := covers_tells wider.kind covers
                wide := by
                  intro real_wide
                  rcases wide with open_wide | ⟨narrow, _⟩
                  · exact open_wide
                  · have also := wider.wide real_wide
                    rw [narrow] at also
                    exact absurd also (by simp)
                deps := by
                  rcases wide with open_wide | ⟨narrow, inner_deps⟩
                  · exact .inl open_wide
                  · right
                    intro d dep
                    rcases wider.deps with known_wide | deeper
                    · rw [narrow] at known_wide
                      exact absurd known_wide (by simp)
                    · exact inner_deps d (deeper d dep) }
          · have said := found_none c.peek v back
            have own : v ∈ k.looks := among.elim (fun inside => absurd inside back) id
            simp only [Call.after, said]
            rw [outer_look v (.inl own)]
            exact fills.views v own
        based := ended.based
        roots := by
          intro v callers
          rw [outer_look v (.inr callers)]
          exact fills.roots v callers
        calm := by
          intro v callers
          rw [outer_look v (.inr callers)]
          exact fills.calm v callers
        held := by
          intro t lent
          simp only [Call.after, List.mem_append, List.mem_filter]
          right
          refine ⟨fills.held t lent, ?_⟩
          have off : t ∉ c.owned := fun mine => fine.kept t mine lent
          simpa using off
        seen := by
          intro v shown
          simp only [Call.after, List.mem_append]
          exact .inr (fills.seen v shown) }
  · refine ⟨?_, ?_⟩
    · intro t among
      rcases among with callers | lent
      · apply stays.kinds t
        left
        simp only [Call.frame, List.mem_append]
        exact .inl callers
      · exact outer_kind t (fills.held t lent) (fun mine => fine.kept t mine lent)
    · intro v among
      rcases among with callers | shown
      · exact outer_look v (.inr callers)
      · exact outer_look v (.inl (fills.seen v shown))

/-! The whole run. -/

theorem allowedAll_append :
    ∀ (first second : List (Event τ)) (k : Known τ),
      allowedAll k (first ++ second) =
        (allowedAll k first).bind fun mid => allowedAll mid second
  | [], _, _ => rfl
  | event :: rest, second, k => by
    simp only [List.cons_append, allowedAll]
    cases allowed k event with
    | none => rfl
    | some after => exact allowedAll_append rest second after

/-- Code that passes the check function by function: its events, with the calls opened,
pass the check of the whole run, and at the end what the function knows still fits what
the whole check knows. -/
theorem passes_fills (code : Code τ) :
    ∀ {f : Frame τ} {k last K : Known τ}, Fills f k K → passes f k code = some last →
      ∃ real, allowedAll K code.flat = some real ∧ Fills f last real ∧ Stays f K real := by
  induction code with
  | done =>
    intro f k last K fills passed
    simp only [passes, Option.some.injEq] at passed
    subst passed
    exact ⟨K, rfl, fills, Stays.same f K⟩
  | does event next further =>
    intro f k last K fills passed
    simp only [passes] at passed
    by_cases lets : f.lets k event = true
    · simp only [lets, ite_true] at passed
      cases stepped : allowed k event with
      | none => simp [stepped] at passed
      | some after =>
        simp only [stepped] at passed
        obtain ⟨mid, went, fills_mid, stays_mid⟩ := step_fills fills event lets stepped
        obtain ⟨real, ran, fills_last, stays_last⟩ := further fills_mid passed
        exact ⟨real, by simp [Code.flat, allowedAll, went, ran], fills_last,
          stays_mid.then stays_last⟩
    · simp [lets] at passed
  | call c body next inner further =>
    intro f k last K fills passed
    simp only [passes] at passed
    by_cases fine : c.fine f k = true
    · simp only [fine, ite_true] at passed
      cases ran_in : passes (c.frame f k) (c.inside k) body with
      | none => simp [ran_in] at passed
      | some out =>
        simp only [ran_in] at passed
        by_cases ends : c.ends k out = true
        · simp only [ends, ite_true] at passed
          obtain ⟨mid, ran_body, ended, stays_body⟩ :=
            inner (c.enters fills (c.fine_is fine)) ran_in
          obtain ⟨fills_after, stays_call⟩ :=
            c.leaves fills (c.fine_is fine) ended stays_body (c.ends_is ends)
          obtain ⟨real, ran_next, fills_last, stays_last⟩ := further fills_after passed
          exact ⟨real, by simp [Code.flat, allowedAll_append, ran_body, ran_next], fills_last,
            stays_call.then stays_last⟩
        · simp [ends] at passed
    · simp [fine] at passed

omit [DecidableEq τ] in
/-- Before the first event the function the program starts with knows nothing, as the
whole check does. -/
theorem initial_fills (may : List Nat) :
    Fills (Frame.top may) (Known.initial : Known τ) Known.initial :=
  { live := by simp [Frame.top, Known.initial]
    looks := by simp [Frame.top, Known.initial]
    apart := by simp [Frame.top]
    aside := by simp [Frame.top]
    whole := List.nodup_nil
    single := List.nodup_nil
    clear := List.nodup_nil
    plain := List.nodup_nil
    kinds := by simp [Known.initial]
    views := by simp [Known.initial]
    based := by simp [Known.initial]
    roots := by simp [Frame.top]
    calm := by simp [Frame.top]
    held := by simp [Frame.top]
    seen := by simp [Frame.top] }

/-- A program that passes the check function by function passes the check of the whole
run: the same holders live at the end. -/
theorem framed_is_allowed (code : Code τ) (may : List Nat) (last : Known τ)
    (passed : passes (Frame.top may) Known.initial code = some last) :
    ∃ real, allowedAll Known.initial code.flat = some real ∧ ∀ t, t ∈ real.live ↔ t ∈ last.live := by
  obtain ⟨real, ran, fills, _⟩ := passes_fills code (initial_fills may) passed
  refine ⟨real, ran, ?_⟩
  intro t
  rw [fills.live t]
  simp [Frame.top]

/-- The claim: when every function of a program passes its own check, with the signatures
of the functions it calls, no block is touched after it was freed and none is freed twice,
in the whole run. -/
theorem framed_is_safe (code : Code τ) (may : List Nat) (last : Known τ)
    (passed : passes (Frame.top may) Known.initial code = some last) :
    (Heap.initial.run code.flat).Safe := by
  obtain ⟨real, ran, _⟩ := framed_is_allowed code may last passed
  exact shared_is_safe code.flat real ran

/-! Nothing is left: the levels of the classes, function by function. -/

/-- The levels are kept in the code of a function and of the functions it calls: each
callee is asked from what its signature says. -/
def ranks (level : Nat → Nat) (k : Known τ) : Code τ → Bool
  | .done => true
  | .does event next =>
    ranked level k event &&
      match allowed k event with
      | some after => ranks level after next
      | none => false
  | .call c body next => ranks level (c.inside k) body && ranks level (c.after k) next

/-- An event that keeps the levels by what the function knows keeps them by what the
whole check knows. -/
theorem ranked_fills (level : Nat → Nat) {f : Frame τ} {k K after : Known τ}
    (fills : Fills f k K) {event : Event τ} (passed : allowed k event = some after)
    (good : ranked level k event = true) : ranked level K event = true := by
  cases event with
  | make t tag kids =>
    simp only [allowed] at passed
    by_cases under : kids.any k.rooted = true
    · rw [ite_eq_left under] at passed
      cases passed
    · rw [ite_eq_right under] at passed
      cases left_is : gone k.live kids with
      | none => simp [left_is] at passed
      | some left =>
        have lived := gone_mem kids k.live left left_is
        simp only [ranked, List.all_eq_true] at good ⊢
        intro c among
        have one := good c among
        cases known : k.kind c with
        | unknown => simp [known] at one
        | many => simp [known] at one
        | known g =>
          have tells := fills.kinds c (lived c among)
          rw [known] at tells
          rw [tells.known]
          simpa [known] using one
  | put r c =>
    simp only [allowed] at passed
    by_cases fine : (k.live.contains c && !k.rooted c && k.changeable r) = true
    · simp at fine
      obtain ⟨⟨among, _⟩, _⟩ := fine
      simp only [ranked] at good ⊢
      cases told : k.kindOf r with
      | none => simp [told] at good
      | some kd =>
        cases kd with
        | unknown => simp [told] at good
        | many => simp [told] at good
        | known g =>
          obtain ⟨real, knows, tells⟩ := fills.kindOf told
          have same := tells.known
          subst same
          simp only [told] at good
          simp only [knows]
          cases known : k.kind c with
          | unknown => simp [known] at good
          | many => simp [known] at good
          | known inner =>
            have deep := fills.kinds c among
            rw [known] at deep
            rw [deep.known]
            simpa [known] using good
    · rw [ite_eq_right fine] at passed
      cases passed
  | share t r => rfl
  | use r => rfl
  | drop t => rfl
  | look v r part told => rfl
  | close v => rfl
  | take t r i told => rfl
  | freeze t => rfl
  | forget r => rfl
  | narrow r tag => rfl

theorem rankedAll_append (level : Nat → Nat) :
    ∀ (first second : List (Event τ)) (k mid : Known τ), rankedAll level k first = true →
      allowedAll k first = some mid → rankedAll level mid second = true →
      rankedAll level k (first ++ second) = true
  | [], _, _, _, _, ran, good => by
    simp only [allowedAll, Option.some.injEq] at ran
    subst ran
    exact good
  | event :: rest, second, k, mid, kept, ran, good => by
    simp only [rankedAll, Bool.and_eq_true] at kept
    simp only [allowedAll] at ran
    cases stepped : allowed k event with
    | none => simp [stepped] at ran
    | some after =>
      simp only [stepped, Option.bind] at ran kept
      simp only [List.cons_append, rankedAll, kept.1, stepped, Bool.true_and]
      exact rankedAll_append level rest second after mid kept.2 ran good

/-- Code that keeps the levels function by function keeps them in the whole run. -/
theorem ranks_fills (level : Nat → Nat) (code : Code τ) :
    ∀ {f : Frame τ} {k last K : Known τ}, Fills f k K → passes f k code = some last →
      ranks level k code = true → rankedAll level K code.flat = true := by
  induction code with
  | done =>
    intro f k last K _ _ _
    rfl
  | does event next further =>
    intro f k last K fills passed good
    simp only [passes] at passed
    by_cases lets : f.lets k event = true
    · simp only [lets, ite_true] at passed
      cases stepped : allowed k event with
      | none => simp [stepped] at passed
      | some after =>
        simp only [stepped] at passed
        simp only [ranks, stepped, Bool.and_eq_true] at good
        obtain ⟨mid, went, fills_mid, _⟩ := step_fills fills event lets stepped
        have first := ranked_fills level fills stepped good.1
        have rest := further fills_mid passed good.2
        simp [Code.flat, rankedAll, first, went, rest]
    · simp [lets] at passed
  | call c body next inner further =>
    intro f k last K fills passed good
    simp only [passes] at passed
    by_cases fine : c.fine f k = true
    · simp only [fine, ite_true] at passed
      cases ran_in : passes (c.frame f k) (c.inside k) body with
      | none => simp [ran_in] at passed
      | some out =>
        simp only [ran_in] at passed
        by_cases ends : c.ends k out = true
        · simp only [ends, ite_true] at passed
          simp only [ranks, Bool.and_eq_true] at good
          have entered := c.enters fills (c.fine_is fine)
          obtain ⟨mid, ran_body, ended, stays_body⟩ := passes_fills body entered ran_in
          obtain ⟨fills_after, _⟩ :=
            c.leaves fills (c.fine_is fine) ended stays_body (c.ends_is ends)
          have first := inner entered ran_in good.1
          have rest := further fills_after passed good.2
          exact rankedAll_append level _ _ _ _ first ran_body rest
        · simp [ends] at passed
    · simp [fine] at passed

/-- The claim about what is left: when every function of a program passes its own check
and keeps the levels of the classes, and the function the program starts with holds
nothing at its end, no block is alive at the end of the whole run. -/
theorem framed_is_empty (level : Nat → Nat) (code : Code τ) (may : List Nat) (last : Known τ)
    (passed : passes (Frame.top may) Known.initial code = some last)
    (good : ranks level Known.initial code = true) (none_left : last.live = []) :
    match Heap.initial.run code.flat with
    | .on final => ∀ b, final.alive b = false
    | _ => True := by
  obtain ⟨real, ran, same⟩ := framed_is_allowed code may last passed
  have kept := ranks_fills level code (initial_fills may) passed good
  have empty : real.live = [] := by
    apply List.eq_nil_iff_forall_not_mem.mpr
    intro t among
    have inside := (same t).mp among
    rw [none_left] at inside
    simp at inside
  exact shared_is_empty level code.flat real ran kept empty

/-! Examples: the check of the functions lets the good programs pass and refuses the bad
ones, and the events of the bad ones, with the calls opened, really touch a block that is
not alive. -/

/-- Events of the function itself, and what follows. -/
def Code.after (events : List (Event Nat)) (next : Code Nat) : Code Nat :=
  events.foldr .does next

/-- The program passes the check, function by function; the function it starts with may
change the soft blocks of the classes `may`. -/
def framed (may : List Nat) (code : Code Nat) : Bool :=
  (passes (Frame.top may) Known.initial code).isSome

/-- A look at the notes of a service, as a callee is told of it. -/
def notesSeen : View := ⟨false, [], .known notes⟩

/-- `add(notes, note)`: the callee puts the note into the notes it was shown, and says
that it changes notes. -/
def addedInCall : Code Nat :=
  .after [.make 0 notes [], .make 2 note [], .look 9 (.held 0) none (.known notes)] <|
    .call ⟨[(2, .known note)], [], [(9, notesSeen)], [], [], [2]⟩
      (.after [.put (.seen 9) 2] .done) <|
    .after [.close 9, .drop 0] .done

/-- `const first = red.entries[0]; clear(blue); print(first.text);`: the caller keeps a
look into notes over a call that says it changes notes. -/
def clearedInCall : Code Nat :=
  .after [.make 0 notes [], .share 1 (.held 0), .make 2 note [], .put (.held 0) 2,
      .look 8 (.held 0) (some 0) (.known note), .look 9 (.held 1) none (.known notes)] <|
    .call ⟨[], [], [(9, notesSeen)], [], [], [2]⟩
      (.after [.take 3 (.seen 9) 0 (.known note), .drop 3] .done) <|
    .after [.use (.seen 8)] .done

/-- The same, and the signature of the callee does not say that it changes notes: the
callee itself does not pass. -/
def clearedInSilence : Code Nat :=
  .after [.make 0 notes [], .share 1 (.held 0), .make 2 note [], .put (.held 0) 2,
      .look 8 (.held 0) (some 0) (.known note), .look 9 (.held 1) none (.known notes)] <|
    .call ⟨[], [], [(9, notesSeen)], [], [], []⟩
      (.after [.take 3 (.seen 9) 0 (.known note), .drop 3] .done) <|
    .after [.use (.seen 8)] .done

/-- `const first = red.entries[0]; count(blue); print(first.text);`: a callee that only
reads leaves the look of the caller alone. -/
def readInCall : Code Nat :=
  .after [.make 0 notes [], .share 1 (.held 0), .make 2 note [], .put (.held 0) 2,
      .look 8 (.held 0) (some 0) (.known note), .look 9 (.held 1) none (.known notes)] <|
    .call ⟨[], [], [(9, notesSeen)], [], [], []⟩
      (.after [.look 7 (.seen 9) (some 0) (.known note), .use (.seen 7), .close 7] .done) <|
    .after [.use (.seen 8), .close 8, .close 9, .drop 0, .drop 1] .done

/-- `fill(names, text)`: a list that is being filled is lent, and the callee fills it. -/
def filledInCall : Code Nat :=
  .after [.make 1 names [], .make 0 text []] <|
    .call ⟨[(0, .known text)], [(1, .known names)], [], [], [], []⟩
      (.after [.put (.held 1) 0] .done) <|
    .after [.freeze 1, .drop 1] .done

/-- The callee lets go of a list that was only lent to it. -/
def droppedInCall : Code Nat :=
  .after [.make 1 names []] <|
    .call ⟨[], [(1, .known names)], [], [], [], []⟩ (.after [.drop 1] .done) <|
    .after [.use (.held 1)] .done

/-- A list is lent while a look of the caller goes under it. -/
def lentUnderLook : Code Nat :=
  .after [.make 0 text [], .make 1 names [0], .look 8 (.held 1) (some 0) (.known text)] <|
    .call ⟨[], [(1, .known names)], [], [], [], []⟩
      (.after [.take 3 (.held 1) 0 (.known text), .drop 3] .done) <|
    .after [.use (.seen 8)] .done

/-- `const made = create();`: the callee gives a new holder back. -/
def madeInCall : Code Nat :=
  .call ⟨[], [], [], [(5, .known note)], [], []⟩ (.after [.make 5 note []] .done) <|
    .after [.use (.held 5), .drop 5] .done

/-- `const first = find(notes); print(first.text);`: the callee gives a look back; the
caller is told that it passes notes. -/
def foundInCall : Code Nat :=
  .after [.make 0 notes [], .make 2 note [], .put (.held 0) 2,
      .look 9 (.held 0) none (.known notes)] <|
    .call ⟨[], [], [(9, notesSeen)], [], [(7, ⟨false, [2], .known note⟩, 9)], []⟩
      (.after [.look 7 (.seen 9) (some 0) (.known note)] .done) <|
    .after [.use (.seen 7), .close 7, .close 9, .drop 0] .done

/-- `const first = find(notes); notes.clear(); print(first.text);`: the look that was given
back is kept over a change of the notes. -/
def foundThenCleared : Code Nat :=
  .after [.make 0 notes [], .make 2 note [], .put (.held 0) 2,
      .look 9 (.held 0) none (.known notes)] <|
    .call ⟨[], [], [(9, notesSeen)], [], [(7, ⟨false, [2], .known note⟩, 9)], []⟩
      (.after [.look 7 (.seen 9) (some 0) (.known note)] .done) <|
    .after [.take 3 (.held 0) 0 (.known note), .drop 3, .use (.seen 7)] .done

/-- The same, and the signature hides that the look passes notes: the callee does not
end as its signature says. -/
def foundInSilence : Code Nat :=
  .after [.make 0 notes [], .make 2 note [], .put (.held 0) 2,
      .look 9 (.held 0) none (.known notes)] <|
    .call ⟨[], [], [(9, notesSeen)], [], [(7, ⟨false, [], .known note⟩, 9)], []⟩
      (.after [.look 7 (.seen 9) (some 0) (.known note)] .done) <|
    .after [.take 3 (.held 0) 0 (.known note), .drop 3, .use (.seen 7)] .done

/-- A call in a call: `handle` is shown the notes and calls `add`. Both say that they
change notes. -/
def addedTwoDeep (outer : List Nat) : Code Nat :=
  .after [.make 0 notes [], .make 2 note [], .look 9 (.held 0) none (.known notes)] <|
    .call ⟨[(2, .known note)], [], [(9, notesSeen)], [], [], outer⟩
      (.call ⟨[(2, .known note)], [], [(9, notesSeen)], [], [], [2]⟩
        (.after [.put (.seen 9) 2] .done) .done) <|
    .after [.close 9, .drop 0] .done

/-- `register(service)`: a service of a known class is passed where a `Shareable` is
asked; the callee takes two more holders of it and never learns its class. -/
def sharedInCall : Code Nat :=
  .after [.make 0 notes [], .make 1 service [0], .make 3 table []] <|
    .call ⟨[(1, .many)], [(3, .known table)], [], [], [], []⟩
      (.after [.share 4 (.held 1), .put (.held 3) 4, .put (.held 3) 1] .done) <|
    .after [.drop 3] .done

/-- A list that is being filled is passed where a `Shareable` is asked. -/
def soleAsShareable : Code Nat :=
  .after [.make 1 names [], .make 3 table []] <|
    .call ⟨[(1, .many)], [(3, .known table)], [], [], [], []⟩
      (.after [.share 4 (.held 1), .put (.held 3) 4, .put (.held 3) 1] .done) <|
    .after [.drop 3] .done

/-- `service.add(note)`: the method is shown the service, which holds its `Shared` notes,
and puts the note into them. The handler that calls it says that it changes notes too. -/
def serviceAdds : Code Nat :=
  .after [.make 0 notes [], .make 1 service [0], .make 2 note [],
      .look 9 (.held 1) none (.known service)] <|
    .call ⟨[(2, .known note)], [], [(9, ⟨false, [], .known service⟩)], [], [], [2]⟩
      (.after [.look 8 (.seen 9) (some 0) (.known notes), .put (.seen 8) 2, .close 8] .done) <|
    .after [.close 9, .drop 1] .done

/-- `const first = service.first(); service.remove(); print(first.text);`: a look into the
notes of the service is kept over a method that changes them. -/
def serviceRemovesUnderLook : Code Nat :=
  .after [.make 2 note [], .make 0 notes [2], .make 1 service [0],
      .look 9 (.held 1) none (.known service), .look 6 (.seen 9) (some 0) (.known notes),
      .look 7 (.seen 6) (some 0) (.known note), .close 6] <|
    .call ⟨[], [], [(9, ⟨false, [], .known service⟩)], [], [], [2]⟩
      (.after [.look 8 (.seen 9) (some 0) (.known notes), .take 3 (.seen 8) 0 (.known note),
        .drop 3, .close 8] .done) <|
    .after [.use (.seen 7)] .done

example : framed [2] addedInCall = true := by native_decide
example : framed [2] serviceAdds = true := by native_decide
example : left serviceAdds.flat = some 0 := by native_decide
example : ranks levels Known.initial serviceAdds = true := by native_decide
example : framed [2] serviceRemovesUnderLook = false := by native_decide
example : breaks serviceRemovesUnderLook.flat = true := by native_decide
example : accepts addedInCall.flat = true := by native_decide
example : left addedInCall.flat = some 0 := by native_decide
example : framed [2] clearedInCall = false := by native_decide
example : breaks clearedInCall.flat = true := by native_decide
example : framed [2] clearedInSilence = false := by native_decide
example : framed [2] readInCall = true := by native_decide
example : breaks readInCall.flat = false := by native_decide
example : left readInCall.flat = some 0 := by native_decide
example : framed [] filledInCall = true := by native_decide
example : left filledInCall.flat = some 0 := by native_decide
example : framed [] droppedInCall = false := by native_decide
example : breaks droppedInCall.flat = true := by native_decide
example : framed [] lentUnderLook = false := by native_decide
example : breaks lentUnderLook.flat = true := by native_decide
example : framed [] madeInCall = true := by native_decide
example : left madeInCall.flat = some 0 := by native_decide
example : framed [2] foundInCall = true := by native_decide
example : left foundInCall.flat = some 0 := by native_decide
example : framed [2] foundThenCleared = false := by native_decide
example : breaks foundThenCleared.flat = true := by native_decide
example : framed [2] foundInSilence = false := by native_decide
example : framed [2] (addedTwoDeep [2]) = true := by native_decide
example : left (addedTwoDeep [2]).flat = some 0 := by native_decide
example : framed [2] (addedTwoDeep []) = false := by native_decide
example : framed [] sharedInCall = true := by native_decide
example : left sharedInCall.flat = some 0 := by native_decide
example : framed [] soleAsShareable = false := by native_decide
example : ranks levels Known.initial addedInCall = true := by native_decide
example : ranks levels Known.initial readInCall = true := by native_decide
example : ranks levels Known.initial (addedTwoDeep [2]) = true := by native_decide
example : ranks levels Known.initial sharedInCall = false := by native_decide

end Tz.Ledger.Shares

#print axioms Tz.Ledger.Shares.framed_is_safe
#print axioms Tz.Ledger.Shares.framed_is_empty
