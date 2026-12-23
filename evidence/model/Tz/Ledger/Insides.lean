/-!
Values with a count that hold other values.

A value with a count is one block that many may hold. Such a value cannot be changed once it
is made, and what it holds is put into it when it is made: texts, and other values with a
count. The block holds each of them as a holder does, and lets them go when its own count
comes to nothing.

The check of the ledger knows no counts and does not look inside such a value. It sees every
holder as an owner of its own. A value that is put into a new one is given away, a read of
what a value holds is a read through the holder of that value, and a value taken out of
another one is a new owner. This file proves that this is enough: when the holders are used
as owners may be used and none is left at the end, no block is touched after it was freed,
no block is freed twice, and no block is alive at the end; neither the values the program
holds, nor the values and the texts inside them.

A text inside a value has no count in the program: the value owns it. Here it is a block
that nothing but the value holds, which is the same thing. A copy of such a text is a read
of it and a new value.
-/

namespace Tz.Ledger.Insides

variable {τ : Type} [DecidableEq τ]

/-- What the code does with the holders. A holder has a name of the type `τ`: a number, or
the block that tells it to the ledger. -/
inductive Event (τ : Type) where
  /-- A new value is made of what the holders `kids` hold: they move into it, and `t` is
  its first holder. -/
  | make (t : τ) (kids : List τ)
  /-- The holder `s` is copied: the count goes up, `t` is a new holder. -/
  | share (t s : τ)
  /-- What the part `i` of the value of `s` holds gets a new holder `t`: its count goes
  up. -/
  | pick (t s : τ) (i : Nat)
  /-- The value is read through the holder `t`. -/
  | use (t : τ)
  /-- What the part `i` of the value of `t` holds is read. -/
  | look (t : τ) (i : Nat)
  /-- The holder `t` lets go: the count goes down, and at nothing the block is freed and
  lets go of all it holds. -/
  | drop (t : τ)
  deriving Repr

/-- The real memory: the blocks with their counts and with what each holds, and the block
each holder has. The machine does not know which holders live. -/
structure Heap (τ : Type) where
  alive : Nat → Bool
  count : Nat → Nat
  /-- What the block holds, part by part. -/
  kids : Nat → List Nat
  next : Nat
  held : τ → Option Nat

def Heap.initial : Heap τ :=
  { alive := fun _ => false, count := fun _ => 0, kids := fun _ => [], next := 0,
    held := fun _ => none }

/-- Lets go of the blocks one after another. -/
def letGoAll (one : Nat → Heap τ → Option (Heap τ)) : List Nat → Heap τ → Option (Heap τ)
  | [], h => some h
  | b :: rest, h =>
    match one b h with
    | some after => letGoAll one rest after
    | none => none

/-- One holder of the block lets go: the count goes down, and at nothing the block is freed
and lets go of all it holds. `none` is a memory error: the block is not alive. The first
number bounds how deep the freeing goes. -/
def letGo : Nat → Nat → Heap τ → Option (Heap τ)
  | 0, _, _ => none
  | fuel + 1, b, h =>
    if h.alive b then
      if h.count b ≤ 1 then
        letGoAll (letGo fuel) (h.kids b)
          { h with
            alive := fun x => x != b && h.alive x
            count := fun x => if x = b then 0 else h.count x }
      else some { h with count := fun x => if x = b then h.count b - 1 else h.count x }
    else none

/-- The holders give up what they hold, one after another: the blocks they held, and the
memory after it. `none`: a holder holds nothing. -/
def Heap.moved (h : Heap τ) : List τ → Option (List Nat × Heap τ)
  | [] => some ([], h)
  | k :: rest =>
    match h.held k with
    | some b =>
      match ({ h with held := fun x => if x = k then none else h.held x }).moved rest with
      | some (blocks, after) => some (b :: blocks, after)
      | none => none
    | none => none

/-- What a step came to. -/
inductive Went (τ : Type) where
  /-- A memory error: a block is touched when it is not alive. -/
  | error
  /-- The program stops, as after a read of a part the value does not have. -/
  | stopped
  | on (h : Heap τ)

/-- The holder `t` gets the block `b`, whose count goes up. -/
def Heap.joined (h : Heap τ) (t : τ) (b : Nat) : Heap τ :=
  { h with
    count := fun x => if x = b then h.count b + 1 else h.count x
    held := fun x => if x = t then some b else h.held x }

