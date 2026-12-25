import Tz.Ledger.Insides

/-!
Values that many hold and that change: `Shared<T>`, lists that are filled and then closed,
and values whose type is known only when the program runs (`unknown`).

The memory is the memory of `Insides`: blocks with a count, each holds other blocks. Three
things are new. What a block holds may change after it is made. A block carries a tag: its
class, and whether it is fixed (never changes), soft (many hold it and it changes: the
content of a `Shared`), or sole (one holder, it changes: a list that is being filled). And
there are looks: a look leads to a block without a count of its own, through a holder and
some parts under it.

The machine knows the counts and the tags, and nothing of who may do what. The check knows
no counts and no blocks. It knows the holders that live, what the program was told of each
(its tag, or nothing: `unknown`), and the looks that live with the classes of the soft
blocks each one passes. Its rules:

* a block is changed only through a reference that is known to lead to a soft block or to
  a sole one; a soft block of a class only while no look passes a soft block of that class;
  a sole block only through its holder, while no look goes under that holder;
* a new holder is taken only of a block known to be fixed or soft, or known to be one
  that many may hold (`many`: its class is not told, as with a `Shareable`);
* a holder with a look under it is not let go, not given away and not closed;
* what is known of a block comes from the event that made it, from the event that closed
  it, or from a test of its tag.

The claim (`shared_is_safe`): when the check lets the events pass, the machine never
touches a block that is not alive. With changing blocks a circle of blocks can be made, and
then some blocks are never freed; so the claim that nothing is left is apart
(`shared_is_empty`), for programs whose classes have levels.
-/

namespace Tz.Ledger.Shares

open Tz.Ledger.Insides (links grip gone)

variable {τ : Type} [DecidableEq τ]

/-- Whether what a block holds may change, and how many may hold the block. -/
inductive State where
  /-- Never changes; many may hold it. -/
  | fixed
  /-- Changes; many may hold it: the content of a `Shared`. -/
  | soft
  /-- Changes; one holds it: a list that is being filled. -/
  | sole
  deriving DecidableEq, Repr

/-- What a block says of itself: its class and its state. -/
structure Tag where
  cls : Nat
  state : State
  deriving DecidableEq, Repr

/-- What the program was told of a block: its tag, nothing (`unknown`), or only that many
may hold it (`many`). -/
inductive Kind where
  | known (tag : Tag)
  | unknown
  /-- A block that many may hold, of a class that is not told: it is fixed or soft, never
  sole. So a value of the type `Shareable` is told. -/
  | many
  deriving DecidableEq, Repr

/-- The tag is what was told. Nothing told fits any tag; a block many may hold is any
block that is not a sole one. -/
def Kind.fits : Kind → Tag → Bool
  | .unknown, _ => true
  | .many, tag => decide (tag.state ≠ .sole)
  | .known told, tag => decide (told = tag)

/-- A way to a block: a holder of it, or a look at it. -/
inductive Ref (τ : Type) where
  | held (t : τ)
  | seen (v : τ)
  deriving Repr

/-- What the code does. -/
inductive Event (τ : Type) where
  /-- A new block with the tag is made of what the holders `kids` hold: they move into it,
  and `t` is its first holder. -/
  | make (t : τ) (tag : Tag) (kids : List τ)
  /-- The block gets a new holder `t`: its count goes up. -/
  | share (t : τ) (r : Ref τ)
  /-- The block is read. -/
  | use (r : Ref τ)
  /-- The holder `t` lets go: the count goes down, and at nothing the block is freed and
  lets go of all it holds. -/
  | drop (t : τ)
  /-- A new look `v`: at the block itself, or at what its part `i` holds, which is tested
  to be what `told` says. -/
  | look (v : τ) (r : Ref τ) (part : Option Nat) (told : Kind)
  /-- The look ends. -/
  | close (v : τ)
  /-- The holder `k` moves into the block: the block holds one thing more. -/
  | put (r : Ref τ) (k : τ)
  /-- What the part `i` of the block holds moves out of it to the new holder `t`; it is
  tested to be what `told` says. -/
  | take (t : τ) (r : Ref τ) (i : Nat) (told : Kind)
  /-- The sole block of the holder is closed: it is fixed from now on. -/
  | freeze (t : τ)
  /-- What was told of the block is forgotten: the value is put into an `unknown`. -/
  | forget (r : Ref τ)
  /-- The tag of the block is tested, and it is the tag given: `instanceof`, `typeof`,
  `Array.isArray`. -/
  | narrow (r : Ref τ) (tag : Tag)
  deriving Repr

/-- The real memory: the blocks with their counts and tags and with what each holds, the
block each holder has, and the block each look leads to. The machine does not know which
holders and looks live. -/
structure Heap (τ : Type) where
  alive : Nat → Bool
  count : Nat → Nat
  /-- What the block holds, part by part. -/
  kids : Nat → List Nat
  tag : Nat → Tag
  next : Nat
  held : τ → Option Nat
  aim : τ → Option Nat

def Heap.initial : Heap τ :=
  { alive := fun _ => false, count := fun _ => 0, kids := fun _ => [],
    tag := fun _ => ⟨0, .fixed⟩, next := 0, held := fun _ => none, aim := fun _ => none }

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
  /-- The program stops: a part the block does not have is read, or a block is not what
  the program was told it is. -/
  | stopped
  | on (h : Heap τ)

/-- The holder `t` gets the block `b`, whose count goes up. -/
def Heap.joined (h : Heap τ) (t : τ) (b : Nat) : Heap τ :=
  { h with
    count := fun x => if x = b then h.count b + 1 else h.count x
    held := fun x => if x = t then some b else h.held x }

/-- The block a reference leads to. -/
def Heap.block (h : Heap τ) : Ref τ → Option Nat
  | .held t => h.held t
  | .seen v => h.aim v

/-- One step of the machine. -/
def Heap.step (h : Heap τ) : Event τ → Went τ
  | .make t tag kids =>
    match h.moved kids with
    | some (blocks, after) =>
      .on
        { alive := fun x => x == after.next || after.alive x
          count := fun x => if x = after.next then 1 else after.count x
          kids := fun x => if x = after.next then blocks else after.kids x
          tag := fun x => if x = after.next then tag else after.tag x
          next := after.next + 1
          held := fun x => if x = t then some after.next else after.held x
          aim := after.aim }
    | none => .error
  | .share t r =>
    match h.block r with
    | some b => if h.alive b then .on (h.joined t b) else .error
    | none => .error
  | .use r =>
    match h.block r with
    | some b => if h.alive b then .on h else .error
    | none => .error
  | .drop t =>
    match h.held t with
    | some b =>
      match letGo (h.next + 1) b
          { h with held := fun x => if x = t then none else h.held x } with
      | some after => .on after
      | none => .error
    | none => .error
  | .look v r part told =>
    match h.block r with
    | some b =>
      if h.alive b then
        match part with
        | none => .on { h with aim := fun x => if x = v then some b else h.aim x }
        | some i =>
          match (h.kids b)[i]? with
          | some q =>
            if h.alive q then
              if told.fits (h.tag q) then
                .on { h with aim := fun x => if x = v then some q else h.aim x }
              else .stopped
            else .error
          | none => .stopped
      else .error
    | none => .error
  | .close v => .on { h with aim := fun x => if x = v then none else h.aim x }
  | .put r k =>
    match h.block r with
    | some b =>
      match h.held k with
      | some c =>
        if h.alive b then
          .on
            { h with
              kids := fun x => if x = b then h.kids b ++ [c] else h.kids x
              held := fun x => if x = k then none else h.held x }
        else .error
      | none => .error
    | none => .error
  | .take t r i told =>
    match h.block r with
    | some b =>
      if h.alive b then
        match (h.kids b)[i]? with
        | some q =>
          if told.fits (h.tag q) then
            .on
              { h with
                kids := fun x => if x = b then (h.kids b).eraseIdx i else h.kids x
                held := fun x => if x = t then some q else h.held x }
          else .stopped
        | none => .stopped
      else .error
    | none => .error
  | .freeze t =>
    match h.held t with
    | some b =>
      if h.alive b then
        .on { h with tag := fun x => if x = b then { h.tag b with state := .fixed } else h.tag x }
      else .error
    | none => .error
  | .forget _ => .on h
  | .narrow r tag =>
    match h.block r with
    | some b => if h.alive b then (if h.tag b = tag then .on h else .stopped) else .error
    | none => .error

def Heap.run (h : Heap τ) : List (Event τ) → Went τ
  | [] => .on h
  | event :: rest =>
    match h.step event with
    | .on after => after.run rest
    | .stopped => .stopped
    | .error => .error

/-- What the check knows of a look: the holder it goes under, the classes of the soft
blocks it passes on its way (`wide`: it passes a block nothing is known of, so any class
may be among them), whether it passes a block at all, and what is known of the block it
leads to. -/
structure Look (τ : Type) where
  root : τ
  deps : List Nat
  wide : Bool
  inner : Bool
  kind : Kind

/-- What the check knows: the holders that live and what is known of the block of each,
and the looks that live. -/
structure Known (τ : Type) where
  live : List τ
  kind : τ → Kind
  looks : List τ
  look : τ → Look τ

def Known.initial : Known τ :=
  { live := [], kind := fun _ => .unknown, looks := [],
    look := fun t => ⟨t, [], false, false, .unknown⟩ }

/-- What is known of the block a reference leads to; `none`: the reference does not live. -/
def Known.kindOf (k : Known τ) : Ref τ → Option Kind
  | .held t => if k.live.contains t then some (k.kind t) else none
  | .seen v => if k.looks.contains v then some (k.look v).kind else none

/-- A look goes under the holder. -/
def Known.rooted (k : Known τ) (t : τ) : Bool :=
  k.looks.any fun v => decide ((k.look v).root = t)

/-- A look passes a soft block of the class, or may pass one. -/
def Known.watched (k : Known τ) (c : Nat) : Bool :=
  k.looks.any fun v => (k.look v).wide || (k.look v).deps.contains c

/-- A look goes under the holder and passes its block. -/
def Known.gripped (k : Known τ) (t : τ) : Bool :=
  k.looks.any fun v => decide ((k.look v).root = t) && (k.look v).inner

/-- The block the reference leads to may be changed now. -/
def Known.changeable (k : Known τ) (r : Ref τ) : Bool :=
  match k.kindOf r with
  | some (.known g) =>
    match g.state with
    | .soft => !k.watched g.cls
    | .sole =>
      match r with
      | .held s => !k.gripped s
      | .seen _ => false
    | .fixed => false
  | _ => false

/-- The way to the block of a reference, as a look. -/
def Known.path (k : Known τ) : Ref τ → Look τ
  | .held t => ⟨t, [], false, false, k.kind t⟩
  | .seen v => k.look v

/-- The look one part deeper: it passes the block the old one led to. -/
def Look.deeper (l : Look τ) (told : Kind) : Look τ :=
  { root := l.root
    deps :=
      match l.kind with
      | .known g => if g.state = .soft then g.cls :: l.deps else l.deps
      | .unknown => l.deps
      | .many => l.deps
    wide :=
      match l.kind with
      | .known _ => l.wide
      | .unknown => true
      | .many => true
    inner := true
    kind := told }

/-- One step of the check. `none`: refused. -/
def allowed (k : Known τ) : Event τ → Option (Known τ)
  | .make t tag kids =>
    if kids.any k.rooted then none
    else
      match gone k.live kids with
      | some left =>
        if left.contains t then none
        else
          some { k with live := t :: left, kind := fun x => if x = t then .known tag else k.kind x }
      | none => none
  | .share t r =>
    match k.kindOf r with
    | some (.known g) =>
      if g.state = .sole ∨ k.live.contains t = true then none
      else some { k with live := t :: k.live, kind := fun x => if x = t then .known g else k.kind x }
    | some .many =>
      if k.live.contains t = true then none
      else some { k with live := t :: k.live, kind := fun x => if x = t then .many else k.kind x }
    | _ => none
  | .use r => if (k.kindOf r).isSome then some k else none
  | .drop t =>
    if k.live.contains t && !k.rooted t then some { k with live := k.live.erase t } else none
  | .look v r part told =>
    if (k.kindOf r).isSome && !k.looks.contains v then
      some
        { k with
          looks := v :: k.looks
          look := fun x =>
            if x = v then
              match part with
              | none => k.path r
              | some _ => (k.path r).deeper told
            else k.look x }
    else none
  | .close v => if k.looks.contains v then some { k with looks := k.looks.erase v } else none
  | .put r c =>
    if k.live.contains c && !k.rooted c && k.changeable r then
      some { k with live := k.live.erase c }
    else none
  | .take t r _ told =>
    if !k.live.contains t && k.changeable r then
      some { k with live := t :: k.live, kind := fun x => if x = t then told else k.kind x }
    else none
  | .freeze t =>
    if k.live.contains t && !k.rooted t then
      match k.kind t with
      | .known g =>
        if g.state = .sole then
          some { k with kind := fun x => if x = t then .known { g with state := .fixed } else k.kind x }
        else none
      | .unknown => none
      | .many => none
    else none
  | .forget (.held t) =>
    if k.live.contains t then some { k with kind := fun x => if x = t then .unknown else k.kind x }
    else none
  | .forget (.seen v) =>
    if k.looks.contains v then
      some { k with look := fun x => if x = v then { k.look v with kind := .unknown } else k.look x }
    else none
  | .narrow (.held t) tag =>
    if k.live.contains t then some { k with kind := fun x => if x = t then .known tag else k.kind x }
    else none
  | .narrow (.seen v) tag =>
    if k.looks.contains v then
      some { k with look := fun x => if x = v then { k.look v with kind := .known tag } else k.look x }
    else none

def allowedAll (k : Known τ) : List (Event τ) → Option (Known τ)
  | [] => some k
  | event :: rest => (allowed k event).bind fun after => allowedAll after rest

/-! What the alive blocks hold, and how many blocks are alive. -/

/-- What the alive blocks hold: a block is in the list once for each time it is held. -/
def Heap.edges (h : Heap τ) : List Nat := links h.alive h.kids (List.range h.next)

/-- How many of the blocks made so far are alive. -/
def Heap.living (h : Heap τ) : Nat := (List.range h.next).countP h.alive

open Tz.Ledger.Insides (links_cons links_append links_same links_mem mem_links links_killed
  grip_same grip_pos grip_erased)

