/-!
Facts about numbers and lengths, as the compiler keeps them to prove that an index is inside
an array (`compiler/semantic/flow`, bound rules).

A fact says that one term is above another by at least some room: `upper - lower >= room`.
A term is zero, the value of a whole variable, the length of an array or the sum of two terms.
From two facts with a common term a third one follows. A sum is above its first part by as
much as its second part is above zero. The check derives nothing in any other way.

Numbers here do not wrap. The compiler promises the same: an overflow of a whole number is an
error of the build.
-/

namespace Tz.Bounds

/-- What a fact speaks about. -/
inductive Term where
  | zero
  | value (x : Nat)
  | length (a : Nat)
  /-- `first + second`, as in `values[index + half]`. -/
  | sum (first second : Term)
  deriving Repr, DecidableEq

/-- `upper - lower >= room`. -/
structure Edge where
  upper : Term
  lower : Term
  room : Int
  deriving Repr, DecidableEq

abbrev Facts := List Edge

/-- The values of the whole variables and the lengths of the arrays at some moment. -/
structure State where
  values : Nat → Int
  lengths : Nat → Nat

/-- What a term is worth. -/
def State.of (s : State) : Term → Int
  | .zero => 0
  | .value x => s.values x
  | .length a => (s.lengths a : Int)
  | .sum first second => s.of first + s.of second

/-- The fact is true now. -/
def Edge.Holds (s : State) (e : Edge) : Prop :=
  s.of e.upper - s.of e.lower ≥ e.room

/-- Every fact is true now. -/
def Sat (s : State) (facts : Facts) : Prop :=
  ∀ e ∈ facts, e.Holds s

theorem sat_nil (s : State) : Sat s [] := by
  intro e inside
  cases inside

theorem sat_append {s : State} {first second : Facts} :
    Sat s (first ++ second) ↔ Sat s first ∧ Sat s second := by
  constructor
  · intro all
    exact ⟨fun e inside => all e (List.mem_append.mpr (Or.inl inside)),
      fun e inside => all e (List.mem_append.mpr (Or.inr inside))⟩
  · intro both e inside
    cases List.mem_append.mp inside with
    | inl left => exact both.1 e left
    | inr right => exact both.2 e right

/-- A length is never below zero: the fact that the check adds by itself. -/
def natural : Term → Facts
  | .length a => [⟨.length a, .zero, 0⟩]
  | .sum first second => natural first ++ natural second
  | _ => []

theorem natural_holds (s : State) (t : Term) : Sat s (natural t) := by
  induction t with
  | zero => exact sat_nil s
  | value x => exact sat_nil s
  | length a =>
    intro e inside
    simp only [natural, List.mem_singleton] at inside
    subst inside
    simp only [Edge.Holds, State.of]
    omega
  | sum first second one other => exact sat_append.mpr ⟨one, other⟩

/-- The facts about lengths that go with the given ones. -/
def naturals (facts : Facts) : Facts :=
  facts.flatMap fun e => natural e.upper ++ natural e.lower

theorem naturals_hold (s : State) (facts : Facts) : Sat s (naturals facts) := by
  intro e inside
  simp only [naturals, List.mem_flatMap] at inside
  obtain ⟨source, _, found⟩ := inside
  cases List.mem_append.mp found with
  | inl left => exact natural_holds s source.upper e left
  | inr right => exact natural_holds s source.lower e right

/-- How far above the start a term is known to be. -/
abbrev Reached := List (Term × Int)

/-- Every entry is true: the term is above the start by at least that much. -/
def Valid (s : State) (start : Term) (reached : Reached) : Prop :=
  ∀ r ∈ reached, s.of r.1 - s.of start ≥ r.2

/-- The newest entry of a term: it is the best one, see `relax`. -/
def known (reached : Reached) (t : Term) : Option Int :=
  (reached.find? fun r => decide (r.1 = t)).map (·.2)