/-- One step of the machine. -/
def Heap.step (h : Heap τ) : Event τ → Went τ
  | .make t kids =>
    match h.moved kids with
    | some (blocks, after) =>
      .on
        { alive := fun x => x == after.next || after.alive x
          count := fun x => if x = after.next then 1 else after.count x
          kids := fun x => if x = after.next then blocks else after.kids x
          next := after.next + 1
          held := fun x => if x = t then some after.next else after.held x }
    | none => .error
  | .share t s =>
    match h.held s with
    | some b => if h.alive b then .on (h.joined t b) else .error
    | none => .error
  | .pick t s i =>
    match h.held s with
    | some b =>
      if h.alive b then
        match (h.kids b)[i]? with
        | some k => if h.alive k then .on (h.joined t k) else .error
        | none => .stopped
      else .error
    | none => .error
  | .use t =>
    match h.held t with
    | some b => if h.alive b then .on h else .error
    | none => .error
  | .look t i =>
    match h.held t with
    | some b =>
      if h.alive b then
        match (h.kids b)[i]? with
        | some k => if h.alive k then .on h else .error
        | none => .stopped
      else .error
    | none => .error
  | .drop t =>
    match h.held t with
    | some b =>
      match letGo h.next b { h with held := fun x => if x = t then none else h.held x } with
      | some after => .on after
      | none => .error
    | none => .error

/-- No memory error on the way, and no block alive at the end. -/
def Went.Clean : Went τ → Prop
  | .error => False
  | .stopped => True
  | .on final => ∀ b, final.alive b = false

def Heap.run (h : Heap τ) : List (Event τ) → Went τ
  | [] => .on h
  | event :: rest =>
    match h.step event with
    | .on after => after.run rest
    | .stopped => .stopped
    | .error => .error

/-- The holders that are given away, one after another: the holders that are left.
`none`: one of them does not live, or is given twice. -/
def gone : List τ → List τ → Option (List τ)
  | live, [] => some live
  | live, k :: rest => if live.contains k then gone (live.erase k) rest else none

/-- One step of the check: what it knows is the holders that live, and a holder is used as
an owner may be used. `none`: refused. -/
def owned (live : List τ) : Event τ → Option (List τ)
  | .make t kids =>
    match gone live kids with
    | some left => if left.contains t then none else some (t :: left)
    | none => none
  | .share t s => if live.contains s && !live.contains t then some (t :: live) else none
  | .pick t s _ => if live.contains s && !live.contains t then some (t :: live) else none
  | .use t => if live.contains t then some live else none
  | .look t _ => if live.contains t then some live else none
  | .drop t => if live.contains t then some (live.erase t) else none

def ownedAll (live : List τ) : List (Event τ) → Option (List τ)
  | [] => some live
  | event :: rest => (owned live event).bind fun after => ownedAll after rest

/-! What the alive blocks hold, as one list. -/

/-- What the alive blocks of the list hold. -/
def links (alive : Nat → Bool) (kids : Nat → List Nat) (blocks : List Nat) : List Nat :=
  (blocks.filter alive).flatMap kids

/-- What the alive blocks hold: a block is in the list once for each time it is held. -/
def Heap.edges (h : Heap τ) : List Nat := links h.alive h.kids (List.range h.next)

theorem links_cons (alive : Nat → Bool) (kids : Nat → List Nat) (a : Nat) (rest : List Nat) :
    links alive kids (a :: rest) =
      if alive a then kids a ++ links alive kids rest else links alive kids rest := by
  by_cases lives : alive a = true <;> simp [links, lives]

theorem links_append (alive : Nat → Bool) (kids : Nat → List Nat) (first second : List Nat) :
    links alive kids (first ++ second) = links alive kids first ++ links alive kids second := by
  simp [links, List.filter_append, List.flatMap_append]

theorem links_same {alive other : Nat → Bool} {kids others : Nat → List Nat} :
    ∀ (blocks : List Nat), (∀ x ∈ blocks, other x = alive x ∧ others x = kids x) →
      links other others blocks = links alive kids blocks
  | [], _ => rfl
  | a :: rest, same => by
    have here := same a (by simp)
    have further := links_same rest (fun x among => same x (by simp [among]))
    rw [links_cons, links_cons, here.1, here.2, further]

theorem links_mem {alive : Nat → Bool} {kids : Nat → List Nat} {b : Nat} :
    ∀ {blocks : List Nat}, b ∈ links alive kids blocks →
      ∃ p, p ∈ blocks ∧ alive p = true ∧ b ∈ kids p := by
  intro blocks among
  simp only [links, List.mem_flatMap, List.mem_filter] at among
  obtain ⟨p, ⟨inside, lives⟩, held⟩ := among
  exact ⟨p, inside, lives, held⟩

theorem mem_links {alive : Nat → Bool} {kids : Nat → List Nat} {b p : Nat} {blocks : List Nat}
    (inside : p ∈ blocks) (lives : alive p = true) (held : b ∈ kids p) :
    b ∈ links alive kids blocks := by
  simp only [links, List.mem_flatMap, List.mem_filter]
  exact ⟨p, ⟨inside, lives⟩, held⟩