/-- A block dies: one block less is alive. -/
theorem countP_killed (alive : Nat → Bool) (b : Nat) :
    ∀ (blocks : List Nat), blocks.Nodup → b ∈ blocks → alive b = true →
      blocks.countP (fun x => x != b && alive x) + 1 = blocks.countP alive
  | [], _, among, _ => by simp at among
  | a :: rest, distinct, among, lives => by
    have apart := List.nodup_cons.mp distinct
    by_cases here : a = b
    · subst here
      have same : rest.countP (fun x => x != a && alive x) = rest.countP alive := by
        apply List.countP_congr
        intro x inside
        have other : x ≠ a := fun equal => apart.1 (equal ▸ inside)
        simp [other]
      rw [List.countP_cons, List.countP_cons, same]
      simp [lives]
    · have inside : b ∈ rest := by
        cases among with
        | head => exact absurd rfl here
        | tail _ further => exact further
      have further := countP_killed alive b rest apart.2 inside lives
      rw [List.countP_cons, List.countP_cons]
      by_cases breathes : alive a = true
      · simp [breathes, here]
        omega
      · simp [breathes]
        exact further

/-- What one alive block holds changes: what the alive blocks hold changes by as much. -/
theorem links_changed (alive : Nat → Bool) (kids other : Nat → List Nat) (p x : Nat)
    (same : ∀ y, y ≠ p → other y = kids y) :
    ∀ (blocks : List Nat), blocks.Nodup → p ∈ blocks → alive p = true →
      (links alive other blocks).count x + (kids p).count x =
        (links alive kids blocks).count x + (other p).count x
  | [], _, among, _ => by simp at among
  | a :: rest, distinct, among, lives => by
    have apart := List.nodup_cons.mp distinct
    by_cases here : a = p
    · subst here
      have equal : links alive other rest = links alive kids rest := by
        apply links_same
        intro y inside
        have differs : y ≠ a := fun was => apart.1 (was ▸ inside)
        exact ⟨rfl, same y differs⟩
      rw [links_cons, links_cons, equal]
      simp [lives, List.count_append]
      omega
    · have inside : p ∈ rest := by
        cases among with
        | head => exact absurd rfl here
        | tail _ further => exact further
      have further := links_changed alive kids other p x same rest apart.2 inside lives
      rw [links_cons, links_cons, same a here]
      by_cases breathes : alive a = true
      · simp [breathes, List.count_append]
        omega
      · simp [breathes]
        exact further

/-- A part is taken out of a list: the list holds its block once less. -/
theorem count_eraseIdx (q x : Nat) :
    ∀ (parts : List Nat) (i : Nat), parts[i]? = some q →
      (parts.eraseIdx i).count x + (if q = x then 1 else 0) = parts.count x
  | [], i, has => by simp at has
  | a :: rest, 0, has => by
    simp at has
    subst has
    simp [List.count_cons]
  | a :: rest, i + 1, has => by
    simp at has
    have further := count_eraseIdx q x rest i has
    simp [List.count_cons]
    omega

omit [DecidableEq τ] in
/-- Two holders of one block: the block has two holders at the least. -/
theorem grip_two (held : τ → Option Nat) (t s : τ) (b : Nat) :
    ∀ (live : List τ), live.Nodup → t ∈ live → s ∈ live → t ≠ s → held t = some b →
      held s = some b → 2 ≤ grip held live b
  | [], _, among, _, _, _, _ => by simp at among
  | a :: rest, distinct, first, second, differ, holds, also => by
    have apart := List.nodup_cons.mp distinct
    have grows : grip held rest b ≤ grip held (a :: rest) b := by
      unfold grip
      rw [List.countP_cons]
      omega
    by_cases here : a = t
    · subst here
      have inside : s ∈ rest := by
        cases second with
        | head => exact absurd rfl differ
        | tail _ further => exact further
      have some := grip_pos inside also
      have more : grip held (a :: rest) b = grip held rest b + 1 := by
        unfold grip
        exact List.countP_cons_of_pos (by simp [holds])
      omega
    · have inside : t ∈ rest := by
        cases first with
        | head => exact absurd rfl here
        | tail _ further => exact further
      by_cases there : a = s
      · subst there
        have some := grip_pos inside holds
        have more : grip held (a :: rest) b = grip held rest b + 1 := by
          unfold grip
          exact List.countP_cons_of_pos (by simp [also])
        omega
      · have within : s ∈ rest := by
          cases second with
          | head => exact absurd rfl there
          | tail _ further => exact further
        have further := grip_two held t s b rest apart.2 inside within differ holds also
        omega

omit [DecidableEq τ] in
/-- The last holder of a block lets go: the block is freed and lets go of what it holds. -/
theorem letGo_last (fuel b : Nat) (h : Heap τ) (lives : h.alive b = true)
    (last : h.count b ≤ 1) :
    letGo (fuel + 1) b h =
      letGoAll (letGo fuel) (h.kids b)
        { h with
          alive := fun x => x != b && h.alive x
          count := fun x => if x = b then 0 else h.count x } := by
  simp [letGo, lives, last]

omit [DecidableEq τ] in
/-- A holder lets go and others are left: the count goes down. -/
theorem letGo_more (fuel b : Nat) (h : Heap τ) (lives : h.alive b = true)
    (more : ¬ h.count b ≤ 1) :
    letGo (fuel + 1) b h =
      some { h with count := fun x => if x = b then h.count b - 1 else h.count x } := by
  simp [letGo, lives, more]

omit [DecidableEq τ] in
theorem letGoAll_cons (one : Nat → Heap τ → Option (Heap τ)) (b : Nat) (rest : List Nat)
    (h after : Heap τ) (went : one b h = some after) :
    letGoAll one (b :: rest) h = letGoAll one rest after := by
  simp [letGoAll, went]

/-! What the check knows of the holders and what the memory is. -/

/-- The holders the check knows fit the memory, with a release still owed to each block of
`owed`: the count of a block is the number of the holders that hold it, of the times alive
blocks hold it and of the releases owed to it, and a block lives while its count is not
nothing. A sole block has one holder at the most. -/
structure Fits (live : List τ) (h : Heap τ) (owed : List Nat) : Prop where
  distinct : live.Nodup
  holds : ∀ t ∈ live, ∃ b, h.held t = some b
  count : ∀ b, h.count b = grip h.held live b + h.edges.count b + owed.count b
  alive : ∀ b, h.alive b = decide (0 < h.count b)
  inside : ∀ b, h.alive b = true → b < h.next
  sole : ∀ b, (h.tag b).state = .sole → h.count b ≤ 1

omit [DecidableEq τ] in
theorem Fits.owed_lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed)
    {b : Nat} (among : b ∈ owed) : h.alive b = true := by
  have counted := fits.count b
  have some : 0 < owed.count b := List.count_pos_iff.mpr among
  rw [fits.alive]
  simp
  omega

omit [DecidableEq τ] in
theorem Fits.held_lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed)
    {t : τ} {b : Nat} (among : t ∈ live) (holds : h.held t = some b) : h.alive b = true := by
  have counted := fits.count b
  have some := grip_pos among holds
  rw [fits.alive]
  simp
  omega

omit [DecidableEq τ] in
theorem Fits.kid_lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed)
    {p k : Nat} (lives : h.alive p = true) (among : k ∈ h.kids p) : h.alive k = true := by
  have counted := fits.count k
  have linked : k ∈ h.edges :=
    mem_links (List.mem_range.mpr (fits.inside p lives)) lives among
  have some : 0 < h.edges.count k := List.count_pos_iff.mpr linked
  rw [fits.alive]
  simp
  omega

/-- What freeing does not touch: what the blocks hold, their tags, the holders and the
looks. -/
structure Same (h after : Heap τ) : Prop where
  kids : after.kids = h.kids
  tag : after.tag = h.tag
  next : after.next = h.next
  held : after.held = h.held
  aim : after.aim = h.aim

omit [DecidableEq τ] in
/-- The releases that are owed are made: no block is touched when it is not alive, and the
holders fit the memory after it. A circle of blocks does not stop the freeing: each step
down frees a block, and there are no more steps than blocks alive. -/
theorem letGo_fits {live : List τ} :
    ∀ (fuel : Nat) (blocks extra : List Nat) (h : Heap τ), h.living ≤ fuel →
      Fits live h (blocks ++ extra) →
      ∃ after, letGoAll (letGo (fuel + 1)) blocks h = some after ∧ Fits live after extra ∧
        Same h after ∧ after.living ≤ h.living := by
  intro fuel
  induction fuel with
  | zero =>
    intro blocks extra h few fits
    cases blocks with
    | nil => exact ⟨h, rfl, by simpa using fits, ⟨rfl, rfl, rfl, rfl, rfl⟩, Nat.le_refl _⟩
    | cons b rest =>
      have lives : h.alive b = true := fits.owed_lives (by simp)
      have below : b < h.next := fits.inside b lives
      have some : 0 < h.living :=
        List.countP_pos_iff.mpr ⟨b, List.mem_range.mpr below, lives⟩
      omega
  | succ fuel deeper =>
    intro blocks
    induction blocks with
    | nil =>
      intro extra h _ fits
      exact ⟨h, rfl, by simpa using fits, ⟨rfl, rfl, rfl, rfl, rfl⟩, Nat.le_refl _⟩
    | cons b rest further =>
      intro extra h few fits
      have lives : h.alive b = true := fits.owed_lives (by simp)
      have below : b < h.next := fits.inside b lives
      have counted := fits.count b
      have owes : ((b :: rest) ++ extra).count b = (rest ++ extra).count b + 1 := by simp
      by_cases last : h.count b ≤ 1
      · have killed := fun k =>
          links_killed h.alive h.kids b k (List.range h.next) List.nodup_range
            (List.mem_range.mpr below) lives
        have fewer : (List.range h.next).countP (fun x => x != b && h.alive x) + 1 = h.living :=
          countP_killed h.alive b (List.range h.next) List.nodup_range
            (List.mem_range.mpr below) lives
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
            inside := by
              intro x breathes
              have still : (x != b && h.alive x) = true := breathes
              simp at still
              exact fits.inside x still.2
            sole := by
              intro x one
              have was := fits.sole x one
              show (if x = b then 0 else h.count x) ≤ 1
              by_cases here : x = b
              · simp [here]
              · simp [here, was] }
        have few_freed :
            (Heap.living
              { h with
                alive := fun x => x != b && h.alive x
                count := fun x => if x = b then 0 else h.count x }) ≤ fuel := by
          show (List.range h.next).countP (fun x => x != b && h.alive x) ≤ fuel
          omega
        obtain ⟨mid, ran, fits_mid, same_mid, few_mid⟩ :=
          deeper (h.kids b) (rest ++ extra) _ few_freed fits_freed
        have less_mid : mid.living ≤ h.living := by
          have down : (Heap.living
              { h with
                alive := fun x => x != b && h.alive x
                count := fun x => if x = b then 0 else h.count x }) ≤ h.living := by
            show (List.range h.next).countP (fun x => x != b && h.alive x) ≤ h.living
            omega
          omega
        obtain ⟨after, ran_rest, fits_after, same_after, few_after⟩ :=
          further extra mid (by omega) fits_mid
        refine ⟨after, ?_, fits_after, ?_, by omega⟩
        · rw [letGoAll_cons _ b rest h mid ((letGo_last (fuel + 1) b h lives last).trans ran)]
          exact ran_rest
        · exact
            { kids := same_after.kids.trans same_mid.kids
              tag := same_after.tag.trans same_mid.tag
              next := same_after.next.trans same_mid.next
              held := same_after.held.trans same_mid.held
              aim := same_after.aim.trans same_mid.aim }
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
            inside := fits.inside
            sole := by
              intro x one
              have was := fits.sole x one
              show (if x = b then h.count b - 1 else h.count x) ≤ 1
              by_cases here : x = b
              · subst here
                simp
                omega
              · simp [here, was] }
        obtain ⟨after, ran_rest, fits_after, same_after, few_after⟩ :=
          further extra { h with count := fun x => if x = b then h.count b - 1 else h.count x }
            few fits_less
        refine ⟨after, ?_, fits_after, ?_, few_after⟩
        · rw [letGoAll_cons _ b rest h _ (letGo_more (fuel + 1) b h lives last)]
          exact ran_rest
        · exact
            { kids := same_after.kids
              tag := same_after.tag
              next := same_after.next
              held := same_after.held
              aim := same_after.aim }

/-- A holder gives up what it holds: a release is owed to the block it held. -/
theorem stash_fits {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed)
    {k : τ} {b : Nat} (among : k ∈ live) (holds : h.held k = some b) :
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
    inside := fits.inside
    sole := fits.sole }

/-- The holders that give up what they hold touch nothing else. -/
theorem moved_same :
    ∀ (kids : List τ) (h : Heap τ) (blocks : List Nat) (after : Heap τ),
      h.moved kids = some (blocks, after) →
      after.alive = h.alive ∧ after.count = h.count ∧ after.kids = h.kids ∧
        after.tag = h.tag ∧ after.next = h.next ∧ after.aim = h.aim ∧
        ∀ x, x ∉ kids → after.held x = h.held x
  | [], h, blocks, after, went => by
    simp only [Heap.moved, Option.some.injEq, Prod.mk.injEq] at went
    obtain ⟨_, same⟩ := went
    subst same
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, fun _ _ => rfl⟩
  | k :: rest, h, blocks, after, went => by
    unfold Heap.moved at went
    cases holds : h.held k with
    | none => simp [holds] at went
    | some b =>
      simp only [holds] at went
      cases further :
          ({ h with held := fun x => if x = k then none else h.held x }).moved rest with
      | none => simp [further] at went
      | some pair =>
        obtain ⟨others, mid⟩ := pair
        simp only [further, Option.some.injEq, Prod.mk.injEq] at went
        obtain ⟨_, same⟩ := went
        subst same
        obtain ⟨lives, counts, holds_same, tags, nexts, aims, helds⟩ :=
          moved_same rest _ others mid further
        refine ⟨lives, counts, holds_same, tags, nexts, aims, ?_⟩
        intro x away
        have apart : x ≠ k ∧ x ∉ rest := by simpa using away
        rw [helds x apart.2]
        simp [apart.1]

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

