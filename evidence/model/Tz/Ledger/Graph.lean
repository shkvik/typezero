import Tz.Ledger.Paths

/-!
Code as a graph of blocks: what a compiler has when it builds machine code. A block is a
piece of code and an exit: a jump, a branch, a branch on whether a register holds nothing,
a return, or a stop. `break`, `continue`, `switch` and a return from the middle are all
jumps here.

The check gets some states for every block: the labels. A block is entered in a state that
one of its labels covers, and from every label the body must pass and come to its exit in a
state that a label of every block it may jump to covers. The labels are found by a search
that nobody has to believe: a wrong label is only refused.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}

/-- How a block ends. -/
inductive Exit where
  | jump (next : Nat)
  /-- A branch the check knows nothing of. -/
  | branch (yes no : Nat)
  /-- A branch on whether the register holds nothing. -/
  | test (r : Nat) (empty full : Nat)
  /-- The function returns. -/
  | leave
  /-- The program stops. -/
  | stop
  deriving Repr

structure Block where
  body : Code
  exit : Exit

abbrev Graph := List Block

/-- Runs the graph from a block. With no fuel left the run is cut off: any finite run is
the run with some fuel. -/
def Graph.walk (calls : Calls) (g : Graph) : Nat → Nat → (Nat → Luck) → Machine → Ended
  | 0, _, _, _ => .stopped
  | fuel + 1, here, luck, m =>
    match g[here]? with
    | none => .stopped
    | some block =>
      match exec calls block.body luck m with
      | .fell after left =>
        match block.exit with
        | .jump next => g.walk calls fuel next left after
        | .branch yes no =>
          if (left 0).yes then g.walk calls fuel yes (fun i => left (i + 1)) after
          else g.walk calls fuel no (fun i => left (i + 1)) after
        | .test r empty full =>
          match after.reg r with
          | .null => g.walk calls fuel empty left after
          | _ => g.walk calls fuel full left after
        | .leave => .left after left
        | .stop => .stopped
      | other => other

/-- The labels of a block, cut to what can be tested. -/
def Graph.labelsAt (labels : List (List Check)) (width : Nat) (here : Nat) : List Check :=
  (labels.getD here []).map fun label => label.narrowed width

/-- A label of the block covers the state. -/
def Graph.reached (labels : List (List Check)) (width : Nat) (next : Nat) (c : Check) : Bool :=
  (Graph.labelsAt labels width next).any fun label => label.covers c width

/-- The state the body ended with may take the exit. -/
def Check.exits (c : Check) (sigs : Nat → Option Signature) (labels : List (List Check))
    (width : Nat) (done : Check → Bool) : Exit → Bool
  | .jump next => Graph.reached labels width next c
  | .branch yes no => Graph.reached labels width yes c && Graph.reached labels width no c
  | .test r empty full =>
    c.passes sigs width done (.test r .skip .stop) (Graph.reached labels width empty) &&
      c.passes sigs width done (.test r .stop .skip) (Graph.reached labels width full)
  | .leave => done c
  | .stop => true

/-- Every block passes from every label of it. -/
def Graph.passes (g : Graph) (labels : List (List Check)) (sigs : Nat → Option Signature)
    (width : Nat) (done : Check → Bool) : Bool :=
  (List.range g.length).all fun here =>
    match g[here]? with
    | some block =>
      (Graph.labelsAt labels width here).all fun label =>
        label.passes sigs width done block.body fun after =>
          after.exits sigs labels width done block.exit
    | none => true

theorem narrowed_wide (c : Check) (width : Nat) :
    ∀ r, width ≤ r → (c.narrowed width).seen r = .gone := by
  intro r far
  dsimp only [Check.narrowed]
  rw [if_no (Nat.not_lt.mpr far)]

theorem narrowed_trimmed (c : Check) (width : Nat) :
    ∀ n, (c.narrowed width).next ≤ n → (c.narrowed width).root n = none := by
  intro n far
  dsimp only [Check.narrowed] at far ⊢
  rw [if_no (Nat.not_lt.mpr far)]

theorem narrowed_bare (c : Check) (width : Nat) :
    ∀ r, width ≤ r → (c.narrowed width).note r = {} := by
  intro r far
  dsimp only [Check.narrowed]
  rw [if_no (Nat.not_lt.mpr far)]