/-- A block dies: what the alive blocks hold is less by what it held. -/
theorem links_killed (alive : Nat → Bool) (kids : Nat → List Nat) (p k : Nat) :
    ∀ (blocks : List Nat), blocks.Nodup → p ∈ blocks → alive p = true →
      (links (fun x => x != p && alive x) kids blocks).count k + (kids p).count k =
        (links alive kids blocks).count k
  | [], _, among, _ => by simp at among
  | a :: rest, distinct, among, lives => by
    have apart := List.nodup_cons.mp distinct
    by_cases here : a = p
    · subst here
      have same : links (fun x => x != a && alive x) kids rest = links alive kids rest := by
        apply links_same
        intro x inside
        have other : x ≠ a := fun equal => apart.1 (equal ▸ inside)
        simp [other]
      rw [links_cons, links_cons, same]
      simp [lives, List.count_append]
      omega
    · have inside : p ∈ rest := by
        cases among with
        | head => exact absurd rfl here
        | tail _ further => exact further
      have further := links_killed alive kids p k rest apart.2 inside lives
      rw [links_cons, links_cons]
      by_cases breathes : alive a = true
      · simp [breathes, here, List.count_append]
        omega
      · simp [breathes]
        exact further

/-! The holders of a block. -/

/-- How many of the holders hold the block. -/
def grip (held : τ → Option Nat) (live : List τ) (b : Nat) : Nat :=
  live.countP fun t => held t == some b

omit [DecidableEq τ] in
theorem grip_same {held other : τ → Option Nat} {live : List τ} (b : Nat)
    (same : ∀ t ∈ live, other t = held t) : grip other live b = grip held live b := by
  unfold grip
  apply List.countP_congr
  intro t among
  rw [same t among]

omit [DecidableEq τ] in
theorem grip_pos {held : τ → Option Nat} {live : List τ} {t : τ} {b : Nat} (among : t ∈ live)
    (holds : held t = some b) : 0 < grip held live b := by
  unfold grip
  exact List.countP_pos_iff.mpr ⟨t, among, by simp [holds]⟩

/-- A holder gives up what it holds: the block has one holder less. -/
theorem grip_erased (held : τ → Option Nat) (k : τ) (c b : Nat) :
    ∀ (live : List τ), live.Nodup → k ∈ live → held k = some c →
      grip (fun x => if x = k then none else held x) (live.erase k) b +
        (if c = b then 1 else 0) = grip held live b
  | [], _, among, _ => by simp at among
  | a :: rest, distinct, among, holds => by
    have apart := List.nodup_cons.mp distinct
    by_cases here : a = k
    · subst here
      have same : grip (fun x => if x = a then none else held x) rest b = grip held rest b := by
        apply grip_same
        intro t inside
        have other : t ≠ a := fun equal => apart.1 (equal ▸ inside)
        simp [other]
      have first : (a :: rest).erase a = rest := by simp
      rw [first, same]
      unfold grip
      rw [List.countP_cons]
      by_cases equal : c = b <;> simp [holds, equal]
    · have inside : k ∈ rest := by
        cases among with
        | head => exact absurd rfl here
        | tail _ further => exact further
      have further := grip_erased held k c b rest apart.2 inside holds
      have first : (a :: rest).erase k = a :: rest.erase k := by
        simp [here]
      rw [first]
      unfold grip at further ⊢
      simp only [List.countP_cons, here, ite_false] at further ⊢
      omega

/-! What the check knows and what the memory is. -/

/-- The holders the check knows fit the memory, with a release still owed to each block of
`owed`: the count of a block is the number of the holders that hold it, of the times alive
blocks hold it and of the releases owed to it, and a block lives while its count is not
nothing. A block holds only blocks made before it. -/
structure Fits (live : List τ) (h : Heap τ) (owed : List Nat) : Prop where
  distinct : live.Nodup
  holds : ∀ t ∈ live, ∃ b, h.held t = some b
  count : ∀ b, h.count b = grip h.held live b + h.edges.count b + owed.count b
  alive : ∀ b, h.alive b = decide (0 < h.count b)
  order : ∀ p k, k ∈ h.kids p → k < p
  inside : ∀ b, h.alive b = true → b < h.next

omit [DecidableEq τ] in
theorem Fits.owed_lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed) {b : Nat}
    (among : b ∈ owed) : h.alive b = true := by
  have counted := fits.count b
  have some : 0 < owed.count b := List.count_pos_iff.mpr among
  rw [fits.alive]
  simp
  omega

omit [DecidableEq τ] in
theorem Fits.held_lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed) {t : τ}
    {b : Nat}
    (among : t ∈ live) (holds : h.held t = some b) : h.alive b = true := by
  have counted := fits.count b
  have some := grip_pos among holds
  rw [fits.alive]
  simp
  omega