/-- The holders that are left when some are given away: the ones that are not given. -/
theorem gone_left :
    ∀ (kids live left : List τ), live.Nodup → gone live kids = some left →
      ∀ x, x ∈ left ↔ x ∈ live ∧ x ∉ kids
  | [], live, left, _, went => by
    simp only [gone, Option.some.injEq] at went
    subst went
    simp
  | k :: rest, live, left, distinct, went => by
    unfold gone at went
    by_cases among : live.contains k = true
    · simp only [among, ite_true] at went
      have further := gone_left rest (live.erase k) left (distinct.erase k) went
      intro x
      rw [further x, distinct.mem_erase_iff]
      simp
      constructor
      · intro ⟨⟨differs, inside⟩, away⟩
        exact ⟨inside, differs, away⟩
      · intro ⟨inside, differs, away⟩
        exact ⟨⟨differs, inside⟩, away⟩
    · simp at went among
      exact absurd went.1 among

/-- A holder gets a block that is alive and is not a sole one: its count goes up. -/
theorem joined_fits {live : List τ} {h : Heap τ} (fits : Fits live h []) {t : τ} {b : Nat}
    (fresh : t ∉ live) (lives : h.alive b = true) (many : (h.tag b).state ≠ .sole) :
    Fits (t :: live) (h.joined t b) [] :=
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
    inside := fits.inside
    sole := by
      intro x one
      have was := fits.sole x one
      show (if x = b then h.count b + 1 else h.count x) ≤ 1
      by_cases here : x = b
      · subst here
        exact absurd one many
      · simp [here, was] }

omit [DecidableEq τ] in
/-- The memory with nothing in it fits the check that knows no holder. -/
theorem initial_fits : Fits ([] : List τ) Heap.initial [] :=
  { distinct := List.nodup_nil
    holds := by simp
    count := by simp [Heap.initial, Heap.edges, links, grip]
    alive := by simp [Heap.initial]
    inside := by simp [Heap.initial]
    sole := by simp [Heap.initial] }

/-! The looks. -/

/-- A way down from the block `a` to the block `b`: each block of `mid`, one after another,
holds the next one, and the last of them holds `b`. -/
inductive Path (kids : Nat → List Nat) (a : Nat) : List Nat → Nat → Prop where
  | here : Path kids a [] a
  | down {p q : Nat} {mid : List Nat} (way : Path kids a mid p) (held : q ∈ kids p) :
    Path kids a (mid ++ [p]) q

/-- The way stays when the blocks it passes hold what they held. -/
theorem Path.same {kids other : Nat → List Nat} {a b : Nat} {mid : List Nat}
    (path : Path kids a mid b) (same : ∀ p ∈ mid, other p = kids p) : Path other a mid b := by
  induction path with
  | here => exact .here
  | @down p q mid way held further =>
    have before := further (fun x among => same x (by simp [among]))
    have last : other p = kids p := same p (by simp)
    exact .down before (by rw [last]; exact held)

omit [DecidableEq τ] in
/-- From a block that is alive the way passes alive blocks only, and leads to one. -/
theorem Path.lives {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed)
    {a b : Nat} {mid : List Nat} (path : Path h.kids a mid b) (lives : h.alive a = true) :
    (∀ p ∈ mid, h.alive p = true) ∧ h.alive b = true := by
  induction path with
  | here => exact ⟨by simp, lives⟩
  | @down p q mid way held further =>
    obtain ⟨all, last⟩ := further
    refine ⟨?_, fits.kid_lives last held⟩
    intro x among
    rcases List.mem_append.mp among with inside | here
    · exact all x inside
    · have same : x = p := by simpa using here
      rw [same]
      exact last

/-- A block on the way is the first one, or a block the way passes holds it. -/
theorem Path.reached {kids : Nat → List Nat} {a b : Nat} {mid : List Nat}
    (path : Path kids a mid b) :
    ∀ x, x ∈ mid ∨ x = b → x = a ∨ ∃ p, p ∈ mid ∧ x ∈ kids p := by
  induction path with
  | here =>
    intro x on
    rcases on with inside | same
    · simp at inside
    · exact .inl same
  | @down p q mid way held further =>
    intro x on
    rcases on with inside | same
    · have earlier : x ∈ mid ∨ x = p := by
        rcases List.mem_append.mp inside with before | last
        · exact .inl before
        · exact .inr (by simpa using last)
      rcases further x earlier with top | ⟨parent, among, kid⟩
      · exact .inl top
      · exact .inr ⟨parent, by simp [among], kid⟩
    · exact .inr ⟨p, by simp, by rw [same]; exact held⟩

/-- What a look the check knows is in the memory: its holder lives and holds the block `a`,
a way leads from `a` to the block `b`, every soft block the way passes is of a class the
check has noted, and `b` is what the check was told it is. -/
structure Way (l : Look τ) (live : List τ) (h : Heap τ) (a : Nat) (mid : List Nat) (b : Nat) :
    Prop where
  rooted : l.root ∈ live
  top : h.held l.root = some a
  path : Path h.kids a mid b
  deps : ∀ p ∈ mid, (h.tag p).state = .soft → l.wide = true ∨ (h.tag p).cls ∈ l.deps
  flat : l.inner = false → mid = []
  kind : ∀ g, l.kind = .known g → h.tag b = g
  many : l.kind = .many → (h.tag b).state ≠ .sole

omit [DecidableEq τ] in
/-- The look stays what it was when its holder, the blocks it passes and their tags do. -/
theorem Way.moved {l : Look τ} {live other : List τ} {h after : Heap τ} {a b : Nat}
    {mid : List Nat} (way : Way l live h a mid b) (rooted : l.root ∈ other)
    (top : after.held l.root = h.held l.root) (kids : ∀ p ∈ mid, after.kids p = h.kids p)
    (tags : ∀ p, p ∈ mid ∨ p = b → after.tag p = h.tag p) : Way l other after a mid b :=
  { rooted := rooted
    top := top.trans way.top
    path := way.path.same kids
    deps := by
      intro p among soft
      rw [tags p (.inl among)] at soft ⊢
      exact way.deps p among soft
    flat := way.flat
    kind := by
      intro g known
      rw [tags b (.inr rfl)]
      exact way.kind g known
    many := by
      intro is
      rw [tags b (.inr rfl)]
      exact way.many is }

omit [DecidableEq τ] in
/-- The blocks a look passes, and the one it leads to, are alive. -/
theorem Way.lives {l : Look τ} {live : List τ} {h : Heap τ} {a b : Nat} {mid : List Nat}
    (fits : Fits live h []) (way : Way l live h a mid b) :
    h.alive a = true ∧ (∀ p ∈ mid, h.alive p = true) ∧ h.alive b = true := by
  have top := fits.held_lives way.rooted way.top
  exact ⟨top, way.path.lives fits top⟩

/-- What the check knows fits the memory: a holder of which something is known holds a
block with that tag, and every look leads where the check thinks it does. -/
structure Sees (k : Known τ) (h : Heap τ) : Prop where
  kinds : ∀ t ∈ k.live, ∀ g b, k.kind t = .known g → h.held t = some b → h.tag b = g
  manys : ∀ t ∈ k.live, ∀ b, k.kind t = .many → h.held t = some b → (h.tag b).state ≠ .sole
  distinct : k.looks.Nodup
  ways : ∀ v ∈ k.looks, ∃ a mid b, h.aim v = some b ∧ Way (k.look v) k.live h a mid b

/-- A reference that lives leads to a block, by a way the check knows. -/
theorem ref_way {k : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} {kd : Kind} (told : k.kindOf r = some kd) :
    ∃ a mid b, h.block r = some b ∧ Way (k.path r) k.live h a mid b ∧ (k.path r).kind = kd := by
  cases r with
  | held t =>
    simp only [Known.kindOf] at told
    by_cases among : k.live.contains t = true
    · simp only [among, ite_true, Option.some.injEq] at told
      have inside : t ∈ k.live := by simpa using among
      obtain ⟨b, holds⟩ := fits.holds t inside
      exact ⟨b, [], b, holds,
        { rooted := inside, top := holds, path := .here, deps := by simp,
          flat := fun _ => rfl, kind := fun g known => sees.kinds t inside g b known holds,
          many := fun is => sees.manys t inside b is holds },
        told⟩
    · simp at told among
      exact absurd told.1 among
  | seen v =>
    simp only [Known.kindOf] at told
    by_cases among : k.looks.contains v = true
    · simp only [among, ite_true, Option.some.injEq] at told
      have inside : v ∈ k.looks := by simpa using among
      obtain ⟨a, mid, b, aims, way⟩ := sees.ways v inside
      exact ⟨a, mid, b, aims, way, told⟩
    · simp at told among
      exact absurd told.1 among

/-- A reference that lives leads to a block that is alive and is what the check was told. -/
theorem ref_lives {k : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} {kd : Kind} (told : k.kindOf r = some kd) :
    ∃ b, h.block r = some b ∧ h.alive b = true ∧ ∀ g, kd = .known g → h.tag b = g := by
  obtain ⟨a, mid, b, leads, way, same⟩ := ref_way fits sees told
  refine ⟨b, leads, (way.lives fits).2.2, ?_⟩
  intro g known
  exact way.kind g (same.trans known)

/-- A reference to a block that many may hold leads to a block that is alive and is not a
sole one. -/
theorem ref_many {k : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} (told : k.kindOf r = some .many) :
    ∃ b, h.block r = some b ∧ h.alive b = true ∧ (h.tag b).state ≠ .sole := by
  obtain ⟨a, mid, b, leads, way, same⟩ := ref_way fits sees told
  exact ⟨b, leads, (way.lives fits).2.2, way.many same⟩

/-- A sole block on the way of a look: the look goes under the holder of the block. -/
theorem sole_root {live : List τ} {h : Heap τ} (fits : Fits live h []) {s : τ} {p : Nat}
    (among : s ∈ live) (holds : h.held s = some p) (sole : (h.tag p).state = .sole)
    {l : Look τ} {a b : Nat} {mid : List Nat} (way : Way l live h a mid b)
    (on : p ∈ mid ∨ p = b) : l.root = s := by
  have counted := fits.count p
  simp only [List.count_nil, Nat.add_zero] at counted
  have one := fits.sole p sole
  have gripped := grip_pos among holds
  rcases way.path.reached p on with top | ⟨parent, inside, kid⟩
  · by_cases same : l.root = s
    · exact same
    · have also : h.held l.root = some p := by rw [top]; exact way.top
      have two := grip_two h.held l.root s p live fits.distinct way.rooted among same also holds
      omega
  · have breathes := (way.lives fits).2.1 parent inside
    have linked : p ∈ h.edges :=
      mem_links (List.mem_range.mpr (fits.inside parent breathes)) breathes kid
    have more : 0 < h.edges.count p := List.count_pos_iff.mpr linked
    omega

omit [DecidableEq τ] in
theorem not_watched {k : Known τ} {c : Nat} (free : k.watched c = false) {v : τ}
    (among : v ∈ k.looks) : (k.look v).wide = false ∧ c ∉ (k.look v).deps := by
  unfold Known.watched at free
  have none := List.any_eq_false.mp free v among
  simpa using none

theorem not_gripped {k : Known τ} {s : τ} (free : k.gripped s = false) {v : τ}
    (among : v ∈ k.looks) (under : (k.look v).root = s) : (k.look v).inner = false := by
  unfold Known.gripped at free
  have none := List.any_eq_false.mp free v among
  simpa [under] using none

theorem not_rooted {k : Known τ} {t : τ} (free : k.rooted t = false) {v : τ}
    (among : v ∈ k.looks) : (k.look v).root ≠ t := by
  unfold Known.rooted at free
  have none := List.any_eq_false.mp free v among
  simpa using none

/-- When a block may be changed: it is known to be soft and no look passes its class, or it
is known to be sole and no look goes into it under its holder. -/
theorem changeable_cases {k : Known τ} {r : Ref τ} (may : k.changeable r = true) :
    ∃ g, k.kindOf r = some (.known g) ∧
      ((g.state = .soft ∧ k.watched g.cls = false) ∨
        (g.state = .sole ∧ ∃ s, r = .held s ∧ k.gripped s = false)) := by
  unfold Known.changeable at may
  cases told : k.kindOf r with
  | none => simp [told] at may
  | some kd =>
    cases kd with
    | unknown => simp [told] at may
    | many => simp [told] at may
    | known g =>
      simp only [told] at may
      refine ⟨g, rfl, ?_⟩
      cases state : g.state with
      | fixed => simp [state] at may
      | soft =>
        simp [state] at may
        exact .inl ⟨rfl, may⟩
      | sole =>
        simp only [state] at may
        cases r with
        | held s =>
          simp at may
          exact .inr ⟨rfl, s, rfl, may⟩
        | seen v => simp at may

/-- A block that may be changed is passed by no look: what the blocks on the way of every
look hold stays. -/
theorem apart {k : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} (may : k.changeable r = true) {p : Nat} (leads : h.block r = some p) {v : τ}
    (among : v ∈ k.looks) {a b : Nat} {mid : List Nat}
    (way : Way (k.look v) k.live h a mid b) : p ∉ mid := by
  obtain ⟨g, told, either⟩ := changeable_cases may
  obtain ⟨found, also, _, tagged⟩ := ref_lives fits sees told
  have same : found = p := by
    rw [also] at leads
    exact Option.some.inj leads
  subst same
  have tag := tagged g rfl
  intro inside
  rcases either with ⟨soft, free⟩ | ⟨sole, s, is, free⟩
  · have noted := way.deps found inside (by rw [tag]; exact soft)
    have none := not_watched free among
    rw [tag] at noted
    rcases noted with wide | dep
    · rw [none.1] at wide
      exact absurd wide (by simp)
    · exact none.2 dep
  · subst is
    have lives : s ∈ k.live := by
      simp only [Known.kindOf] at told
      by_cases inside : k.live.contains s = true
      · simpa using inside
      · simp at told inside
        exact absurd told.1 inside
    have under := sole_root fits lives also (by rw [tag]; exact sole) way (.inl inside)
    have flat := way.flat (not_gripped free among under)
    rw [flat] at inside
    simp at inside

/-! The steps, one event after another. -/

/-- What a step must come to: no memory error, and what the check knows fits the memory
after it. -/
def Went.Kept (went : Went τ) (after : Known τ) : Prop :=
  match went with
  | .error => False
  | .stopped => True
  | .on next => Fits after.live next [] ∧ Sees after next