theorem known_valid {s : State} {start : Term} {reached : Reached} {t : Term} {d : Int}
    (valid : Valid s start reached) (found : known reached t = some d) :
    s.of t - s.of start ≥ d := by
  simp only [known, Option.map_eq_some_iff] at found
  obtain ⟨r, first, same⟩ := found
  have inside := List.mem_of_find?_eq_some first
  have named := List.find?_some first
  simp only [decide_eq_true_eq] at named
  have at_least := valid r inside
  rw [named] at at_least
  omega

/-- One fact carries what is known about its lower term to its upper term. -/
def relax (reached : Reached) (e : Edge) : Reached :=
  match known reached e.lower with
  | none => reached
  | some d =>
    match known reached e.upper with
    | none => (e.upper, d + e.room) :: reached
    | some old => if old < d + e.room then (e.upper, d + e.room) :: reached else reached

theorem relax_valid {s : State} {start : Term} {reached : Reached} {e : Edge}
    (valid : Valid s start reached) (holds : e.Holds s) :
    Valid s start (relax reached e) := by
  unfold relax
  cases below : known reached e.lower with
  | none => exact valid
  | some d =>
    have low := known_valid valid below
    have added : Valid s start ((e.upper, d + e.room) :: reached) := by
      intro r inside
      cases List.mem_cons.mp inside with
      | inl new =>
        subst new
        simp only [Edge.Holds] at holds
        show s.of e.upper - s.of start ≥ d + e.room
        omega
      | inr old => exact valid r old
    cases above : known reached e.upper with
    | none => exact added
    | some old =>
      simp only
      split
      · exact added
      · exact valid

/-- Every fact once. -/
def round (edges : Facts) (reached : Reached) : Reached :=
  edges.foldl relax reached

theorem round_valid {s : State} {start : Term} :
    ∀ {edges : Facts} {reached : Reached},
      Sat s edges → Valid s start reached → Valid s start (round edges reached) := by
  intro edges
  induction edges with
  | nil => intro reached _ valid; exact valid
  | cons e rest again =>
    intro reached all valid
    have first : e.Holds s := all e (List.mem_cons_self ..)
    have others : Sat s rest := fun x inside => all x (List.mem_cons_of_mem _ inside)
    exact again others (relax_valid valid first)

/-- As many rounds as asked. -/
def rounds : Nat → Facts → Reached → Reached
  | 0, _, reached => reached
  | count + 1, edges, reached => rounds count edges (round edges reached)

theorem rounds_valid {s : State} {start : Term} {edges : Facts} (all : Sat s edges) :
    ∀ (count : Nat) {reached : Reached},
      Valid s start reached → Valid s start (rounds count edges reached) := by
  intro count
  induction count with
  | zero => intro reached valid; exact valid
  | succ count again =>
    intro reached valid
    exact again (round_valid all valid)

/-- The most room that the facts give between two terms, when they give any. -/
def roomOf (edges : Facts) (lower upper : Term) : Option Int :=
  known (rounds (edges.length + 1) edges [(lower, 0)]) upper

theorem roomOf_sound {s : State} {edges : Facts} {lower upper : Term} {d : Int}
    (all : Sat s edges) (found : roomOf edges lower upper = some d) :
    s.of upper - s.of lower ≥ d := by
  have start : Valid s lower [(lower, 0)] := by
    intro r inside
    simp only [List.mem_singleton] at inside
    subst inside
    show s.of lower - s.of lower ≥ 0
    omega
  exact known_valid (rounds_valid all _ start) found

/-- A sum with its two parts. -/
structure Parts where
  whole : Term
  first : Term
  second : Term

/-- The parts are worth the whole. -/
def Parts.Adds (s : State) (p : Parts) : Prop :=
  s.of p.whole = s.of p.first + s.of p.second

/-- The sums inside a term, each both ways round. -/
def partsOf : Term → List Parts
  | .sum first second =>
    ⟨.sum first second, first, second⟩ :: ⟨.sum first second, second, first⟩ ::
      (partsOf first ++ partsOf second)
  | _ => []

theorem partsOf_add (s : State) (t : Term) : ∀ p ∈ partsOf t, p.Adds s := by
  induction t with
  | zero => intro p inside; cases inside
  | value x => intro p inside; cases inside
  | length a => intro p inside; cases inside
  | sum first second one other =>
    intro p inside
    simp only [partsOf, List.mem_cons, List.mem_append] at inside
    rcases inside with same | same | deeper | deeper
    · subst same; simp only [Parts.Adds, State.of]
    · subst same; simp only [Parts.Adds, State.of]; omega
    · exact one p deeper
    · exact other p deeper