omit [DecidableEq τ] in
theorem Fits.kid_lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed) {p k : Nat}
    (lives : h.alive p = true) (among : k ∈ h.kids p) : h.alive k = true := by
  have counted := fits.count k
  have linked : k ∈ h.edges :=
    mem_links (List.mem_range.mpr (fits.inside p lives)) lives among
  have some : 0 < h.edges.count k := List.count_pos_iff.mpr linked
  rw [fits.alive]
  simp
  omega

omit [DecidableEq τ] in
/-- The releases that are owed are made: no block is touched when it is not alive, and the
holders fit the memory after it. -/
theorem letGo_fits {live : List τ} :
    ∀ (fuel : Nat) (blocks extra : List Nat) (h : Heap τ), (∀ x ∈ blocks, x < fuel) →
      Fits live h (blocks ++ extra) →
      ∃ after, letGoAll (letGo fuel) blocks h = some after ∧ Fits live after extra := by
  intro fuel
  induction fuel with
  | zero =>
    intro blocks extra h small fits
    cases blocks with
    | nil => exact ⟨h, rfl, by simpa using fits⟩
    | cons b rest => exact absurd (small b (by simp)) (by omega)
  | succ fuel deeper =>
    intro blocks
    induction blocks with
    | nil =>
      intro extra h _ fits
      exact ⟨h, rfl, by simpa using fits⟩
    | cons b rest further =>
      intro extra h small fits
      have lives : h.alive b = true := fits.owed_lives (by simp)
      have below : b < h.next := fits.inside b lives
      have counted := fits.count b
      have owes : ((b :: rest) ++ extra).count b = (rest ++ extra).count b + 1 := by simp
      have small_rest : ∀ x ∈ rest, x < fuel + 1 := fun x among => small x (by simp [among])
      by_cases last : h.count b ≤ 1
      · have killed := fun k =>
          links_killed h.alive h.kids b k (List.range h.next) List.nodup_range
            (List.mem_range.mpr below) lives
        have no_self : (h.kids b).count b = 0 :=
          List.count_eq_zero.mpr fun among => Nat.lt_irrefl _ (fits.order b b among)
        have fits_freed :
            Fits live
              { h with
                alive := fun x => x != b && h.alive x
                count := fun x => if x = b then 0 else h.count x }
              (h.kids b ++ (rest ++ extra)) :=
          { distinct := fits.distinct
            holds := fits.holds
            count := by
              intro x
              have was := fits.count x
              have less := killed x
              show (if x = b then 0 else h.count x) =
                grip h.held live x +
                  (links (fun y => y != b && h.alive y) h.kids (List.range h.next)).count x +
                  (h.kids b ++ (rest ++ extra)).count x
              have whole : h.edges = links h.alive h.kids (List.range h.next) := rfl
              rw [whole] at was counted
              by_cases here : x = b
              · subst here
                have none := killed x
                rw [owes] at counted
                simp only [ite_true, List.count_append] at counted ⊢
                omega
              · have other : ((b :: rest) ++ extra).count x = (rest ++ extra).count x := by
                  simp [Ne.symm here]
                rw [other] at was
                simp only [here, ite_false, List.count_append] at was ⊢
                omega
            alive := by
              intro x
              show (x != b && h.alive x) = decide (0 < if x = b then 0 else h.count x)
              by_cases here : x = b
              · simp [here]
              · simp [here, fits.alive x]
            order := fits.order
            inside := by
              intro x breathes
              have still : (x != b && h.alive x) = true := breathes
              simp at still
              exact fits.inside x still.2 }
        have small_kids : ∀ x ∈ h.kids b, x < fuel := by
          intro x among
          have under := fits.order b x among
          have top := small b (by simp)
          omega
        obtain ⟨mid, ran, fits_mid⟩ := deeper (h.kids b) (rest ++ extra) _ small_kids fits_freed
        obtain ⟨after, ran_rest, fits_after⟩ := further extra mid small_rest fits_mid
        refine ⟨after, ?_, fits_after⟩
        simp only [letGoAll, letGo, lives, last, ite_true]
        rw [ran]
        exact ran_rest
      · have fits_less :
            Fits live { h with count := fun x => if x = b then h.count b - 1 else h.count x }
              (rest ++ extra) :=
          { distinct := fits.distinct
            holds := fits.holds
            count := by
              intro x
              have was := fits.count x
              show (if x = b then h.count b - 1 else h.count x) =
                grip h.held live x + h.edges.count x + (rest ++ extra).count x
              by_cases here : x = b
              · subst here
                rw [owes] at was
                simp only [ite_true]
                omega
              · have other : ((b :: rest) ++ extra).count x = (rest ++ extra).count x := by
                  simp [Ne.symm here]
                rw [other] at was
                simp only [here, ite_false]
                exact was
            alive := by
              intro x
              show h.alive x = decide (0 < if x = b then h.count b - 1 else h.count x)
              by_cases here : x = b
              · subst here
                rw [lives]
                simp
                omega
              · simp [here, fits.alive x]
            order := fits.order
            inside := fits.inside }
        obtain ⟨after, ran_rest, fits_after⟩ := further extra _ small_rest fits_less
        refine ⟨after, ?_, fits_after⟩
        simp only [letGoAll, letGo, lives, last, ite_true, ite_false]
        exact ran_rest