omit [DecidableEq τ] in
/-- Where the looks lead is no part of how the holders fit the memory. -/
theorem Fits.aimed {live : List τ} {owed : List Nat} {h : Heap τ} (fits : Fits live h owed)
    (aim : τ → Option Nat) : Fits live { h with aim := aim } owed :=
  ⟨fits.distinct, fits.holds, fits.count, fits.alive, fits.inside, fits.sole⟩

theorem use_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} (passed : allowed k (.use r) = some after) :
    (h.step (.use r)).Kept after := by
  simp only [allowed] at passed
  cases knows : k.kindOf r with
  | none => simp [knows] at passed
  | some kd =>
    simp only [knows, Option.isSome_some, ite_true, Option.some.injEq] at passed
    subst passed
    obtain ⟨b, leads, lives, _⟩ := ref_lives fits sees knows
    simp only [Heap.step, leads, lives, ite_true, Went.Kept]
    exact ⟨fits, sees⟩

theorem share_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {t : τ} {r : Ref τ} (passed : allowed k (.share t r) = some after) :
    (h.step (.share t r)).Kept after := by
  simp only [allowed] at passed
  cases knows : k.kindOf r with
  | none => simp [knows] at passed
  | some kd =>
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
        obtain ⟨b, leads, lives, loose⟩ := ref_many fits sees knows
        simp only [Heap.step, leads, lives, ite_true, Went.Kept]
        refine ⟨joined_fits fits fresh lives loose, ?_⟩
        exact
          { kinds := by
              intro u among told c known holds
              by_cases here : u = t
              · simp [here] at known
              · have inside : u ∈ k.live := by
                  cases among with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                have known_old : k.kind u = Kind.known told := by simpa [here] using known
                have holds_old : h.held u = some c := by simpa [Heap.joined, here] using holds
                exact sees.kinds u inside told c known_old holds_old
            manys := by
              intro u among c is holds
              by_cases here : u = t
              · have at_b : some b = some c := by simpa [Heap.joined, here] using holds
                cases at_b
                exact loose
              · have inside : u ∈ k.live := by
                  cases among with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                have is_old : k.kind u = Kind.many := by simpa [here] using is
                have holds_old : h.held u = some c := by simpa [Heap.joined, here] using holds
                exact sees.manys u inside c is_old holds_old
            distinct := sees.distinct
            ways := by
              intro v among
              obtain ⟨a, mid, c, aims, way⟩ := sees.ways v among
              have other : (k.look v).root ≠ t := fun equal => fresh (equal ▸ way.rooted)
              refine ⟨a, mid, c, aims,
                way.moved (List.mem_cons_of_mem _ way.rooted) ?_ (fun _ _ => rfl)
                  (fun _ _ => rfl)⟩
              simp [Heap.joined, other] }
    | known g =>
      simp only [knows] at passed
      by_cases bad : g.state = .sole ∨ k.live.contains t = true
      · rw [ite_eq_left bad] at passed
        cases passed
      · rw [ite_eq_right bad] at passed
        simp only [Option.some.injEq] at passed
        subst passed
        have many : g.state ≠ .sole := fun one => bad (.inl one)
        have fresh : t ∉ k.live := fun among => bad (.inr (by simpa using among))
        obtain ⟨b, leads, lives, tagged⟩ := ref_lives fits sees knows
        have tag := tagged g rfl
        simp only [Heap.step, leads, lives, ite_true, Went.Kept]
        refine ⟨joined_fits fits fresh lives (by rw [tag]; exact many), ?_⟩
        exact
          { kinds := by
              intro u among told c known holds
              by_cases here : u = t
              · have same : Kind.known g = Kind.known told := by simpa [here] using known
                have at_b : some b = some c := by simpa [Heap.joined, here] using holds
                cases same
                cases at_b
                exact tag
              · have inside : u ∈ k.live := by
                  cases among with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                have known_old : k.kind u = Kind.known told := by simpa [here] using known
                have holds_old : h.held u = some c := by simpa [Heap.joined, here] using holds
                exact sees.kinds u inside told c known_old holds_old
            manys := by
              intro u among c is holds
              by_cases here : u = t
              · simp [here] at is
              · have inside : u ∈ k.live := by
                  cases among with
                  | head => exact absurd rfl here
                  | tail _ further => exact further
                have is_old : k.kind u = Kind.many := by simpa [here] using is
                have holds_old : h.held u = some c := by simpa [Heap.joined, here] using holds
                exact sees.manys u inside c is_old holds_old
            distinct := sees.distinct
            ways := by
              intro v among
              obtain ⟨a, mid, c, aims, way⟩ := sees.ways v among
              have other : (k.look v).root ≠ t := fun equal => fresh (equal ▸ way.rooted)
              refine ⟨a, mid, c, aims,
                way.moved (List.mem_cons_of_mem _ way.rooted) ?_ (fun _ _ => rfl)
                  (fun _ _ => rfl)⟩
              simp [Heap.joined, other] }

theorem drop_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {t : τ} (passed : allowed k (.drop t) = some after) :
    (h.step (.drop t)).Kept after := by
  simp only [allowed] at passed
  by_cases fine : (k.live.contains t && !k.rooted t) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨among, free⟩ := fine
    obtain ⟨b, holds⟩ := fits.holds t among
    have stashed := stash_fits fits among holds
    simp only [List.nil_append] at stashed
    have few :
        (Heap.living { h with held := fun x => if x = t then none else h.held x }) ≤ h.next := by
      show (List.range h.next).countP h.alive ≤ h.next
      have bound := List.countP_le_length (p := h.alive) (l := List.range h.next)
      simpa using bound
    obtain ⟨next, ran, fits_next, same, _⟩ :=
      letGo_fits h.next [b] [] _ few (by simpa using stashed)
    simp only [letGoAll] at ran
    simp only [Heap.step, holds]
    cases freed :
        letGo (h.next + 1) b { h with held := fun x => if x = t then none else h.held x } with
    | none => simp [freed] at ran
    | some result =>
      simp only [freed, Option.some.injEq] at ran
      subst ran
      simp only [Went.Kept]
      refine ⟨fits_next, ?_⟩
      exact
        { kinds := by
            intro u inside told c known holds_new
            have still := (fits.distinct.mem_erase_iff).mp inside
            rw [same.held] at holds_new
            have holds_old : h.held u = some c := by simpa [still.1] using holds_new
            rw [same.tag]
            exact sees.kinds u still.2 told c known holds_old
          manys := by
            intro u inside c is holds_new
            have still := (fits.distinct.mem_erase_iff).mp inside
            rw [same.held] at holds_new
            have holds_old : h.held u = some c := by simpa [still.1] using holds_new
            rw [same.tag]
            exact sees.manys u still.2 c is holds_old
          distinct := sees.distinct
          ways := by
            intro v inside
            obtain ⟨a, mid, c, aims, way⟩ := sees.ways v inside
            have other := not_rooted free inside
            refine ⟨a, mid, c, by rw [same.aim]; exact aims, way.moved ?_ ?_ ?_ ?_⟩
            · exact (fits.distinct.mem_erase_iff).mpr ⟨other, way.rooted⟩
            · rw [same.held]
              simp [other]
            · intro x _
              rw [same.kids]
            · intro x _
              rw [same.tag] }
  · rw [ite_eq_right fine] at passed
    cases passed

omit [DecidableEq τ] in
/-- The look one part deeper leads to what the part holds. -/
theorem Way.deeper {l : Look τ} {live : List τ} {h : Heap τ} {a b q : Nat} {mid : List Nat}
    (way : Way l live h a mid b) (held : q ∈ h.kids b) (told : Kind)
    (right : told.fits (h.tag q) = true) : Way (l.deeper told) live h a (mid ++ [b]) q :=
  { rooted := way.rooted
    top := way.top
    path := .down way.path held
    deps := by
      intro x among soft
      rcases List.mem_append.mp among with inside | last
      · rcases way.deps x inside soft with wide | dep
        · left
          simp only [Look.deeper]
          cases l.kind <;> simp [wide]
        · right
          simp only [Look.deeper]
          cases l.kind with
          | unknown => exact dep
          | many => exact dep
          | known g =>
            by_cases is : g.state = .soft
            · simp [is, dep]
            · simp [is, dep]
      · have same : x = b := by simpa using last
        subst same
        cases known : l.kind with
        | unknown =>
          left
          simp [Look.deeper, known]
        | many =>
          left
          simp [Look.deeper, known]
        | known g =>
          have tag := way.kind g known
          have is : g.state = .soft := by rw [← tag]; exact soft
          right
          simp [Look.deeper, known, is, tag]
    flat := by
      intro no
      simp [Look.deeper] at no
    kind := by
      intro g known
      have is : told = .known g := known
      subst is
      exact (by simpa [Kind.fits] using right : g = h.tag q).symm
    many := by
      intro is
      have same : told = .many := is
      subst same
      simpa [Kind.fits] using right }

theorem look_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {v : τ} {r : Ref τ} {part : Option Nat} {told : Kind}
    (passed : allowed k (.look v r part told) = some after) :
    (h.step (.look v r part told)).Kept after := by
  simp only [allowed] at passed
  by_cases fine : ((k.kindOf r).isSome && !k.looks.contains v) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨known, fresh⟩ := fine
    obtain ⟨kd, knows⟩ := Option.isSome_iff_exists.mp known
    obtain ⟨a, mid, b, leads, way, _⟩ := ref_way fits sees knows
    have lives := (way.lives fits).2.2
    have others : ∀ (aim : τ → Option Nat) (look : τ → Look τ) (w : τ), w ∈ k.looks →
        aim w = h.aim w → look w = k.look w →
        ∃ a mid b, aim w = some b ∧ Way (look w) k.live { h with aim := aim } a mid b := by
      intro aim look w inside same_aim same_look
      obtain ⟨a', mid', b', aims, way'⟩ := sees.ways w inside
      refine ⟨a', mid', b', same_aim.trans aims, ?_⟩
      rw [same_look]
      exact way'.moved way'.rooted rfl (fun _ _ => rfl) (fun _ _ => rfl)
    cases part with
    | none =>
      simp only [Heap.step, leads, lives, ite_true, Went.Kept]
      refine ⟨fits.aimed _, ?_⟩
      exact
        { kinds := sees.kinds
          manys := sees.manys
          distinct := List.nodup_cons.mpr ⟨fresh, sees.distinct⟩
          ways := by
            intro w among
            by_cases here : w = v
            · subst here
              refine ⟨a, mid, b, by simp, ?_⟩
              have moved := way.moved (after := { h with aim := fun x => if x = w then some b else h.aim x })
                way.rooted rfl (fun _ _ => rfl) (fun _ _ => rfl)
              simpa using moved
            · have inside : w ∈ k.looks := by
                cases among with
                | head => exact absurd rfl here
                | tail _ further => exact further
              exact others _ _ w inside (by simp [here]) (by simp [here]) }
    | some i =>
      simp only [Heap.step, leads, lives, ite_true]
      cases found : (h.kids b)[i]? with
      | none => simp [Went.Kept]
      | some q =>
        have held : q ∈ h.kids b := List.mem_of_getElem? found
        have breathes := fits.kid_lives lives held
        simp only [breathes, ite_true]
        by_cases right : told.fits (h.tag q) = true
        · simp only [right, ite_true, Went.Kept]
          refine ⟨fits.aimed _, ?_⟩
          exact
            { kinds := sees.kinds
              manys := sees.manys
              distinct := List.nodup_cons.mpr ⟨fresh, sees.distinct⟩
              ways := by
                intro w among
                by_cases here : w = v
                · subst here
                  refine ⟨a, mid ++ [b], q, by simp, ?_⟩
                  have deep := way.deeper held told right
                  have moved := deep.moved
                    (after := { h with aim := fun x => if x = w then some q else h.aim x })
                    deep.rooted rfl (fun _ _ => rfl) (fun _ _ => rfl)
                  simpa using moved
                · have inside : w ∈ k.looks := by
                    cases among with
                    | head => exact absurd rfl here
                    | tail _ further => exact further
                  exact others _ _ w inside (by simp [here]) (by simp [here]) }
        · simp [right, Went.Kept]
  · rw [ite_eq_right fine] at passed
    cases passed

theorem close_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {v : τ} (passed : allowed k (.close v) = some after) :
    (h.step (.close v)).Kept after := by
  simp only [allowed] at passed
  by_cases fine : k.looks.contains v = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp only [Heap.step, Went.Kept]
    refine ⟨fits.aimed _, ?_⟩
    exact
      { kinds := sees.kinds
        manys := sees.manys
        distinct := sees.distinct.erase v
        ways := by
          intro w inside
          have still := (sees.distinct.mem_erase_iff).mp inside
          obtain ⟨a, mid, b, aims, way⟩ := sees.ways w still.2
          exact ⟨a, mid, b, by simp [still.1, aims],
            way.moved way.rooted rfl (fun _ _ => rfl) (fun _ _ => rfl)⟩ }
  · rw [ite_eq_right fine] at passed
    cases passed

theorem forget_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} (passed : allowed k (.forget r) = some after) :
    (h.step (.forget r)).Kept after := by
  cases r with
  | held t =>
    simp only [allowed] at passed
    by_cases fine : k.live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      simp only [Heap.step, Went.Kept]
      refine ⟨fits, ?_⟩
      exact
        { kinds := by
            intro u among told c known holds
            by_cases here : u = t
            · simp [here] at known
            · have known_old : k.kind u = Kind.known told := by simpa [here] using known
              exact sees.kinds u among told c known_old holds
          manys := by
            intro u among c is holds
            by_cases here : u = t
            · simp [here] at is
            · have is_old : k.kind u = Kind.many := by simpa [here] using is
              exact sees.manys u among c is_old holds
          distinct := sees.distinct
          ways := sees.ways }
    · rw [ite_eq_right fine] at passed
      cases passed
  | seen v =>
    simp only [allowed] at passed
    by_cases fine : k.looks.contains v = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      simp only [Heap.step, Went.Kept]
      refine ⟨fits, ?_⟩
      exact
        { kinds := sees.kinds
          manys := sees.manys
          distinct := sees.distinct
          ways := by
            intro w among
            obtain ⟨a, mid, b, aims, way⟩ := sees.ways w among
            refine ⟨a, mid, b, aims, ?_⟩
            by_cases here : w = v
            · subst here
              simp only [ite_true]
              exact
                { rooted := way.rooted, top := way.top, path := way.path, deps := way.deps,
                  flat := way.flat, kind := by intro g known; cases known
                  many := by intro is; cases is }
            · simpa [here] using way }
    · rw [ite_eq_right fine] at passed
      cases passed