/-- A state that a label of a block covers is described by that label. -/
theorem Fits.reached {labels : List (List Check)} {width next : Nat} {place : Nat → Blk}
    {tag : Blk → Option Tag} {c : Check} {m : Machine}
    (fits : Fits frame guest origin place tag c m)
    (covered : Graph.reached labels width next c = true) :
    ∃ label moved, label ∈ Graph.labelsAt labels width next ∧
      Fits frame guest origin moved tag label m := by
  obtain ⟨label, among, covers⟩ := List.any_eq_true.mp covered
  obtain ⟨raw, _, same⟩ := List.mem_map.mp among
  subst same
  exact ⟨_, _, among,
    fits.covered (narrowed_wide raw width) (narrowed_bare raw width)
      (narrowed_trimmed raw width) covers⟩

/-- The claim for a graph: when every block passes from every label of it, a run that
starts in a block with a machine one of its labels describes makes no memory error, and
when the function returns the check agrees to it. -/
theorem walk_good {sigs : Nat → Option Signature} {calls : Calls} (good : CallsGood sigs calls)
    {g : Graph} {labels : List (List Check)} {width : Nat} {done : Check → Bool}
    (passed : g.passes labels sigs width done = true) :
    ∀ (fuel here : Nat) (label : Check), label ∈ Graph.labelsAt labels width here →
      ∀ (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine) (luck : Nat → Luck),
      Fits frame guest origin place tag label m →
      (g.walk calls fuel here luck m).Good frame guest origin m done (fun _ => false)
  | 0, _, _, _, _, _, _, _, _ => trivial
  | fuel + 1, here, label, among, place, tag, m, luck, fits => by
    unfold Graph.walk
    cases found : g[here]? with
    | none => trivial
    | some block =>
      have low : here < g.length := by
        apply Nat.lt_of_not_le
        intro far
        rw [List.getElem?_eq_none far] at found
        cases found
      have all := List.all_eq_true.mp passed here (List.mem_range.mpr low)
      rw [found] at all
      have from_label := List.all_eq_true.mp all label among
      have body := passes_good good block.body width done _ place tag label m luck fits from_label
      dsimp only
      cases result : exec calls block.body luck m with
      | error =>
        rw [result] at body
        exact body.elim
      | stopped => trivial
      | left machine left =>
        rw [result] at body
        obtain ⟨moved, marks, after, fits_after, agreed, kept⟩ := body
        exact ⟨moved, marks, after, fits_after, agreed, kept⟩
      | fell machine left =>
        rw [result] at body
        obtain ⟨moved, marks, after, fits_after, exit_ok, kept⟩ := body
        apply Ended.Good.since kept
        dsimp only
        cases way : block.exit with
        | jump next =>
          rw [way] at exit_ok
          obtain ⟨other, turned, inside, fits_other⟩ := fits_after.reached exit_ok
          exact walk_good good passed fuel next other inside turned marks machine left fits_other
        | branch yes no =>
          rw [way] at exit_ok
          simp only [Check.exits, Bool.and_eq_true] at exit_ok
          dsimp only
          by_cases lucky : (left 0).yes = true
          · rw [if_yes lucky]
            obtain ⟨other, turned, inside, fits_other⟩ := fits_after.reached exit_ok.1
            exact walk_good good passed fuel yes other inside turned marks machine _ fits_other
          · rw [if_no lucky]
            obtain ⟨other, turned, inside, fits_other⟩ := fits_after.reached exit_ok.2
            exact walk_good good passed fuel no other inside turned marks machine _ fits_other
        | test r empty full =>
          rw [way] at exit_ok
          simp only [Check.exits, Bool.and_eq_true] at exit_ok
          dsimp only
          have hollow := passes_good good (.test r .skip .stop) width done _ moved marks after
            machine left fits_after exit_ok.1
          have filled := passes_good good (.test r .stop .skip) width done _ moved marks after
            machine left fits_after exit_ok.2
          unfold exec at hollow filled
          cases value : machine.reg r with
          | null =>
            rw [value] at hollow
            dsimp only at hollow
            unfold exec at hollow
            obtain ⟨spot, signs, tested, fits_tested, covered, same⟩ := hollow
            apply Ended.Good.since same
            obtain ⟨other, turned, inside, fits_other⟩ := fits_tested.reached covered
            exact walk_good good passed fuel empty other inside turned signs machine left
              fits_other
          | ptr x =>
            rw [value] at filled
            dsimp only at filled
            unfold exec at filled
            obtain ⟨spot, signs, tested, fits_tested, covered, same⟩ := filled
            apply Ended.Good.since same
            obtain ⟨other, turned, inside, fits_other⟩ := fits_tested.reached covered
            exact walk_good good passed fuel full other inside turned signs machine left
              fits_other
          | plain =>
            rw [value] at filled
            dsimp only at filled
            unfold exec at filled
            obtain ⟨spot, signs, tested, fits_tested, covered, same⟩ := filled
            apply Ended.Good.since same
            obtain ⟨other, turned, inside, fits_other⟩ := fits_tested.reached covered
            exact walk_good good passed fuel full other inside turned signs machine left
              fits_other
        | leave =>
          rw [way] at exit_ok
          exact ⟨moved, marks, after, fits_after, exit_ok, Kept.same _ _ _⟩
        | stop => trivial