/-- A holder gives up what it holds: a release is owed to the block it held. -/
theorem stash_fits {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed) {k : τ}
    {b : Nat}
    (among : k ∈ live) (holds : h.held k = some b) :
    Fits (live.erase k) { h with held := fun x => if x = k then none else h.held x }
      (owed ++ [b]) :=
  { distinct := fits.distinct.erase k
    holds := by
      intro t inside
      have still := (fits.distinct.mem_erase_iff).mp inside
      obtain ⟨c, has⟩ := fits.holds t still.2
      exact ⟨c, by simp [still.1, has]⟩
    count := by
      intro x
      have was := fits.count x
      have less := grip_erased h.held k b x live fits.distinct among holds
      show h.count x =
        grip (fun y => if y = k then none else h.held y) (live.erase k) x + h.edges.count x +
          (owed ++ [b]).count x
      simp only [List.count_append, List.count_singleton]
      by_cases here : b = x
      · simp [here] at less ⊢
        omega
      · simp [here] at less ⊢
        omega
    alive := fits.alive
    order := fits.order
    inside := fits.inside }

/-- The holders that are given away give up what they hold. -/
theorem moved_fits :
    ∀ (kids live left : List τ) (owed : List Nat) (h : Heap τ), Fits live h owed →
      gone live kids = some left →
      ∃ blocks after, h.moved kids = some (blocks, after) ∧ Fits left after (owed ++ blocks)
  | [], live, left, owed, h, fits, went => by
    simp only [gone, Option.some.injEq] at went
    subst went
    exact ⟨[], h, rfl, by simpa using fits⟩
  | k :: rest, live, left, owed, h, fits, went => by
    unfold gone at went
    by_cases among : live.contains k = true
    · simp only [among, ite_true] at went
      have inside : k ∈ live := by simpa using among
      obtain ⟨b, holds⟩ := fits.holds k inside
      obtain ⟨blocks, after, ran, fits_after⟩ :=
        moved_fits rest (live.erase k) left (owed ++ [b]) _ (stash_fits fits inside holds) went
      refine ⟨b :: blocks, after, ?_, by simpa [List.append_assoc] using fits_after⟩
      simp only [Heap.moved, holds]
      rw [ran]
    · simp at went among
      exact absurd went.1 among

/-- A holder gets a block that is alive: the count of the block goes up. -/
theorem joined_fits {live : List τ} {h : Heap τ} (fits : Fits live h []) {t : τ} {b : Nat}
    (fresh : t ∉ live) (lives : h.alive b = true) : Fits (t :: live) (h.joined t b) [] :=
  { distinct := List.nodup_cons.mpr ⟨fresh, fits.distinct⟩
    holds := by
      intro u among
      by_cases here : u = t
      · exact ⟨b, by simp [Heap.joined, here]⟩
      · have inside : u ∈ live := by
          cases among with
          | head => exact absurd rfl here
          | tail _ further => exact further
        obtain ⟨c, has⟩ := fits.holds u inside
        exact ⟨c, by simp [Heap.joined, here, has]⟩
    count := by
      intro x
      have was := fits.count x
      have same : grip (fun y => if y = t then some b else h.held y) live x = grip h.held live x := by
        apply grip_same
        intro u among
        have other : u ≠ t := fun equal => fresh (equal ▸ among)
        simp [other]
      show (if x = b then h.count b + 1 else h.count x) =
        grip (fun y => if y = t then some b else h.held y) (t :: live) x + h.edges.count x +
          ([] : List Nat).count x
      have first : grip (fun y => if y = t then some b else h.held y) (t :: live) x =
          grip (fun y => if y = t then some b else h.held y) live x + (if b = x then 1 else 0) := by
        unfold grip
        rw [List.countP_cons]
        simp
      rw [first, same]
      by_cases here : x = b
      · subst here
        simp at was ⊢
        omega
      · simp [here, Ne.symm here] at was ⊢
        omega
    alive := by
      intro x
      show h.alive x = decide (0 < if x = b then h.count b + 1 else h.count x)
      by_cases here : x = b
      · subst here
        simp [lives]
      · simp [here, fits.alive x]
    order := fits.order
    inside := fits.inside }