theorem narrow_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} {tag : Tag} (passed : allowed k (.narrow r tag) = some after) :
    (h.step (.narrow r tag)).Kept after := by
  cases r with
  | held t =>
    simp only [allowed] at passed
    by_cases fine : k.live.contains t = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : t ∈ k.live := by simpa using fine
      obtain ⟨b, holds⟩ := fits.holds t among
      have lives := fits.held_lives among holds
      simp only [Heap.step, Heap.block, holds, lives, ite_true]
      by_cases right : h.tag b = tag
      · simp only [right, ite_true, Went.Kept]
        refine ⟨fits, ?_⟩
        exact
          { kinds := by
              intro u inside told c known holds_u
              by_cases here : u = t
              · have same : Kind.known tag = Kind.known told := by simpa [here] using known
                cases same
                rw [here, holds] at holds_u
                cases holds_u
                exact right
              · have known_old : k.kind u = Kind.known told := by simpa [here] using known
                exact sees.kinds u inside told c known_old holds_u
            manys := by
              intro u inside c is holds_u
              by_cases here : u = t
              · simp [here] at is
              · have is_old : k.kind u = Kind.many := by simpa [here] using is
                exact sees.manys u inside c is_old holds_u
            distinct := sees.distinct
            ways := sees.ways }
      · simp [right, Went.Kept]
    · rw [ite_eq_right fine] at passed
      cases passed
  | seen v =>
    simp only [allowed] at passed
    by_cases fine : k.looks.contains v = true
    · simp only [fine, ite_true, Option.some.injEq] at passed
      subst passed
      have among : v ∈ k.looks := by simpa using fine
      obtain ⟨a, mid, b, aims, way⟩ := sees.ways v among
      have lives := (way.lives fits).2.2
      simp only [Heap.step, Heap.block, aims, lives, ite_true]
      by_cases right : h.tag b = tag
      · simp only [right, ite_true, Went.Kept]
        refine ⟨fits, ?_⟩
        exact
          { kinds := sees.kinds
            manys := sees.manys
            distinct := sees.distinct
            ways := by
              intro w inside
              by_cases here : w = v
              · subst here
                refine ⟨a, mid, b, aims, ?_⟩
                simp only [ite_true]
                exact
                  { rooted := way.rooted, top := way.top, path := way.path, deps := way.deps,
                    flat := way.flat
                    kind := by
                      intro g known
                      have same : Kind.known tag = Kind.known g := known
                      cases same
                      exact right
                    many := by intro is; cases is }
              · obtain ⟨a', mid', b', aims', way'⟩ := sees.ways w inside
                exact ⟨a', mid', b', aims', by simpa [here] using way'⟩ }
      · simp [right, Went.Kept]
    · rw [ite_eq_right fine] at passed
      cases passed

theorem put_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {r : Ref τ} {c : τ} (passed : allowed k (.put r c) = some after) :
    (h.step (.put r c)).Kept after := by
  simp only [allowed] at passed
  by_cases fine : (k.live.contains c && !k.rooted c && k.changeable r) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨⟨among, free⟩, may⟩ := fine
    obtain ⟨g, knows, _⟩ := changeable_cases may
    obtain ⟨p, leads, lives, _⟩ := ref_lives fits sees knows
    obtain ⟨q, holds⟩ := fits.holds c among
    simp only [Heap.step, leads, holds, lives, ite_true, Went.Kept]
    have below := fits.inside p lives
    have changed := fun x =>
      links_changed h.alive h.kids (fun y => if y = p then h.kids p ++ [q] else h.kids y) p x
        (by intro y differs; simp [differs]) (List.range h.next) List.nodup_range
        (List.mem_range.mpr below) lives
    refine ⟨?_, ?_⟩
    · exact
        { distinct := fits.distinct.erase c
          holds := by
            intro t inside
            have still := (fits.distinct.mem_erase_iff).mp inside
            obtain ⟨b, has⟩ := fits.holds t still.2
            exact ⟨b, by simp [still.1, has]⟩
          count := by
            intro x
            have was := fits.count x
            have less := grip_erased h.held c q x k.live fits.distinct among holds
            have more := changed x
            show h.count x =
              grip (fun y => if y = c then none else h.held y) (k.live.erase c) x +
                (links h.alive (fun y => if y = p then h.kids p ++ [q] else h.kids y)
                  (List.range h.next)).count x + ([] : List Nat).count x
            have whole : h.edges = links h.alive h.kids (List.range h.next) := rfl
            rw [whole] at was
            simp only [ite_true, List.count_append, List.count_singleton, List.count_nil,
              Nat.add_zero] at more was ⊢
            by_cases here : q = x
            · subst here
              simp at less more
              omega
            · simp [here] at less more
              omega
          alive := fits.alive
          inside := fits.inside
          sole := fits.sole }
    · exact
        { kinds := by
            intro u inside told b known holds_new
            have still := (fits.distinct.mem_erase_iff).mp inside
            have holds_old : h.held u = some b := by simpa [still.1] using holds_new
            exact sees.kinds u still.2 told b known holds_old
          manys := by
            intro u inside b is holds_new
            have still := (fits.distinct.mem_erase_iff).mp inside
            have holds_old : h.held u = some b := by simpa [still.1] using holds_new
            exact sees.manys u still.2 b is holds_old
          distinct := sees.distinct
          ways := by
            intro v inside
            obtain ⟨a, mid, b, aims, way⟩ := sees.ways v inside
            have other := not_rooted free inside
            have off := apart fits sees may leads inside way
            refine ⟨a, mid, b, aims, way.moved ?_ ?_ ?_ (fun _ _ => rfl)⟩
            · exact (fits.distinct.mem_erase_iff).mpr ⟨other, way.rooted⟩
            · simp [other]
            · intro x passes
              have differs : x ≠ p := fun same => off (same ▸ passes)
              simp [differs] }
  · rw [ite_eq_right fine] at passed
    cases passed

theorem take_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {t : τ} {r : Ref τ} {i : Nat} {told : Kind}
    (passed : allowed k (.take t r i told) = some after) :
    (h.step (.take t r i told)).Kept after := by
  simp only [allowed] at passed
  by_cases fine : (!k.live.contains t && k.changeable r) = true
  · simp only [fine, ite_true, Option.some.injEq] at passed
    subst passed
    simp at fine
    obtain ⟨fresh, may⟩ := fine
    obtain ⟨g, knows, _⟩ := changeable_cases may
    obtain ⟨p, leads, lives, _⟩ := ref_lives fits sees knows
    simp only [Heap.step, leads, lives, ite_true]
    cases found : (h.kids p)[i]? with
    | none => simp [Went.Kept]
    | some q =>
      simp only []
      by_cases right : told.fits (h.tag q) = true
      · simp only [right, ite_true, Went.Kept]
        have below := fits.inside p lives
        have changed := fun x =>
          links_changed h.alive h.kids
            (fun y => if y = p then (h.kids p).eraseIdx i else h.kids y) p x
            (by intro y differs; simp [differs]) (List.range h.next) List.nodup_range
            (List.mem_range.mpr below) lives
        have erased := fun x => count_eraseIdx q x (h.kids p) i found
        refine ⟨?_, ?_⟩
        · exact
            { distinct := List.nodup_cons.mpr ⟨fresh, fits.distinct⟩
              holds := by
                intro u among
                by_cases here : u = t
                · exact ⟨q, by simp [here]⟩
                · have inside : u ∈ k.live := by
                    cases among with
                    | head => exact absurd rfl here
                    | tail _ further => exact further
                  obtain ⟨b, has⟩ := fits.holds u inside
                  exact ⟨b, by simp [here, has]⟩
              count := by
                intro x
                have was := fits.count x
                have more := changed x
                have less := erased x
                have same : grip (fun y => if y = t then some q else h.held y) k.live x =
                    grip h.held k.live x := by
                  apply grip_same
                  intro u among
                  have other : u ≠ t := fun equal => fresh (equal ▸ among)
                  simp [other]
                have first : grip (fun y => if y = t then some q else h.held y) (t :: k.live) x =
                    grip (fun y => if y = t then some q else h.held y) k.live x +
                      (if q = x then 1 else 0) := by
                  unfold grip
                  rw [List.countP_cons]
                  simp
                show h.count x =
                  grip (fun y => if y = t then some q else h.held y) (t :: k.live) x +
                    (links h.alive (fun y => if y = p then (h.kids p).eraseIdx i else h.kids y)
                      (List.range h.next)).count x + ([] : List Nat).count x
                have whole : h.edges = links h.alive h.kids (List.range h.next) := rfl
                rw [whole] at was
                rw [first, same]
                simp only [ite_true, List.count_nil, Nat.add_zero] at more was ⊢
                omega
              alive := fits.alive
              inside := fits.inside
              sole := fits.sole }
        · exact
            { kinds := by
                intro u among known_tag b known holds_new
                by_cases here : u = t
                · have same : told = Kind.known known_tag := by simpa [here] using known
                  have at_q : some q = some b := by simpa [here] using holds_new
                  cases at_q
                  subst same
                  exact (by simpa [Kind.fits] using right : known_tag = h.tag q).symm
                · have inside : u ∈ k.live := by
                    cases among with
                    | head => exact absurd rfl here
                    | tail _ further => exact further
                  have known_old : k.kind u = Kind.known known_tag := by simpa [here] using known
                  have holds_old : h.held u = some b := by simpa [here] using holds_new
                  exact sees.kinds u inside known_tag b known_old holds_old
              manys := by
                intro u among b is holds_new
                by_cases here : u = t
                · have same : told = Kind.many := by simpa [here] using is
                  have at_q : some q = some b := by simpa [here] using holds_new
                  cases at_q
                  subst same
                  simpa [Kind.fits] using right
                · have inside : u ∈ k.live := by
                    cases among with
                    | head => exact absurd rfl here
                    | tail _ further => exact further
                  have is_old : k.kind u = Kind.many := by simpa [here] using is
                  have holds_old : h.held u = some b := by simpa [here] using holds_new
                  exact sees.manys u inside b is_old holds_old
              distinct := sees.distinct
              ways := by
                intro v inside
                obtain ⟨a, mid, b, aims, way⟩ := sees.ways v inside
                have other : (k.look v).root ≠ t := fun equal => fresh (equal ▸ way.rooted)
                have off := apart fits sees may leads inside way
                refine ⟨a, mid, b, aims,
                  way.moved (List.mem_cons_of_mem _ way.rooted) ?_ ?_ (fun _ _ => rfl)⟩
                · simp [other]
                · intro x passes
                  have differs : x ≠ p := fun same => off (same ▸ passes)
                  simp [differs] }
      · simp [right, Went.Kept]
  · rw [ite_eq_right fine] at passed
    cases passed

theorem freeze_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {t : τ} (passed : allowed k (.freeze t) = some after) :
    (h.step (.freeze t)).Kept after := by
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
        obtain ⟨b, holds⟩ := fits.holds t among
        have lives := fits.held_lives among holds
        have tag := sees.kinds t among g b knows holds
        have sole : (h.tag b).state = .sole := by rw [tag]; exact one
        simp only [Heap.step, holds, lives, ite_true, Went.Kept]
        refine ⟨?_, ?_⟩
        · exact
            { distinct := fits.distinct
              holds := fits.holds
              count := fits.count
              alive := fits.alive
              inside := fits.inside
              sole := by
                intro x is
                have told : (if x = b then { h.tag b with state := State.fixed } else h.tag x).state =
                    State.sole := is
                by_cases here : x = b
                · simp [here] at told
                · simp [here] at told
                  exact fits.sole x told }
        · exact
            { kinds := by
                intro u inside told c known holds_u
                by_cases here : u = t
                · have same : Kind.known { g with state := State.fixed } = Kind.known told := by
                    simpa [here] using known
                  rw [here, holds] at holds_u
                  cases holds_u
                  cases same
                  show (if b = b then { h.tag b with state := State.fixed } else h.tag b) = _
                  simp [tag]
                · have known_old : k.kind u = Kind.known told := by simpa [here] using known
                  have differs : c ≠ b := by
                    intro same
                    subst same
                    have counted := fits.count c
                    simp only [List.count_nil, Nat.add_zero] at counted
                    have top := fits.sole c sole
                    have two := grip_two h.held u t c k.live fits.distinct inside among here
                      holds_u holds
                    omega
                  show (if c = b then { h.tag b with state := State.fixed } else h.tag c) = told
                  simp [differs]
                  exact sees.kinds u inside told c known_old holds_u
              manys := by
                intro u inside c is holds_u
                by_cases here : u = t
                · simp [here] at is
                · have is_old : k.kind u = Kind.many := by simpa [here] using is
                  show (if c = b then { h.tag b with state := State.fixed } else h.tag c).state ≠
                    State.sole
                  by_cases same : c = b
                  · simp [same]
                  · simp only [same, ite_false]
                    exact sees.manys u inside c is_old holds_u
              distinct := sees.distinct
              ways := by
                intro v inside
                obtain ⟨a, mid, c, aims, way⟩ := sees.ways v inside
                have other := not_rooted free inside
                refine ⟨a, mid, c, aims,
                  way.moved way.rooted rfl (fun _ _ => rfl) ?_⟩
                intro x on
                have differs : x ≠ b := by
                  intro same
                  subst same
                  exact other (sole_root fits among holds sole way on)
                simp [differs] }
      · rw [ite_eq_right one] at passed
        cases passed
  · rw [ite_eq_right fine] at passed
    cases passed

theorem make_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    {t : τ} {tag : Tag} {kids : List τ} (passed : allowed k (.make t tag kids) = some after) :
    (h.step (.make t tag kids)).Kept after := by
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
        obtain ⟨blocks, mid, ran, fits_mid⟩ := moved_fits kids k.live left [] h fits left_is
        obtain ⟨lives_same, counts_same, kids_same, tags_same, next_same, aim_same, held_same⟩ :=
          moved_same kids h blocks mid ran
        simp only [List.nil_append] at fits_mid
        simp only [Heap.step, ran, Went.Kept]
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
        have members := gone_left kids k.live left fits.distinct left_is
        refine ⟨?_, ?_⟩
        · exact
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
                have first :
                    grip (fun y => if y = t then some mid.next else mid.held y) (t :: left) x =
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
              inside := by
                intro x lives
                have either : (x == mid.next || mid.alive x) = true := lives
                show x < mid.next + 1
                by_cases here : x = mid.next
                · omega
                · simp [here] at either
                  have under := fits_mid.inside x either
                  omega
              sole := by
                intro x is
                have told : (if x = mid.next then tag else mid.tag x).state = State.sole := is
                show (if x = mid.next then 1 else mid.count x) ≤ 1
                by_cases here : x = mid.next
                · simp [here]
                · simp [here] at told ⊢
                  exact fits_mid.sole x told }
        · have old : ∀ x, h.alive x = true → x ≠ mid.next := by
            intro x lives same
            have under := fits.inside x lives
            rw [same, next_same] at under
            exact Nat.lt_irrefl _ under
          exact
            { kinds := by
                intro u among told c known holds_new
                by_cases here : u = t
                · have same : Kind.known tag = Kind.known told := by simpa [here] using known
                  have at_new : some mid.next = some c := by simpa [here] using holds_new
                  cases same
                  cases at_new
                  simp
                · have inside : u ∈ left := by
                    cases among with
                    | head => exact absurd rfl here
                    | tail _ further => exact further
                  have was := (members u).mp inside
                  have known_old : k.kind u = Kind.known told := by simpa [here] using known
                  have holds_mid : mid.held u = some c := by simpa [here] using holds_new
                  rw [held_same u was.2] at holds_mid
                  have differs := old c (fits.held_lives was.1 holds_mid)
                  show (if c = mid.next then tag else mid.tag c) = told
                  simp [differs]
                  rw [tags_same]
                  exact sees.kinds u was.1 told c known_old holds_mid
              manys := by
                intro u among c is holds_new
                by_cases here : u = t
                · simp [here] at is
                · have inside : u ∈ left := by
                    cases among with
                    | head => exact absurd rfl here
                    | tail _ further => exact further
                  have was := (members u).mp inside
                  have is_old : k.kind u = Kind.many := by simpa [here] using is
                  have holds_mid : mid.held u = some c := by simpa [here] using holds_new
                  rw [held_same u was.2] at holds_mid
                  have differs := old c (fits.held_lives was.1 holds_mid)
                  show (if c = mid.next then tag else mid.tag c).state ≠ State.sole
                  simp only [differs, ite_false]
                  rw [tags_same]
                  exact sees.manys u was.1 c is_old holds_mid
              distinct := sees.distinct
              ways := by
                intro v inside
                obtain ⟨a, way_mid, b, aims, way⟩ := sees.ways v inside
                have away : (k.look v).root ∉ kids := by
                  intro among
                  have one : k.rooted (k.look v).root = false := by
                    have all := List.any_eq_false.mp (by simpa using under) _ among
                    simpa using all
                  exact not_rooted one inside rfl
                have kept := (members (k.look v).root).mpr ⟨way.rooted, away⟩
                have other : (k.look v).root ≠ t := fun equal => fresh (equal ▸ kept)
                obtain ⟨_, passes, ends⟩ := way.lives fits
                refine ⟨a, way_mid, b, by show mid.aim v = some b; rw [aim_same]; exact aims,
                  way.moved (List.mem_cons_of_mem _ kept) ?_ ?_ ?_⟩
                · show (if (k.look v).root = t then some mid.next else mid.held (k.look v).root) =
                    h.held (k.look v).root
                  simp [other]
                  exact held_same _ away
                · intro x on
                  have differs := old x (passes x on)
                  show (if x = mid.next then blocks else mid.kids x) = h.kids x
                  simp [differs]
                  rw [kids_same]
                · intro x on
                  have lives : h.alive x = true := by
                    rcases on with inside_way | last
                    · exact passes x inside_way
                    · rw [last]
                      exact ends
                  have differs := old x lives
                  show (if x = mid.next then tag else mid.tag x) = h.tag x
                  simp [differs]
                  rw [tags_same] }