/-- The sums that the facts speak about. -/
def partsIn (facts : Facts) : List Parts :=
  facts.flatMap fun e => partsOf e.upper ++ partsOf e.lower

theorem partsIn_add (s : State) (facts : Facts) : ∀ p ∈ partsIn facts, p.Adds s := by
  intro p inside
  simp only [partsIn, List.mem_flatMap] at inside
  obtain ⟨source, _, found⟩ := inside
  cases List.mem_append.mp found with
  | inl left => exact partsOf_add s source.upper p left
  | inr right => exact partsOf_add s source.lower p right

/-- What a sum gives: it is above its first part by as much as the second part is known to
be above zero, and below it by as much as the second part is known to be below zero. -/
def sumEdges (edges : Facts) (p : Parts) : Facts :=
  (match roomOf edges .zero p.second with
    | some d => [⟨p.whole, p.first, d⟩]
    | none => []) ++
  (match roomOf edges p.second .zero with
    | some d => [⟨p.first, p.whole, d⟩]
    | none => [])

theorem sumEdges_hold {s : State} {edges : Facts} {p : Parts}
    (all : Sat s edges) (adds : p.Adds s) : Sat s (sumEdges edges p) := by
  simp only [Parts.Adds] at adds
  refine sat_append.mpr ⟨?_, ?_⟩
  · cases above : roomOf edges .zero p.second with
    | none => exact sat_nil s
    | some d =>
      have far := roomOf_sound all above
      simp only [State.of] at far
      intro e inside
      simp only [List.mem_singleton] at inside
      subst inside
      simp only [Edge.Holds]
      omega
  · cases below : roomOf edges p.second .zero with
    | none => exact sat_nil s
    | some d =>
      have far := roomOf_sound all below
      simp only [State.of] at far
      intro e inside
      simp only [List.mem_singleton] at inside
      subst inside
      simp only [Edge.Holds]
      omega

/-- Everything the check may use: the known facts, what is true of every length and what the
sums give. -/
def closed (facts : Facts) (e : Edge) : Facts :=
  let base := facts ++ naturals (e :: facts)
  base ++ (partsIn (e :: facts)).flatMap (sumEdges base)

theorem closed_holds {s : State} {facts : Facts} (e : Edge) (all : Sat s facts) :
    Sat s (closed facts e) := by
  have base : Sat s (facts ++ naturals (e :: facts)) :=
    sat_append.mpr ⟨all, naturals_hold s _⟩
  refine sat_append.mpr ⟨base, ?_⟩
  intro made inside
  simp only [List.mem_flatMap] at inside
  obtain ⟨p, known, found⟩ := inside
  exact sumEdges_hold base (partsIn_add s _ p known) made found

/-- The check: the fact follows from the known ones. -/
def proves (facts : Facts) (e : Edge) : Bool :=
  match roomOf (closed facts e) e.lower e.upper with
  | some d => decide (e.room ≤ d)
  | none => false

/-- What the check derives is true whenever the known facts are. -/
theorem proves_sound {s : State} {facts : Facts} {e : Edge}
    (all : Sat s facts) (proved : proves facts e = true) : e.Holds s := by
  unfold proves at proved
  cases found : roomOf (closed facts e) e.lower e.upper with
  | none => simp [found] at proved
  | some d =>
    simp only [found, decide_eq_true_eq] at proved
    have far := roomOf_sound (closed_holds e all) found
    simp only [Edge.Holds]
    omega

/-- Every fact of the list follows from the known ones. -/
def provesAll (facts wanted : Facts) : Bool :=
  wanted.all (proves facts)

theorem provesAll_sound {s : State} {facts wanted : Facts}
    (all : Sat s facts) (proved : provesAll facts wanted = true) : Sat s wanted := by
  intro e inside
  simp only [provesAll, List.all_eq_true] at proved
  exact proves_sound all (proved e inside)

end Tz.Bounds