omit [DecidableEq τ] in
/-- The memory with nothing in it fits the check that knows no holder. -/
theorem initial_fits : Fits ([] : List τ) Heap.initial [] :=
  { distinct := List.nodup_nil
    holds := by simp
    count := by simp [Heap.initial, Heap.edges, links, grip]
    alive := by simp [Heap.initial]
    order := by simp [Heap.initial]
    inside := by simp [Heap.initial] }

/-- One step: when the check lets the event pass, the machine makes no memory error, and
the holders fit the memory after it. -/
theorem step_fits {live after : List τ} {h : Heap τ} (fits : Fits live h []) (event : Event τ)
    (passed : owned live event = some after) :
    match h.step event with
    | .error => False
    | .stopped => True
    | .on next => Fits after next [] := by
  cases event with
  | make t kids =>
    simp only [owned] at passed
    cases left_is : gone live kids with
    | none => simp [left_is] at passed
    | some left =>
      simp only [left_is] at passed
      by_cases taken : left.contains t = true
      · simp only [taken, ite_true, reduceCtorEq] at passed
      · simp only [taken, Bool.false_eq_true, ite_false, Option.some.injEq] at passed
        subst passed
        have fresh : t ∉ left := by simpa using taken
        obtain ⟨blocks, mid, ran, fits_mid⟩ := moved_fits kids live left [] h fits left_is
        simp only [List.nil_append] at fits_mid
        simp only [Heap.step, ran]
        have dead : mid.alive mid.next = false := by
          cases lives : mid.alive mid.next with
          | false => rfl
          | true => exact absurd (fits_mid.inside _ lives) (Nat.lt_irrefl _)
        have empty : mid.count mid.next = 0 := by
          have told := fits_mid.alive mid.next
          rw [dead] at told
          simp at told
          exact told
        have none := fits_mid.count mid.next
        rw [empty] at none
        have small : ∀ b ∈ blocks, b < mid.next := fun b among =>
          fits_mid.inside b (fits_mid.owed_lives among)
        have grown : ∀ x,
            (links (fun y => y == mid.next || mid.alive y)
              (fun y => if y = mid.next then blocks else mid.kids y)
              (List.range (mid.next + 1))).count x = mid.edges.count x + blocks.count x := by
          intro x
          have before :
              links (fun y => y == mid.next || mid.alive y)
                (fun y => if y = mid.next then blocks else mid.kids y) (List.range mid.next) =
                mid.edges := by
            apply links_same
            intro y among
            have under : y < mid.next := List.mem_range.mp among
            have other : y ≠ mid.next := by omega
            simp [other]
          rw [List.range_succ, links_append, before, links_cons]
          simp [links, List.count_append]
        exact
          { distinct := List.nodup_cons.mpr ⟨fresh, fits_mid.distinct⟩
            holds := by
              intro u among
              by_cases here : u = t
              · exact ⟨mid.next, by simp [here]⟩
              · have inside : u ∈ left := by
                  cases among with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                obtain ⟨c, has⟩ := fits_mid.holds u inside
                exact ⟨c, by simp [here, has]⟩
            count := by
              intro x
              have was := fits_mid.count x
              have more := grown x
              have same : grip (fun y => if y = t then some mid.next else mid.held y) left x =
                  grip mid.held left x := by
                apply grip_same
                intro u among
                have other : u ≠ t := fun equal => fresh (equal ▸ among)
                simp [other]
              have first : grip (fun y => if y = t then some mid.next else mid.held y) (t :: left) x =
                  grip (fun y => if y = t then some mid.next else mid.held y) left x +
                    (if mid.next = x then 1 else 0) := by
                unfold grip
                rw [List.countP_cons]
                simp
              show (if x = mid.next then 1 else mid.count x) =
                grip (fun y => if y = t then some mid.next else mid.held y) (t :: left) x +
                  (links (fun y => y == mid.next || mid.alive y)
                    (fun y => if y = mid.next then blocks else mid.kids y)
                    (List.range (mid.next + 1))).count x + ([] : List Nat).count x
              rw [first, same, more]
              by_cases here : x = mid.next
              · subst here
                simp
                omega
              · simp [here, Ne.symm here]
                omega
            alive := by
              intro x
              show (x == mid.next || mid.alive x) =
                decide (0 < if x = mid.next then 1 else mid.count x)
              by_cases here : x = mid.next
              · simp [here]
              · simp [here, fits_mid.alive x]
            order := by
              intro p k among
              have held : k ∈ (if p = mid.next then blocks else mid.kids p) := among
              by_cases here : p = mid.next
              · simp only [here, ite_true] at held
                rw [here]
                exact small k held
              · simp only [here, ite_false] at held
                exact fits_mid.order p k held
            inside := by
              intro x lives
              have either : (x == mid.next || mid.alive x) = true := lives
              show x < mid.next + 1
              by_cases here : x = mid.next
              · omega
              · simp [here] at either
                have under := fits_mid.inside x either
                omega }
  | share t s =>
    simp only [owned] at passed
    by_cases fine : (live.contains s && !live.contains t) = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      simp at fine
      obtain ⟨b, holds⟩ := fits.holds s fine.1
      have lives := fits.held_lives fine.1 holds
      simp only [Heap.step, holds, lives, ite_true]
      exact joined_fits fits fine.2 lives
    · simp only [fine, ite_false, reduceCtorEq] at passed
  | pick t s i =>
    simp only [owned] at passed
    by_cases fine : (live.contains s && !live.contains t) = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      simp at fine
      obtain ⟨b, holds⟩ := fits.holds s fine.1
      have lives := fits.held_lives fine.1 holds
      simp only [Heap.step, holds, lives, ite_true]
      cases part : (h.kids b)[i]? with
      | none => trivial
      | some k =>
        have among : k ∈ h.kids b := List.mem_of_getElem? part
        have breathes := fits.kid_lives lives among
        simp only [breathes, ite_true]
        exact joined_fits fits fine.2 breathes
    · simp only [fine, ite_false, reduceCtorEq] at passed
  | use t =>
    simp only [owned] at passed
    by_cases fine : live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : t ∈ live := by simpa using fine
      obtain ⟨b, holds⟩ := fits.holds t among
      have lives := fits.held_lives among holds
      simp only [Heap.step, holds, lives, ite_true]
      exact fits
    · simp only [fine, ite_false, reduceCtorEq] at passed
  | look t i =>
    simp only [owned] at passed
    by_cases fine : live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : t ∈ live := by simpa using fine
      obtain ⟨b, holds⟩ := fits.holds t among
      have lives := fits.held_lives among holds
      simp only [Heap.step, holds, lives, ite_true]
      cases part : (h.kids b)[i]? with
      | none => trivial
      | some k =>
        have inside : k ∈ h.kids b := List.mem_of_getElem? part
        have breathes := fits.kid_lives lives inside
        simp only [breathes, ite_true]
        exact fits
    · simp only [fine, ite_false, reduceCtorEq] at passed
  | drop t =>
    simp only [owned] at passed
    by_cases fine : live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : t ∈ live := by simpa using fine
      obtain ⟨b, holds⟩ := fits.holds t among
      have lives := fits.held_lives among holds
      have below := fits.inside b lives
      have stashed := stash_fits fits among holds
      simp only [List.nil_append] at stashed
      obtain ⟨next, ran, fits_next⟩ :=
        letGo_fits h.next [b] [] _ (fun x inside => by
          have same : x = b := by simpa using inside
          omega) (by simpa using stashed)
      simp only [letGoAll] at ran
      simp only [Heap.step, holds]
      cases freed :
          letGo h.next b { h with held := fun x => if x = t then none else h.held x } with
      | none => simp [freed] at ran
      | some result =>
        simp only [freed, Option.some.injEq] at ran
        subst ran
        exact fits_next
    · simp only [fine, ite_false, reduceCtorEq] at passed