/-- One step: when the check lets the event pass, the machine makes no memory error, and
what the check knows fits the memory after it. -/
theorem step_kept {k after : Known τ} {h : Heap τ} (fits : Fits k.live h []) (sees : Sees k h)
    (event : Event τ) (passed : allowed k event = some after) : (h.step event).Kept after := by
  cases event with
  | make t tag kids => exact make_kept fits sees passed
  | share t r => exact share_kept fits sees passed
  | use r => exact use_kept fits sees passed
  | drop t => exact drop_kept fits sees passed
  | look v r part told => exact look_kept fits sees passed
  | close v => exact close_kept fits sees passed
  | put r c => exact put_kept fits sees passed
  | take t r i told => exact take_kept fits sees passed
  | freeze t => exact freeze_kept fits sees passed
  | forget r => exact forget_kept fits sees passed
  | narrow r tag => exact narrow_kept fits sees passed

omit [DecidableEq τ] in
/-- Before the first event the check knows nothing, and that fits the empty memory. -/
theorem initial_sees : Sees (Known.initial : Known τ) Heap.initial :=
  { kinds := by simp [Known.initial]
    manys := by simp [Known.initial]
    distinct := List.nodup_nil
    ways := by simp [Known.initial] }

/-- The whole run: no memory error, and what the check knows fits the memory at the end. -/
theorem run_kept :
    ∀ (events : List (Event τ)) {k last : Known τ} {h : Heap τ}, Fits k.live h [] → Sees k h →
      allowedAll k events = some last → (h.run events).Kept last
  | [], k, last, h, fits, sees, passed => by
    simp only [allowedAll, Option.some.injEq] at passed
    subst passed
    exact ⟨fits, sees⟩
  | event :: rest, k, last, h, fits, sees, passed => by
    unfold allowedAll at passed
    cases stepped : allowed k event with
    | none => simp [stepped] at passed
    | some after =>
      simp only [stepped, Option.bind] at passed
      have moved := step_kept fits sees event stepped
      unfold Heap.run
      cases went : h.step event with
      | error => simp [went, Went.Kept] at moved
      | stopped => simp [Went.Kept]
      | on next =>
        simp only [went, Went.Kept] at moved
        exact run_kept rest moved.1 moved.2 passed

/-- No memory error on the way. -/
def Went.Safe : Went τ → Prop
  | .error => False
  | _ => True

/-- The claim: when the check lets the events pass, no block is touched after it was freed
and none is freed twice. The blocks may change what they hold, many may hold a block that
changes, and a block may be used through a look or as an `unknown`. -/
theorem shared_is_safe (events : List (Event τ)) (last : Known τ)
    (passed : allowedAll Known.initial events = some last) : (Heap.initial.run events).Safe := by
  have ran := run_kept events initial_fits initial_sees passed
  cases went : Heap.initial.run events with
  | error => simp [went, Went.Kept] at ran
  | stopped => simp [Went.Safe]
  | on final => simp [Went.Safe]

/-- The tag does not lie, and the looks do not hang. At the end of a run the check let
pass: a holder of which the check knows the tag holds an alive block with that tag, and
every look leads to an alive block, with the tag the check knows of it; and a block the
check takes for one that many may hold is not a sole one. What the check knows of a block
it learned when the block was made, when it was closed, or by a test of its tag. -/
theorem shared_is_true (events : List (Event τ)) (last : Known τ)
    (passed : allowedAll Known.initial events = some last) :
    match Heap.initial.run events with
    | .on final =>
      (∀ t ∈ last.live, ∃ b, final.held t = some b ∧ final.alive b = true ∧
        (∀ g, last.kind t = .known g → final.tag b = g) ∧
        (last.kind t = .many → (final.tag b).state ≠ .sole)) ∧
      (∀ v ∈ last.looks, ∃ b, final.aim v = some b ∧ final.alive b = true ∧
        (∀ g, (last.look v).kind = .known g → final.tag b = g) ∧
        ((last.look v).kind = .many → (final.tag b).state ≠ .sole))
    | _ => True := by
  have ran := run_kept events initial_fits initial_sees passed
  cases went : Heap.initial.run events with
  | error => trivial
  | stopped => trivial
  | on final =>
    simp only [went, Went.Kept] at ran
    obtain ⟨fits, sees⟩ := ran
    refine ⟨?_, ?_⟩
    · intro t among
      obtain ⟨b, holds⟩ := fits.holds t among
      exact ⟨b, holds, fits.held_lives among holds,
        fun g known => sees.kinds t among g b known holds,
        fun is => sees.manys t among b is holds⟩
    · intro v among
      obtain ⟨a, mid, b, aims, way⟩ := sees.ways v among
      exact ⟨b, aims, (way.lives fits).2.2, way.kind, way.many⟩

/-! Nothing is left: the classes have levels. -/

/-- A step that makes nothing new: no block comes to life, no block holds more than it
held, and the class of every block is what it was. -/
structure Shrinks (h after : Heap τ) : Prop where
  alive : ∀ x, after.alive x = true → h.alive x = true
  kids : ∀ x q, q ∈ after.kids x → q ∈ h.kids x
  cls : ∀ x, (after.tag x).cls = (h.tag x).cls

omit [DecidableEq τ] in
theorem Shrinks.same (h : Heap τ) : Shrinks h h :=
  ⟨fun _ lives => lives, fun _ _ among => among, fun _ => rfl⟩

omit [DecidableEq τ] in
theorem Shrinks.then {h mid after : Heap τ} (first : Shrinks h mid) (second : Shrinks mid after) :
    Shrinks h after :=
  ⟨fun x lives => first.alive x (second.alive x lives),
    fun x q among => first.kids x q (second.kids x q among),
    fun x => (second.cls x).trans (first.cls x)⟩

omit [DecidableEq τ] in
theorem letGoAll_shrinks (one : Nat → Heap τ → Option (Heap τ))
    (good : ∀ b h after, one b h = some after → Shrinks h after) :
    ∀ (blocks : List Nat) (h after : Heap τ), letGoAll one blocks h = some after →
      Shrinks h after
  | [], h, after, went => by
    simp only [letGoAll, Option.some.injEq] at went
    subst went
    exact Shrinks.same h
  | b :: rest, h, after, went => by
    unfold letGoAll at went
    cases stepped : one b h with
    | none => simp [stepped] at went
    | some mid =>
      simp only [stepped] at went
      exact (good b h mid stepped).then (letGoAll_shrinks one good rest mid after went)

omit [DecidableEq τ] in
/-- Freeing makes nothing new. -/
theorem letGo_shrinks :
    ∀ (fuel b : Nat) (h after : Heap τ), letGo fuel b h = some after → Shrinks h after
  | 0, b, h, after, went => by simp [letGo] at went
  | fuel + 1, b, h, after, went => by
    unfold letGo at went
    by_cases lives : h.alive b = true
    · simp only [lives, ite_true] at went
      by_cases last : h.count b ≤ 1
      · simp only [last, ite_true] at went
        have deeper := letGoAll_shrinks (letGo fuel) (letGo_shrinks fuel) _ _ _ went
        have first :
            Shrinks h
              { h with
                alive := fun x => x != b && h.alive x
                count := fun x => if x = b then 0 else h.count x } := by
          refine ⟨?_, fun _ _ among => among, fun _ => rfl⟩
          intro x still
          have both : (x != b && h.alive x) = true := still
          simp at both
          exact both.2
        exact first.then deeper
      · simp only [last, ite_false, Option.some.injEq] at went
        subst went
        exact ⟨fun _ still => still, fun _ _ among => among, fun _ => rfl⟩
    · simp [lives] at went

/-- Every step but `make` and `put` makes nothing new. -/
theorem step_shrinks {h next : Heap τ} {event : Event τ} (went : h.step event = .on next)
    (calm : match event with
      | .make _ _ _ => False
      | .put _ _ => False
      | _ => True) : Shrinks h next := by
  cases event with
  | make t tag kids => exact absurd calm id
  | put r c => exact absurd calm id
  | share t r =>
    simp only [Heap.step] at went
    split at went
    · split at went
      · cases went
        exact ⟨fun _ lives => lives, fun _ _ among => among, fun _ => rfl⟩
      · cases went
    · cases went
  | use r =>
    simp only [Heap.step] at went
    split at went
    · split at went
      · cases went
        exact Shrinks.same h
      · cases went
    · cases went
  | drop t =>
    simp only [Heap.step] at went
    split at went
    · split at went
      · rename_i freed
        cases went
        have less := letGo_shrinks _ _ _ _ freed
        exact ⟨less.alive, less.kids, less.cls⟩
      · cases went
    · cases went
  | look v r part told =>
    simp only [Heap.step] at went
    split at went
    · split at went
      · split at went
        · cases went
          exact ⟨fun _ lives => lives, fun _ _ among => among, fun _ => rfl⟩
        · split at went
          · split at went
            · split at went
              · cases went
                exact ⟨fun _ lives => lives, fun _ _ among => among, fun _ => rfl⟩
              · cases went
            · cases went
          · cases went
      · cases went
    · cases went
  | close v =>
    simp only [Heap.step] at went
    cases went
    exact ⟨fun _ lives => lives, fun _ _ among => among, fun _ => rfl⟩
  | take t r i told =>
    simp only [Heap.step] at went
    split at went
    · rename_i b _
      split at went
      · split at went
        · split at went
          · cases went
            refine ⟨fun _ lives => lives, ?_, fun _ => rfl⟩
            intro x q among
            have held : q ∈ (if x = b then (h.kids b).eraseIdx i else h.kids x) := among
            by_cases here : x = b
            · simp only [here, ite_true] at held
              rw [here]
              exact List.mem_of_mem_eraseIdx held
            · simpa [here] using held
          · cases went
        · cases went
      · cases went
    · cases went
  | freeze t =>
    simp only [Heap.step] at went
    split at went
    · rename_i b _
      split at went
      · cases went
        refine ⟨fun _ lives => lives, fun _ _ among => among, ?_⟩
        intro x
        show ((if x = b then { h.tag b with state := State.fixed } else h.tag x)).cls = (h.tag x).cls
        by_cases here : x = b
        · simp [here]
        · simp [here]
      · cases went
    · cases went
  | forget r =>
    simp only [Heap.step] at went
    cases went
    exact Shrinks.same h
  | narrow r tag =>
    simp only [Heap.step] at went
    split at went
    · split at went
      · split at went
        · cases went
          exact Shrinks.same h
        · cases went
      · cases went
    · cases went

/-- The classes have levels, and the blocks keep to them: what a block holds is of a lower
class, or of a class that is not higher and was made before the block. So no block holds
itself, whatever way round. -/
structure Tiers (level : Nat → Nat) (h : Heap τ) : Prop where
  down : ∀ p, h.alive p = true → ∀ q ∈ h.kids p,
    level (h.tag q).cls < level (h.tag p).cls ∨
      (level (h.tag q).cls ≤ level (h.tag p).cls ∧ q < p)