/-- The widest register a graph names. -/
def Graph.width (g : Graph) : Nat :=
  g.foldl (fun most block =>
    max most (max block.body.width
      (match block.exit with
      | .test r _ _ => r + 1
      | _ => 0))) 0

/-- The states the exit sends to each block it names. -/
def Check.sent (c : Check) (sigs : Nat → Option Signature) (width : Nat) :
    Exit → List (Nat × Check)
  | .jump next => [(next, c)]
  | .branch yes no => [(yes, c), (no, c)]
  | .test r empty full =>
    (Check.ends sigs width (.test r .skip .stop) c).map (fun after => (empty, after)) ++
      (Check.ends sigs width (.test r .stop .skip) c).map (fun after => (full, after))
  | _ => []

/-- The registers an act reads. -/
def Act.reads : Act → List Nat
  | .copy _ s => [s]
  | .read r => [r]
  | .peek r => [r]
  | .readAll a _ => [a]
  | .item _ a _ => [a]
  | .field _ a _ => [a]
  | .push a _ v => [a, v]
  | .store a _ v => [a, v]
  | .take _ a _ => [a]
  | .drop a _ => [a]
  | .dropIf a _ => [a]
  | .change a => [a]
  | .lock a _ => [a]
  | .bare a _ => [a]
  | .last _ a _ _ => [a]
  | _ => []

/-- The registers that may be read before they are written, from the start of the code on,
given those that may be read after it. Code that branches inside counts every register. -/
def Code.live (width : Nat) : Code → Array Bool → Array Bool
  | .act a, after =>
    a.reads.foldl (fun known r => known.setIfInBounds r true)
      (a.written.foldl (fun known r => known.setIfInBounds r false) after)
  | .skip, after => after
  | .seq first second, after => first.live width (second.live width after)
  | .call _ args into, after =>
    args.foldl (fun known r => known.setIfInBounds r true) (after.setIfInBounds into false)
  | .callAny _ args into, after =>
    args.foldl (fun known r => known.setIfInBounds r true) (after.setIfInBounds into false)
  | _, _ => Array.replicate width true

/-- The registers that may be read after a block, by what is read from the start of the
blocks its exit names. A block that returns is taken to read nothing after it: the result
register is written in the block itself. A wrong guess here costs a refusal and nothing
else, as any label does. -/
def Graph.liveOut (width : Nat) (lives : Array (Array Bool)) : Exit → Array Bool
  | .jump next => lives.getD next (Array.replicate width true)
  | .branch yes no =>
    Array.zipWith (· || ·) (lives.getD yes (Array.replicate width true))
      (lives.getD no (Array.replicate width true))
  | .test r empty full =>
    (Array.zipWith (· || ·) (lives.getD empty (Array.replicate width true))
      (lives.getD full (Array.replicate width true))).setIfInBounds r true
  | .leave => Array.replicate width false
  | .stop => Array.replicate width false

/-- For every block the registers that may be read from its start on, before they are
written. It is found in rounds, one more than there are blocks: a read is carried one block
back in a round. -/
def Graph.lives (g : Graph) (width : Nat) : Array (Array Bool) :=
  (List.range (g.length + 1)).foldl (fun lives _ =>
    g.toArray.map fun block => block.body.live width (Graph.liveOut width lives block.exit))
    (Array.replicate g.length (Array.replicate width false))

/-- The state with the registers nothing reads any more forgotten: such a register holds
something that may be freed. A label that knows less covers more states. -/
def Check.dimmed (c : Check) (alive : Array Bool) : Check :=
  { c with
    seen := fun r => if alive.getD r true then c.seen r else .gone
    note := fun r => if alive.getD r true then c.note r else {} }