/-- The whole run: no memory error, and the holders fit the memory at the end. -/
theorem run_fits :
    ∀ (events : List (Event τ)) {live last : List τ} {h : Heap τ}, Fits live h [] →
      ownedAll live events = some last →
      match h.run events with
      | .error => False
      | .stopped => True
      | .on final => Fits last final []
  | [], live, last, h, fits, passed => by
    simp only [ownedAll, Option.some.injEq] at passed
    subst passed
    exact fits
  | event :: rest, live, last, h, fits, passed => by
    unfold ownedAll at passed
    cases stepped : owned live event with
    | none => simp [stepped] at passed
    | some after =>
      simp only [stepped, Option.bind] at passed
      have moved := step_fits fits event stepped
      unfold Heap.run
      cases went : h.step event with
      | error => simp [went] at moved
      | stopped => trivial
      | on next =>
        simp only [went] at moved
        exact run_fits rest moved passed

omit [DecidableEq τ] in
/-- With no holder left, no block is alive: a block that is alive is held by a holder or by
a block that is alive and was made after it. -/
theorem none_alive {h : Heap τ} (fits : Fits ([] : List τ) h []) : ∀ b, h.alive b = false := by
  have upward : ∀ (n b : Nat), h.next ≤ b + n → h.alive b = false := by
    intro n
    induction n with
    | zero =>
      intro b far
      cases lives : h.alive b with
      | false => rfl
      | true =>
        have under := fits.inside b lives
        omega
    | succ n deeper =>
      intro b far
      cases lives : h.alive b with
      | false => rfl
      | true =>
        have counted := fits.count b
        have told := fits.alive b
        rw [lives] at told
        simp [grip] at counted told
        have linked : b ∈ h.edges := List.count_pos_iff.mp (by omega)
        obtain ⟨p, _, breathes, among⟩ := links_mem linked
        have above := fits.order p b among
        have gone := deeper p (by omega)
        rw [gone] at breathes
        exact absurd breathes (by simp)
  intro b
  exact upward h.next b (by omega)