omit [DecidableEq τ] in
theorem Tiers.shrunk {level : Nat → Nat} {h after : Heap τ} (tiers : Tiers level h)
    (less : Shrinks h after) : Tiers level after := by
  constructor
  intro p lives q among
  rw [less.cls q, less.cls p]
  exact tiers.down p (less.alive p lives) q (less.kids p q among)

/-- The levels are kept when a block is made or filled: what goes into a block that changes
is of a lower class, and what a fixed block is made of is of a class that is not higher. -/
def ranked (level : Nat → Nat) (k : Known τ) : Event τ → Bool
  | .make _ tag kids =>
    kids.all fun c =>
      match k.kind c with
      | .known g =>
        if tag.state = .fixed then decide (level g.cls ≤ level tag.cls)
        else decide (level g.cls < level tag.cls)
      | .unknown => false
      | .many => false
  | .put r c =>
    match k.kindOf r with
    | some (.known g) =>
      match k.kind c with
      | .known inner => decide (level inner.cls < level g.cls)
      | .unknown => false
      | .many => false
    | _ => false
  | _ => true

def rankedAll (level : Nat → Nat) (k : Known τ) : List (Event τ) → Bool
  | [] => true
  | event :: rest =>
    ranked level k event &&
      match allowed k event with
      | some after => rankedAll level after rest
      | none => false

/-- The blocks the holders gave up are the blocks they held. -/
theorem moved_blocks :
    ∀ (kids : List τ) (h : Heap τ) (blocks : List Nat) (after : Heap τ),
      h.moved kids = some (blocks, after) → ∀ q ∈ blocks, ∃ c, c ∈ kids ∧ h.held c = some q
  | [], h, blocks, after, went => by
    simp only [Heap.moved, Option.some.injEq, Prod.mk.injEq] at went
    obtain ⟨none, _⟩ := went
    subst none
    simp
  | k :: rest, h, blocks, after, went => by
    unfold Heap.moved at went
    cases holds : h.held k with
    | none => simp [holds] at went
    | some b =>
      simp only [holds] at went
      cases further :
          ({ h with held := fun x => if x = k then none else h.held x }).moved rest with
      | none => simp [further] at went
      | some pair =>
        obtain ⟨others, mid⟩ := pair
        simp only [further, Option.some.injEq, Prod.mk.injEq] at went
        obtain ⟨same, _⟩ := went
        subst same
        intro q among
        rcases List.mem_cons.mp among with first | later
        · exact ⟨k, by simp, by rw [first]; exact holds⟩
        · obtain ⟨c, inside, has⟩ := moved_blocks rest _ others mid further q later
          have told : (if c = k then none else h.held c) = some q := has
          by_cases here : c = k
          · simp [here] at told
          · exact ⟨c, by simp [inside], by simpa [here] using told⟩

/-- The holders that are given away lived. -/
theorem gone_mem :
    ∀ (kids live left : List τ), gone live kids = some left → ∀ c ∈ kids, c ∈ live
  | [], _, _, _ => by simp
  | k :: rest, live, left, went => by
    unfold gone at went
    by_cases among : live.contains k = true
    · simp only [among, ite_true] at went
      intro c inside
      rcases List.mem_cons.mp inside with first | later
      · rw [first]
        simpa using among
      · exact List.mem_of_mem_erase (gone_mem rest (live.erase k) left went c later)
    · simp at went among
      exact absurd went.1 among

theorem make_tiers {level : Nat → Nat} {k after : Known τ} {h : Heap τ}
    (fits : Fits k.live h []) (sees : Sees k h) (tiers : Tiers level h) {t : τ} {tag : Tag}
    {kids : List τ} (passed : allowed k (.make t tag kids) = some after)
    (good : ranked level k (.make t tag kids) = true) :
    match h.step (.make t tag kids) with
    | .on next => Tiers level next
    | _ => True := by
  simp only [allowed] at passed
  by_cases under : kids.any k.rooted = true
  · rw [ite_eq_left under] at passed
    cases passed
  · rw [ite_eq_right under] at passed
    cases left_is : gone k.live kids with
    | none => simp [left_is] at passed
    | some left =>
      obtain ⟨blocks, mid, ran, fits_mid⟩ := moved_fits kids k.live left [] h fits left_is
      obtain ⟨lives_same, _, kids_same, tags_same, next_same, _, _⟩ :=
        moved_same kids h blocks mid ran
      simp only [Heap.step, ran]
      have old : ∀ x, h.alive x = true → x < mid.next := by
        intro x lives
        have under := fits.inside x lives
        rw [next_same]
        exact under
      have given := moved_blocks kids h blocks mid ran
      have lived := gone_mem kids k.live left left_is
      simp only [ranked] at good
      constructor
      intro p lives q among
      have breathes : (p == mid.next || mid.alive p) = true := lives
      have held : q ∈ (if p = mid.next then blocks else mid.kids p) := among
      show level ((if q = mid.next then tag else mid.tag q)).cls <
          level ((if p = mid.next then tag else mid.tag p)).cls ∨
        (level ((if q = mid.next then tag else mid.tag q)).cls ≤
          level ((if p = mid.next then tag else mid.tag p)).cls ∧ q < p)
      by_cases here : p = mid.next
      · simp only [here, ite_true] at held ⊢
        obtain ⟨c, inside, holds⟩ := given q held
        have alive_q : h.alive q = true := fits.held_lives (lived c inside) holds
        have below := old q alive_q
        have differs : q ≠ mid.next := by omega
        simp only [differs, ite_false]
        rw [tags_same]
        have one := List.all_eq_true.mp good c inside
        cases known : k.kind c with
        | unknown => simp [known] at one
        | many => simp [known] at one
        | known g =>
          have tag_q := sees.kinds c (lived c inside) g q known holds
          rw [tag_q]
          simp only [known] at one
          by_cases fixed : tag.state = .fixed
          · simp [fixed] at one
            exact .inr ⟨one, below⟩
          · simp [fixed] at one
            exact .inl one
      · simp only [here, ite_false] at held ⊢
        have alive_p : h.alive p = true := by
          simp [here] at breathes
          rw [← lives_same]
          exact breathes
        rw [kids_same] at held
        have alive_q := fits.kid_lives alive_p held
        have below := old q alive_q
        have differs : q ≠ mid.next := by omega
        simp only [differs, ite_false]
        rw [tags_same]
        exact tiers.down p alive_p q held

theorem put_tiers {level : Nat → Nat} {k after : Known τ} {h : Heap τ}
    (fits : Fits k.live h []) (sees : Sees k h) (tiers : Tiers level h) {r : Ref τ} {c : τ}
    (passed : allowed k (.put r c) = some after)
    (good : ranked level k (.put r c) = true) :
    match h.step (.put r c) with
    | .on next => Tiers level next
    | _ => True := by
  simp only [allowed] at passed
  by_cases fine : (k.live.contains c && !k.rooted c && k.changeable r) = true
  · simp at fine
    obtain ⟨⟨among, _⟩, may⟩ := fine
    obtain ⟨g, knows, _⟩ := changeable_cases may
    obtain ⟨p, leads, lives, tagged⟩ := ref_lives fits sees knows
    obtain ⟨q, holds⟩ := fits.holds c among
    simp only [Heap.step, leads, holds, lives, ite_true]
    simp only [ranked, knows] at good
    cases known : k.kind c with
    | unknown => simp [known] at good
    | many => simp [known] at good
    | known inner =>
      simp [known] at good
      have tag_q := sees.kinds c among inner q known holds
      have tag_p := tagged g rfl
      constructor
      intro x alive_x y inside
      have held : y ∈ (if x = p then h.kids p ++ [q] else h.kids x) := inside
      show level (h.tag y).cls < level (h.tag x).cls ∨
        (level (h.tag y).cls ≤ level (h.tag x).cls ∧ y < x)
      by_cases here : x = p
      · simp only [here, ite_true] at held
        rw [here]
        rcases List.mem_append.mp held with before | last
        · exact tiers.down p lives y before
        · have same : y = q := by simpa using last
          rw [same, tag_q, tag_p]
          exact .inl good
      · simp only [here, ite_false] at held
        exact tiers.down x alive_x y held
  · rw [ite_eq_right fine] at passed
    cases passed

/-- One step keeps the levels. -/
theorem step_tiers {level : Nat → Nat} {k after : Known τ} {h : Heap τ}
    (fits : Fits k.live h []) (sees : Sees k h) (tiers : Tiers level h) (event : Event τ)
    (passed : allowed k event = some after) (good : ranked level k event = true) :
    match h.step event with
    | .on next => Tiers level next
    | _ => True := by
  cases went : h.step event with
  | error => trivial
  | stopped => trivial
  | on next =>
    cases event with
    | make t tag kids =>
      have made := make_tiers fits sees tiers passed good
      simpa [went] using made
    | put r c =>
      have filled := put_tiers fits sees tiers passed good
      simpa [went] using filled
    | share t r => exact tiers.shrunk (step_shrinks went trivial)
    | use r => exact tiers.shrunk (step_shrinks went trivial)
    | drop t => exact tiers.shrunk (step_shrinks went trivial)
    | look v r part told => exact tiers.shrunk (step_shrinks went trivial)
    | close v => exact tiers.shrunk (step_shrinks went trivial)
    | take t r i told => exact tiers.shrunk (step_shrinks went trivial)
    | freeze t => exact tiers.shrunk (step_shrinks went trivial)
    | forget r => exact tiers.shrunk (step_shrinks went trivial)
    | narrow r tag => exact tiers.shrunk (step_shrinks went trivial)

/-- The whole run keeps the levels. -/
theorem run_tiers {level : Nat → Nat} :
    ∀ (events : List (Event τ)) {k last : Known τ} {h : Heap τ}, Fits k.live h [] → Sees k h →
      Tiers level h → allowedAll k events = some last → rankedAll level k events = true →
      match h.run events with
      | .on final => Tiers level final
      | _ => True
  | [], k, last, h, _, _, tiers, _, _ => by
    simp only [Heap.run]
    exact tiers
  | event :: rest, k, last, h, fits, sees, tiers, passed, good => by
    unfold allowedAll at passed
    unfold rankedAll at good
    cases stepped : allowed k event with
    | none => simp [stepped] at passed
    | some after =>
      simp only [stepped, Option.bind] at passed
      simp only [stepped, Bool.and_eq_true] at good
      have kept := step_kept fits sees event stepped
      have level_kept := step_tiers fits sees tiers event stepped good.1
      unfold Heap.run
      cases went : h.step event with
      | error => trivial
      | stopped => trivial
      | on next =>
        simp only [went, Went.Kept] at kept level_kept
        exact run_tiers rest kept.1 kept.2 level_kept passed good.2

/-- Of some numbers one is the greatest by a measure. -/
theorem exists_max (measure : Nat → Nat) :
    ∀ (blocks : List Nat), blocks ≠ [] →
      ∃ m, m ∈ blocks ∧ ∀ x ∈ blocks, measure x ≤ measure m
  | [], full => absurd rfl full
  | [a], _ => ⟨a, by simp, by simp⟩
  | a :: b :: rest, _ => by
    obtain ⟨m, among, most⟩ := exists_max measure (b :: rest) (by simp)
    by_cases more : measure m ≤ measure a
    · refine ⟨a, by simp, ?_⟩
      intro x inside
      rcases List.mem_cons.mp inside with first | later
      · rw [first]
        exact Nat.le_refl _
      · exact Nat.le_trans (most x later) more
    · refine ⟨m, List.mem_cons_of_mem _ among, ?_⟩
      intro x inside
      rcases List.mem_cons.mp inside with first | later
      · rw [first]
        omega
      · exact most x later

omit [DecidableEq τ] in
/-- With no holder left and the levels kept, no block is alive: a block that is alive is
held by a block that is alive and stands higher, and there is a highest one. -/
theorem none_alive {level : Nat → Nat} {h : Heap τ} (fits : Fits ([] : List τ) h [])
    (tiers : Tiers level h) : ∀ b, h.alive b = false := by
  intro b
  cases lives : h.alive b with
  | false => rfl
  | true =>
    have below := fits.inside b lives
    have full : (List.range h.next).filter h.alive ≠ [] := by
      intro empty
      have inside : b ∈ (List.range h.next).filter h.alive :=
        List.mem_filter.mpr ⟨List.mem_range.mpr below, lives⟩
      rw [empty] at inside
      simp at inside
    obtain ⟨m, among, most⟩ :=
      exists_max (fun x => level (h.tag x).cls * h.next + x) _ full
    have alive_m : h.alive m = true := (List.mem_filter.mp among).2
    have below_m : m < h.next := List.mem_range.mp (List.mem_filter.mp among).1
    have counted := fits.count m
    have told := fits.alive m
    rw [alive_m] at told
    simp [grip] at counted told
    have linked : m ∈ h.edges := List.count_pos_iff.mp (by omega)
    obtain ⟨p, in_range, alive_p, held⟩ := links_mem linked
    have top : level (h.tag p).cls * h.next + p ≤ level (h.tag m).cls * h.next + m :=
      most p (List.mem_filter.mpr ⟨in_range, alive_p⟩)
    rcases tiers.down p alive_p m held with lower | ⟨level_le, earlier⟩
    · have step : (level (h.tag m).cls + 1) * h.next ≤ level (h.tag p).cls * h.next :=
        Nat.mul_le_mul_right _ lower
      have open_up : (level (h.tag m).cls + 1) * h.next =
          level (h.tag m).cls * h.next + h.next := by
        rw [Nat.add_mul, Nat.one_mul]
      omega
    · have step : level (h.tag m).cls * h.next ≤ level (h.tag p).cls * h.next :=
        Nat.mul_le_mul_right _ level_le
      omega

omit [DecidableEq τ] in
theorem initial_tiers (level : Nat → Nat) : Tiers level (Heap.initial : Heap τ) := by
  constructor
  intro p lives
  simp [Heap.initial] at lives