/-- The same state kept in tables: what was found out of it once is not found out again
each time it is asked. Labels are guesses, so nothing has to be proved of it. -/
def Check.solid (c : Check) (width : Nat) : Check :=
  let seen := (Array.range width).map c.seen
  let firm := (Array.range width).map c.firm
  let note := (Array.range width).map c.note
  let root := (Array.range c.next).map fun n =>
    (c.root n).map fun root => { root with full := root.full.eraseDups }
  { seen := fun r => seen.getD r .gone
    root := fun n => root.getD n none
    next := c.next
    firm := fun r => firm.getD r false
    note := fun r => note.getD r {} }

/-- The state bears out every way the label notes. Two states that hold looks into two
parts of one value are two labels while there are few of them: a label for both would not
know which part to leave alone. -/
def Check.keeps (label c : Check) (width : Nat) : Bool :=
  let turns := (Array.range label.next).map (label.turned c width)
  (List.range width).all fun r =>
    c.bears (fun a => turns.getD a a) label.next r (label.note r).way (c.note r).way

/-- How many labels a block has before states that differ in ways are put together. -/
def fewLabels : Nat := 16

/-- One more label for a block, unless one of its labels covers the state already. The
label forgets the registers that are not read from the block on. A label that covers the
state but for the notes and the full parts loses what the state does not bear out: so
there are no more labels than there would be without them. -/
def Graph.noted (labels : List (List Check)) (width : Nat) (lives : Array (Array Bool))
    (next : Nat) (c : Check) : List (List Check) :=
  if Graph.reached labels width next c then labels
  else
    (List.range (max labels.length (next + 1))).map fun here =>
      if here = next then
        let known := labels.getD here []
        let many := fewLabels ≤ known.length
        match known.findIdx? fun label =>
          (label.bald.narrowed width).covers c width && (many || label.keeps c width) with
        | some spot => known.modify spot fun label => (label.meet c width).solid width
        | none => known ++ [((c.tidy.narrowed width).dimmed (lives.getD next #[])).solid width]
      else labels.getD here []

/-- One round of the search: every block is walked from every label it has, and the states
it sends on become labels where no label covers them. -/
def Graph.spread (g : Graph) (sigs : Nat → Option Signature) (width : Nat)
    (lives : Array (Array Bool)) (labels : List (List Check)) : List (List Check) :=
  (List.range g.length).foldl (fun found here =>
    match g[here]? with
    | some block =>
      (Graph.labelsAt found width here).foldl (fun known label =>
        ((Check.ends sigs width block.body label).flatMap fun after =>
          after.sent sigs width block.exit).foldl
          (fun now (next, c) => Graph.noted now width lives next c) known) found
    | none => found) labels

/-- The labels the search finds in so many rounds, from the state the first block is
entered with, when it is known which registers are read from each block on. -/
def Graph.searchWith (g : Graph) (sigs : Nat → Option Signature) (width : Nat)
    (lives : Array (Array Bool)) (entry : Check) : Nat → List (List Check)
  | 0 => [[entry.tidy.narrowed width]]
  | rounds + 1 => g.spread sigs width lives (g.searchWith sigs width lives entry rounds)

/-- The labels the search finds in so many rounds, from the state the first block is
entered with. The labels are guesses: every one is tested by `Graph.passes`. -/
def Graph.search (g : Graph) (sigs : Nat → Option Signature) (width : Nat) (entry : Check)
    (rounds : Nat) : List (List Check) :=
  g.searchWith sigs width (g.lives width) entry rounds

/-- The ledger lets a function that is a graph and calls nothing pass: a label of the first
block covers the state the function starts in, and every block passes. -/
def Graph.allows (g : Graph) (rounds : Nat) : Bool :=
  Graph.reached (g.search (fun _ => none) g.width .initial rounds) g.width 0 .initial &&
    g.passes (g.search (fun _ => none) g.width .initial rounds) (fun _ => none) g.width
      Check.settled

/-- The claim for a graph that calls nothing: a function the ledger lets pass makes no
memory error and leaves no block alive when it returns, whichever way it goes. -/
theorem graph_is_clean (g : Graph) (rounds : Nat) (allowed : g.allows rounds = true)
    (fuel : Nat) (luck : Nat → Luck) :
    (g.walk Calls.none fuel 0 luck .initial).Clean := by
  unfold Graph.allows at allowed
  simp only [Bool.and_eq_true] at allowed
  obtain ⟨label, turned, inside, fits⟩ :=
    (fits_initial fun n => (n, 0)).reached allowed.1
  have good := walk_good callsGood_none allowed.2 fuel 0 label inside turned _ .initial luck fits
  cases result : g.walk Calls.none fuel 0 luck .initial with
  | error =>
    rw [result] at good
    exact good.elim
  | stopped => trivial
  | left machine left =>
    rw [result] at good
    obtain ⟨place, tag, c, fits_end, settled, _⟩ := good
    exact fits_end.empty settled
  | fell machine left =>
    rw [result] at good
    obtain ⟨_, _, _, _, never, _⟩ := good
    cases never

end Tz.Ledger

namespace Tz.Ledger.Graphs

/-! Graphs that show the check of a graph means something. A block without parts is made
with `make r .leaf` and freed with `drop r .leaf`. -/

def one (r : Nat) : Code := .act (.make r .leaf)
def free (r : Nat) : Code := .act (.drop r .leaf)
def freeIf (r : Nat) : Code := .act (.dropIf r .leaf)
def mark (r : Nat) : Code := .act (.mark r)
def clear (r : Nat) : Code := .act (.clear r)

/-- A run with these ways of the branches makes a memory error or leaves a block alive. -/
def lucky (ways : Nat) : Nat → Luck := fun turn =>
  { count := 0, index := 0, goes := fun _ => true, yes := ways.testBit turn }

def breaks (g : Graph) (ways : Nat) : Bool :=
  match g.walk Calls.none 64 0 (lucky ways) .initial with
  | .error => true
  | .stopped => false
  | .left m _ => (List.range m.next).any fun n => (List.range 3).any fun j => m.alive (n, j)
  | .fell m _ => (List.range m.next).any fun n => (List.range 3).any fun j => m.alive (n, j)

def breaksSome (g : Graph) : Bool :=
  (List.range 64).any (breaks g)

/-- `while (turn()) { const v = made(); }`: made and freed in every round. -/
def localInLoop : Graph :=
  [⟨.skip, .jump 1⟩, ⟨.skip, .branch 2 3⟩, ⟨.all [one 0, free 0], .jump 1⟩, ⟨.skip, .leave⟩]

/-- `const v = made(); while (turn()) { consume(v); }`: freed again in the second round. -/
def givenInLoop : Graph :=
  [⟨one 0, .jump 1⟩, ⟨.skip, .branch 2 3⟩, ⟨free 0, .jump 1⟩, ⟨.skip, .leave⟩]

/-- `while (turn()) { if (flag()) { break; } }` with a value that lives over the loop: the
`break` is a jump to the block after the loop. -/
def brokenOut : Graph :=
  [⟨one 0, .jump 1⟩, ⟨.skip, .branch 2 4⟩, ⟨.skip, .branch 3 1⟩, ⟨.skip, .jump 4⟩,
    ⟨free 0, .leave⟩]

/-- The same, but the path of the `break` frees the value and the block after the loop
frees it again. -/
def brokenOutTwice : Graph :=
  [⟨one 0, .jump 1⟩, ⟨.skip, .branch 2 4⟩, ⟨.skip, .branch 3 1⟩, ⟨free 0, .jump 4⟩,
    ⟨free 0, .leave⟩]

/-- A drop flag: `if (flag()) { consume(v); }`, and at the end the value is freed only when
the flag in register 1 still stands. The block after the join has two labels. -/
def flagged : Graph :=
  [⟨.all [one 0, mark 1], .branch 1 2⟩, ⟨.all [free 0, clear 1], .jump 2⟩,
    ⟨.skip, .test 1 4 3⟩, ⟨free 0, .jump 4⟩, ⟨.skip, .leave⟩]

/-- The same without the flag: freed at the end whatever happened. -/
def unflagged : Graph :=
  [⟨one 0, .branch 1 2⟩, ⟨free 0, .jump 2⟩, ⟨free 0, .leave⟩]

/-- A value made on one way only and never freed. -/
def leakOnOneWay : Graph :=
  [⟨.skip, .branch 1 2⟩, ⟨one 0, .jump 2⟩, ⟨.skip, .leave⟩]

example : localInLoop.allows 4 = true := by native_decide
example : breaksSome localInLoop = false := by decide
example : givenInLoop.allows 4 = false := by native_decide
example : breaksSome givenInLoop = true := by decide
example : brokenOut.allows 4 = true := by native_decide
example : breaksSome brokenOut = false := by decide
example : brokenOutTwice.allows 4 = false := by native_decide
example : breaksSome brokenOutTwice = true := by decide
example : flagged.allows 4 = true := by native_decide
example : breaksSome flagged = false := by decide
example : unflagged.allows 4 = false := by native_decide
example : breaksSome unflagged = true := by decide
example : leakOnOneWay.allows 4 = false := by native_decide
example : breaksSome leakOnOneWay = true := by decide

end Tz.Ledger.Graphs