/-- The claim: when the holders are used as owners may be used, and none is left at the
end, no block is touched after it was freed, none is freed twice, and none is alive at the
end: neither a value the program holds, nor a value or a text inside another value. -/
theorem inside_is_clean (events : List (Event τ)) (passed : ownedAll [] events = some []) :
    (Heap.initial.run events).Clean := by
  have ran := run_fits events initial_fits passed
  cases went : Heap.initial.run events with
  | error => simp [went] at ran
  | stopped => trivial
  | on final =>
    simp only [went] at ran
    exact none_alive ran

/-! Examples: the check lets the good ones pass, it refuses the bad ones, and on the machine
those really touch a block that is not alive or leave one alive. -/

/-- The check lets the events pass and no holder is left. -/
def accepts (events : List (Event Nat)) : Bool :=
  match ownedAll [] events with
  | some last => last.isEmpty
  | none => false

/-- A block is touched when it is not alive, or one is alive at the end. -/
def breaks (events : List (Event Nat)) : Bool :=
  match Heap.initial.run events with
  | .error => true
  | .stopped => false
  | .on final => (List.range final.next).any final.alive

/-- `const point = new Point(label()); const other = point; print(point.name); print(other.name);`
The text lives while one of the two holders does. -/
def twoHolders : List (Event Nat) :=
  [.make 0 [], .make 1 [0], .share 2 1, .look 1 0, .drop 1, .look 2 0, .drop 2]

/-- `const line = new Line(new Point(a), new Point(b)); const first = line.from;` and the
line is let go: the point taken out of it lives on, with its text. -/
def takenOut : List (Event Nat) :=
  [.make 0 [], .make 1 [0], .make 2 [], .make 3 [2], .make 4 [1, 3], .pick 5 4 0, .drop 4,
    .look 5 0, .drop 5]

/-- One point is put into two lines: it is freed when both lines are. -/
def heldByTwo : List (Event Nat) :=
  [.make 0 [], .make 1 [0], .share 2 1, .make 3 [1], .make 4 [2], .drop 3, .pick 5 4 0, .drop 4,
    .look 5 0, .drop 5]

/-- A part the value does not have is read: the program stops. -/
def pastTheEnd : List (Event Nat) := [.make 0 [], .look 0 3, .drop 0]

/-- The text of a point is read after the last holder of the point let go. -/
def lookedAfter : List (Event Nat) := [.make 0 [], .make 1 [0], .drop 1, .look 1 0]

/-- A text is read through its own holder after it was put into a point. -/
def usedAfterPut : List (Event Nat) := [.make 0 [], .make 1 [0], .use 0, .drop 1]

/-- One holder is put into a value twice. -/
def putTwice : List (Event Nat) := [.make 0 [], .make 1 [0, 0], .drop 1]

/-- One holder lets go twice while the other still reads. -/
def droppedTwice : List (Event Nat) :=
  [.make 0 [], .make 1 [0], .share 2 1, .drop 1, .drop 1, .look 2 0, .drop 2]

/-- A point taken out of a line is never let go: the point and its text stay alive. -/
def neverLetGo : List (Event Nat) :=
  [.make 0 [], .make 1 [0], .make 2 [1], .pick 3 2 0, .drop 2]

/-- A holder gets a new value while it still holds the old one. -/
def heldOver : List (Event Nat) := [.make 0 [], .make 0 [], .drop 0]

example : accepts twoHolders = true := by native_decide
example : breaks twoHolders = false := by native_decide
example : accepts takenOut = true := by native_decide
example : breaks takenOut = false := by native_decide
example : accepts heldByTwo = true := by native_decide
example : breaks heldByTwo = false := by native_decide
example : accepts pastTheEnd = true := by native_decide
example : breaks pastTheEnd = false := by native_decide
example : accepts lookedAfter = false := by native_decide
example : breaks lookedAfter = true := by native_decide
example : accepts usedAfterPut = false := by native_decide
example : breaks usedAfterPut = true := by native_decide
example : accepts putTwice = false := by native_decide
example : breaks putTwice = true := by native_decide
example : accepts droppedTwice = false := by native_decide
example : breaks droppedTwice = true := by native_decide
example : accepts neverLetGo = false := by native_decide
example : breaks neverLetGo = true := by native_decide
example : accepts heldOver = false := by native_decide
example : breaks heldOver = true := by native_decide

end Tz.Ledger.Insides

#print axioms Tz.Ledger.Insides.inside_is_clean