/-- The claim about what is left. With blocks that change, a circle of blocks can be made,
and a circle is never freed. When the classes have levels and the program keeps to them,
no circle can be made: at the end, with no holder left, no block is alive. A circle of
blocks needs a circle of classes that passes a class whose blocks change. -/
theorem shared_is_empty (level : Nat → Nat) (events : List (Event τ)) (last : Known τ)
    (passed : allowedAll Known.initial events = some last)
    (good : rankedAll level Known.initial events = true) (none_left : last.live = []) :
    match Heap.initial.run events with
    | .on final => ∀ b, final.alive b = false
    | _ => True := by
  have ran := run_kept events initial_fits initial_sees passed
  have levels := run_tiers events initial_fits initial_sees (initial_tiers level) passed good
  cases went : Heap.initial.run events with
  | error => trivial
  | stopped => trivial
  | on final =>
    simp only [went, Went.Kept] at ran levels
    have fits := ran.1
    rw [none_left] at fits
    exact none_alive fits levels

/-! Examples: the check lets the good ones pass, it refuses the bad ones, and on the machine
those really touch a block that is not alive. -/

/-- The check lets the events pass. -/
def accepts (events : List (Event Nat)) : Bool := (allowedAll Known.initial events).isSome

/-- A block is touched when it is not alive. -/
def breaks (events : List (Event Nat)) : Bool :=
  match Heap.initial.run events with
  | .error => true
  | _ => false

/-- How many blocks are alive at the end; `none`: the program stopped on the way. -/
def left (events : List (Event Nat)) : Option Nat :=
  match Heap.initial.run events with
  | .on final => some ((List.range final.next).filter final.alive).length
  | _ => none

def text : Tag := ⟨0, .fixed⟩
def note : Tag := ⟨1, .fixed⟩
/-- The content of a `Shared<Map<int, Note>>`. -/
def notes : Tag := ⟨2, .soft⟩
/-- A `string[]` that is being filled. -/
def names : Tag := ⟨3, .sole⟩
/-- The content of a `Shared<Player[]>` of a room. -/
def room : Tag := ⟨4, .soft⟩
def player : Tag := ⟨5, .fixed⟩
/-- The content of a `Shared<Handler[]>` of a bus of events. -/
def bus : Tag := ⟨6, .soft⟩
/-- A function that is kept: it holds what it took from where it was made. -/
def handler : Tag := ⟨7, .fixed⟩
/-- A service: it holds its `Shared<Map<int, Note>>`. -/
def service : Tag := ⟨8, .fixed⟩
/-- The table of a container, `Map<Constructor, Shareable>`: one holder, it is filled. -/
def table : Tag := ⟨9, .sole⟩

/-- Levels for the classes of the examples: a list above its items, a room above a player. -/
def levels : Nat → Nat
  | 1 => 1
  | 2 => 2
  | 3 => 1
  | 4 => 2
  | 5 => 1
  | 6 => 2
  | 7 => 1
  | 8 => 3
  | 9 => 4
  | _ => 0

/-- The program keeps to the levels. -/
def tiered (events : List (Event Nat)) : Bool := rankedAll levels Known.initial events

/-- A service with a `Shared<Map<int, Note>>` is given to two handlers; a note is added
through one and read through the other. -/
def twoHandlers : List (Event Nat) :=
  [.make 0 notes [], .share 1 (.held 0), .make 2 text [], .make 3 note [2], .put (.held 0) 3,
    .look 9 (.held 1) (some 0) (.known note), .use (.seen 9), .close 9, .drop 0, .drop 1]

/-- `const first = red.entries[0]; blue.clear(); print(first.text);` where `blue` is the
object `red` is. -/
def clearedUnder : List (Event Nat) :=
  [.make 0 notes [], .share 1 (.held 0), .make 2 note [], .put (.held 0) 2,
    .look 9 (.held 0) (some 0) (.known note), .take 3 (.held 1) 0 (.known note), .drop 3,
    .use (.seen 9)]

/-- A look into the notes, and a room is changed meanwhile: another class. -/
def otherClass : List (Event Nat) :=
  [.make 0 notes [], .make 2 note [], .put (.held 0) 2, .make 4 room [], .make 5 player [],
    .look 9 (.held 0) (some 0) (.known note), .put (.held 4) 5, .use (.seen 9), .close 9,
    .drop 0, .drop 4]

/-- `registry.items[0].run()`, and `run` takes the item out of the registry: the caller
holds the item for the time of the call. -/
def heldForCall : List (Event Nat) :=
  [.make 0 room [], .make 1 notes [0], .look 9 (.held 1) (some 0) (.known room),
    .share 2 (.seen 9), .close 9, .take 3 (.held 1) 0 (.known room), .drop 3, .use (.held 2),
    .drop 2, .drop 1]

/-- The same call through a look only: the item is freed in the middle of its method. -/
def freedInCall : List (Event Nat) :=
  [.make 0 room [], .make 1 notes [0], .look 9 (.held 1) (some 0) (.known room),
    .take 3 (.held 1) 0 (.known room), .drop 3, .use (.seen 9)]

/-- A handler that is called from the bus takes itself out of the bus. -/
def handlerLeaves : List (Event Nat) :=
  [.make 0 handler [], .make 1 bus [0], .look 9 (.held 1) (some 0) (.known handler),
    .take 3 (.held 1) 0 (.known handler), .drop 3, .use (.seen 9)]

/-- The bus holds its handler for the time of the call; the handler adds another one and
takes itself out. -/
def handlerHeld : List (Event Nat) :=
  [.make 0 handler [], .make 1 bus [0], .look 9 (.held 1) (some 0) (.known handler),
    .share 2 (.seen 9), .close 9, .make 4 handler [], .put (.held 1) 4,
    .take 3 (.held 1) 0 (.known handler), .drop 3, .use (.held 2), .drop 2, .drop 1]

/-- `class Player { constructor(readonly room: Room) {} }` and `room.players.push(player)`:
the room holds the player and the player the room. No memory error, and both stay alive
after the last holder let go. -/
def circle : List (Event Nat) :=
  [.make 0 room [], .share 1 (.held 0), .make 2 player [1], .put (.held 0) 2, .drop 0]

/-- The player keeps the number of its room and not the room. -/
def byNumber : List (Event Nat) :=
  [.make 0 room [], .make 2 player [], .put (.held 0) 2, .drop 0]

/-- A list is filled, closed, and then two hold it. -/
def filledThenShut : List (Event Nat) :=
  [.make 0 text [], .make 1 names [], .put (.held 1) 0, .freeze 1, .share 2 (.held 1),
    .look 9 (.held 2) (some 0) (.known text), .use (.seen 9), .close 9, .drop 1, .drop 2]

/-- A second holder of a list that is still being filled. -/
def sharedOpen : List (Event Nat) :=
  [.make 0 text [], .make 1 names [0], .share 2 (.held 1),
    .look 9 (.held 2) (some 0) (.known text), .take 3 (.held 1) 0 (.known text), .drop 3,
    .use (.seen 9)]

/-- A function that is lent a list takes a holder of it: `total(items: readonly int[])`
keeps `items`. -/
def keptFromLook : List (Event Nat) :=
  [.make 1 names [], .look 9 (.held 1) none .unknown, .share 2 (.seen 9)]

/-- A list is changed after it was closed and given to another holder. -/
def changedShut : List (Event Nat) :=
  [.make 0 text [], .make 1 names [0], .freeze 1, .share 2 (.held 1),
    .look 9 (.held 2) (some 0) (.known text), .take 3 (.held 1) 0 (.known text), .drop 3,
    .use (.seen 9)]

/-- An item of a list is looked at while the list loses it. -/
def changedUnderLook : List (Event Nat) :=
  [.make 0 text [], .make 1 names [0], .look 9 (.held 1) (some 0) (.known text),
    .take 3 (.held 1) 0 (.known text), .drop 3, .use (.seen 9)]

/-- A list of one's own goes into an `unknown` and comes back by a test of its tag. -/
def throughUnknown : List (Event Nat) :=
  [.make 1 names [], .forget (.held 1), .narrow (.held 1) names, .make 0 text [],
    .put (.held 1) 0, .drop 1]

/-- A closed list goes into an `unknown` and is taken for a list that may be filled:
`Array.isArray(value)` and then `value.push(...)`. The tag says the list is closed, so the
test does not pass and the program goes the other way. -/
def shutAsOpen : List (Event Nat) :=
  [.make 0 text [], .make 1 names [], .freeze 1, .share 2 (.held 1), .forget (.held 1),
    .narrow (.held 1) names, .put (.held 1) 0]

/-- An `unknown` is changed without a test of its tag. -/
def unknownChanged : List (Event Nat) :=
  [.make 0 text [], .make 1 names [], .forget (.held 1), .put (.held 1) 0]

/-- An `unknown` gets a second holder. -/
def unknownShared : List (Event Nat) := [.make 1 names [], .forget (.held 1), .share 2 (.held 1)]

/-- A `Read<unknown>` is tested and read: the look stays a look. -/
def unknownRead : List (Event Nat) :=
  [.make 0 text [], .make 1 notes [0], .forget (.held 1), .look 9 (.held 1) none .unknown,
    .narrow (.seen 9) notes, .look 8 (.seen 9) (some 0) (.known text), .use (.seen 8),
    .close 8, .close 9, .drop 1]

/-- Under a look at an `unknown` anything may lie: no soft block is changed meanwhile. -/
def underUnknown : List (Event Nat) :=
  [.make 0 note [], .make 1 notes [0], .share 2 (.held 1), .forget (.held 1),
    .look 9 (.held 1) (some 0) .unknown, .take 3 (.held 2) 0 (.known note), .drop 3,
    .use (.seen 9)]

/-- `made.set(cls, service); const found = made.get(cls);` and `found` goes to two more
holders. What is found is a `Shareable`: many may hold it, and its class is never told. -/
def foundTwice : List (Event Nat) :=
  [.make 0 notes [], .make 1 service [0], .make 2 table [1], .look 9 (.held 2) (some 0) .many,
    .share 3 (.seen 9), .share 4 (.seen 9), .close 9, .use (.held 3), .drop 3, .drop 2,
    .use (.held 4), .drop 4]

/-- What lies in the table is a list that is being filled, and it is taken for a
`Shareable`: the block is not one that many may hold, and the program stops there. -/
def foundSole : List (Event Nat) :=
  [.make 0 names [], .make 2 table [0], .look 9 (.held 2) (some 0) .many, .share 3 (.seen 9),
    .close 9, .drop 2, .use (.held 3)]

/-- A `Shareable` is changed with no test of its class. -/
def foundChanged : List (Event Nat) :=
  [.make 0 notes [], .make 2 table [0], .look 9 (.held 2) (some 0) .many, .make 5 note [],
    .put (.seen 9) 5]

/-- `if (found instanceof Notes) found.add(note)`: after the test the class is told. -/
def foundTested : List (Event Nat) :=
  [.make 0 notes [], .make 2 table [0], .look 9 (.held 2) (some 0) .many, .share 3 (.seen 9),
    .close 9, .narrow (.held 3) notes, .make 5 note [], .put (.held 3) 5, .drop 3, .drop 2]

/-- Under a look through a `Shareable` anything may lie: no soft block is changed
meanwhile. -/
def underShareable : List (Event Nat) :=
  [.make 0 note [], .make 1 notes [0], .share 2 (.held 1), .make 3 table [1],
    .look 9 (.held 3) (some 0) .many, .look 8 (.seen 9) (some 0) .unknown,
    .take 4 (.held 2) 0 (.known note), .drop 4, .use (.seen 8)]

example : accepts twoHandlers = true := by native_decide
example : breaks twoHandlers = false := by native_decide
example : left twoHandlers = some 0 := by native_decide
example : tiered twoHandlers = true := by native_decide
example : accepts clearedUnder = false := by native_decide
example : breaks clearedUnder = true := by native_decide
example : accepts otherClass = true := by native_decide
example : breaks otherClass = false := by native_decide
example : left otherClass = some 0 := by native_decide
example : accepts heldForCall = true := by native_decide
example : breaks heldForCall = false := by native_decide
example : left heldForCall = some 0 := by native_decide
example : accepts freedInCall = false := by native_decide
example : breaks freedInCall = true := by native_decide
example : accepts handlerLeaves = false := by native_decide
example : breaks handlerLeaves = true := by native_decide
example : accepts handlerHeld = true := by native_decide
example : breaks handlerHeld = false := by native_decide
example : left handlerHeld = some 0 := by native_decide
example : accepts circle = true := by native_decide
example : breaks circle = false := by native_decide
example : left circle = some 2 := by native_decide
example : tiered circle = false := by native_decide
example : accepts byNumber = true := by native_decide
example : left byNumber = some 0 := by native_decide
example : tiered byNumber = true := by native_decide
example : accepts filledThenShut = true := by native_decide
example : breaks filledThenShut = false := by native_decide
example : left filledThenShut = some 0 := by native_decide
example : tiered filledThenShut = true := by native_decide
example : accepts sharedOpen = false := by native_decide
example : breaks sharedOpen = true := by native_decide
example : accepts keptFromLook = false := by native_decide
example : accepts changedShut = false := by native_decide
example : breaks changedShut = true := by native_decide
example : accepts changedUnderLook = false := by native_decide
example : breaks changedUnderLook = true := by native_decide
example : accepts throughUnknown = true := by native_decide
example : breaks throughUnknown = false := by native_decide
example : left throughUnknown = some 0 := by native_decide
example : accepts shutAsOpen = true := by native_decide
example : breaks shutAsOpen = false := by native_decide
example : left shutAsOpen = none := by native_decide
example : accepts unknownChanged = false := by native_decide
example : accepts unknownShared = false := by native_decide
example : accepts unknownRead = true := by native_decide
example : breaks unknownRead = false := by native_decide
example : left unknownRead = some 0 := by native_decide
example : accepts underUnknown = false := by native_decide
example : breaks underUnknown = true := by native_decide
example : accepts foundTwice = true := by native_decide
example : breaks foundTwice = false := by native_decide
example : left foundTwice = some 0 := by native_decide
example : accepts foundSole = true := by native_decide
example : breaks foundSole = false := by native_decide
example : left foundSole = none := by native_decide
example : accepts foundChanged = false := by native_decide
example : accepts foundTested = true := by native_decide
example : breaks foundTested = false := by native_decide
example : left foundTested = some 0 := by native_decide
example : accepts underShareable = false := by native_decide
example : breaks underShareable = true := by native_decide

end Tz.Ledger.Shares

#print axioms Tz.Ledger.Shares.shared_is_safe
#print axioms Tz.Ledger.Shares.shared_is_true
#print axioms Tz.Ledger.Shares.shared_is_empty
