import Tz.Ledger.Covers
import Tz.Ledger.Signs

/-!
Code with branches, loops and calls. The check walks every path apart: it joins nothing, so
it loses nothing at a join. A path ends when the code falls out at its end, when the
function returns from the middle, or when the program stops.

A loop is walked once, from a state that must stand for the machine at every round: it
covers the state the loop is entered with, and it covers the state every path of the body
ends with. The check guesses such a state; a wrong guess is only refused, never believed.
When no state stands for the entry and for the rounds at once, the check takes the first
round apart: no round at all, or one round and then a loop from where that round ended.
Or it holds several states for the head at once, and each round must come back to one of
them.

A branch on whether a register holds nothing is walked by what the check knows: one side
when it knows, both sides when it does not, and on the empty side it knows from then on.

A call is judged by the signature of the callee. What the callee really does is given to
the machine from outside (`Calls`), and the proof asks of it only what the signature says.
-/

namespace Tz.Ledger

variable {frame : Blk → Prop} {guest : Blk → Option Shape} {origin : Nat → Option (Blk × Shape)}

inductive Code where
  | act (a : Act)
  | skip
  | seq (first second : Code)
  /-- A branch on a condition the check does not read: either part may run. -/
  | either (yes no : Code)
  /-- The program stops at once, as a panic does. Nothing is freed: the memory goes back
  to the system. -/
  | stop
  /-- The function ends here: a return from the middle. What the compiler frees before a
  return is written as acts before it. -/
  | leave
  /-- The body runs some number of times, which the check does not know. -/
  | loop (body : Code)
  /-- A call of the function `f` with the values of the registers; the result goes into
  the register `into`. -/
  | call (f : Nat) (args : List Nat) (into : Nat)
  /-- A call through an address: of a method that is found when the program runs, of a
  value that is a function, of a closure. Any of the functions of the list may be the one;
  the check asks that all of them have one signature. -/
  | callAny (among : List Nat) (args : List Nat) (into : Nat)
  /-- A branch on whether the register holds nothing: `empty` runs when it does, `full`
  when it holds an address. -/
  | test (r : Nat) (empty full : Code)
  deriving Repr

/-- The acts one after another. -/
def Code.all : List Code → Code
  | [] => .skip
  | [one] => one
  | one :: rest => .seq one (Code.all rest)

instance : Coe Act Code := ⟨.act⟩

/-- The registers an act names. -/
def Act.registers : Act → List Nat
  | .make r _ => [r]
  | .made r => [r]
  | .copy r s => [r, s]
  | .clear r => [r]
  | .mark r => [r]
  | .read r => [r]
  | .peek r => [r]
  | .readAll a _ => [a]
  | .item r a _ => [r, a]
  | .field r a _ => [r, a]
  | .push a _ v => [a, v]
  | .store a _ v => [a, v]
  | .take r a _ => [r, a]
  | .drop a _ => [a]
  | .dropIf a _ => [a]
  | .change a => [a]
  | .lock a _ => [a]
  | .bare a _ => [a]
  | .last r a _ _ => [r, a]

/-- The registers an act writes. -/
def Act.written : Act → List Nat
  | .make r _ => [r]
  | .made r => [r]
  | .copy r _ => [r]
  | .clear r => [r]
  | .mark r => [r]
  | .item r _ _ => [r]
  | .field r _ _ => [r]
  | .take r _ _ => [r]
  | .last r _ _ _ => [r]
  | _ => []

/-- One more than the greatest register the code names. -/
def Code.width : Code → Nat
  | .act a => a.registers.foldl (fun most r => max most (r + 1)) 0
  | .seq first second => max first.width second.width
  | .either yes no => max yes.width no.width
  | .loop body => body.width
  | .call _ args into => args.foldl (fun most r => max most (r + 1)) (into + 1)
  | .callAny _ args into => args.foldl (fun most r => max most (r + 1)) (into + 1)
  | .test r empty full => max (r + 1) (max empty.width full.width)
  | _ => 0

def Code.written : Code → List Nat
  | .act a => a.written
  | .seq first second => first.written ++ second.written
  | .either yes no => yes.written ++ no.written
  | .loop body => body.written
  | .call _ _ into => [into]
  | .callAny _ _ into => [into]
  | .test _ empty full => empty.written ++ full.written
  | _ => []

/-- How a piece of code ended. -/
inductive Ended where
  | error
  | stopped
  /-- The function returned. -/
  | left (m : Machine) (luck : Nat → Luck)
  /-- The code ran to its end; what follows gets the luck that is left. -/
  | fell (m : Machine) (luck : Nat → Luck)

/-- How a call ended. -/
inductive Called where
  | error
  | stopped
  /-- The callee came back with this machine and this value. -/
  | back (m : Machine) (result : Val) (luck : Nat → Luck)

/-- What the functions of the program do when they are called with these values. -/
abbrev Calls := Nat → List Val → (Nat → Luck) → Machine → Called

/-- A program that calls nothing. -/
def Calls.none : Calls := fun _ _ _ _ => .stopped

/-- Runs the body so many times, each round with the luck the round before left. -/
def rounds (body : (Nat → Luck) → Machine → Ended) : Nat → (Nat → Luck) → Machine → Ended
  | 0, luck, m => .fell m luck
  | count + 1, luck, m =>
    match body luck m with
    | .fell after left => rounds body count left after
    | other => other

def exec (calls : Calls) : Code → (Nat → Luck) → Machine → Ended
  | .act a, luck, m =>
    match m.step (luck 0) a with
    | .next after => .fell after (fun i => luck (i + 1))
    | .stop => .stopped
    | .error => .error
  | .skip, luck, m => .fell m luck
  | .seq first second, luck, m =>
    match exec calls first luck m with
    | .fell after left => exec calls second left after
    | other => other
  | .either yes no, luck, m =>
    if (luck 0).yes then exec calls yes (fun i => luck (i + 1)) m
    else exec calls no (fun i => luck (i + 1)) m
  | .stop, _, _ => .stopped
  | .leave, luck, m => .left m luck
  | .loop body, luck, m => rounds (exec calls body) (luck 0).count (fun i => luck (i + 1)) m
  | .call f args into, luck, m =>
    match calls f (args.map m.reg) luck m with
    | .back after result left =>
      .fell { after with reg := fun x => if x = into then result else m.reg x } left
    | .stopped => .stopped
    | .error => .error
  | .callAny among args into, luck, m =>
    match among[(luck 0).index]? with
    | some f =>
      match calls f (args.map m.reg) (fun i => luck (i + 1)) m with
      | .back after result left =>
        .fell { after with reg := fun x => if x = into then result else m.reg x } left
      | .stopped => .stopped
      | .error => .error
    | none => .stopped
  | .test r empty full, luck, m =>
    match m.reg r with
    | .null => exec calls empty luck m
    | _ => exec calls full luck m

/-- The one signature of all the functions of the list, if they have one. -/
def oneSignature (sigs : Nat → Option Signature) : List Nat → Option Signature
  | [] => none
  | f :: rest =>
    match sigs f with
    | some sig => if rest.all (fun g => sigs g == some sig) then some sig else none
    | none => none

theorem oneSignature_some {sigs : Nat → Option Signature} {among : List Nat}
    {sig : Signature} (found : oneSignature sigs among = some sig) :
    ∀ f ∈ among, sigs f = some sig := by
  cases among with
  | nil => simp [oneSignature] at found
  | cons first rest =>
    unfold oneSignature at found
    cases known : sigs first with
    | none => simp [known] at found
    | some other =>
      simp only [known] at found
      by_cases same : rest.all (fun g => sigs g == some other) = true
      · rw [if_yes same] at found
        cases found
        intro f inside
        rcases List.mem_cons.mp inside with here | later
        · rw [here]
          exact known
        · simpa using List.all_eq_true.mp same f later
      · rw [if_no same] at found
        cases found

/-- The state with what is dead forgotten: a register that points at a freed block points
at something that may be freed, and a freed root is not a root. A root with a look into a
freed one is stale: nothing can be read from it, whichever root was freed. -/
def Check.tidy (c : Check) : Check :=
  { c with
    seen := fun r =>
      match c.seen r with
      | .root n => if c.live n then .root n else .gone
      | .item tops s => if tops.all c.live then .item tops s else .gone
      | .loose tops s => if tops.all c.live then .loose tops s else .gone
      | other => other
    root := fun n =>
      match c.root n with
      | some root =>
        if root.alive then some { root with stale := root.stale || !root.srcs.all c.live }
        else none
      | none => none }

/-- The registers of the list hold something that may be freed; with `kept`, those that
point at an alive root stay. -/
def Check.blurred (c : Check) (written : List Nat) (kept : Bool) : Check :=
  { c.bald with
    seen := fun r =>
      if r ∈ written then
        match c.seen r with
        | .root n => if kept && c.live n then .root n else .gone
        | _ => .gone
      else c.seen r }

/-- Makes the head of a loop know less, until it covers the state the loop is entered with
and the states its body ends with: a register that says more than one of them holds
"something that may be freed" from then on, a list of looks that one of them does not
bear out is not to be read, and the notes and full parts one of them does not bear out are
forgotten. `ends` gives the states the body ends with. -/
def Check.widened (ends : Check → List Check) (width : Nat) (entry : Check) :
    Nat → Check → Check
  | 0, head => head
  | tries + 1, head =>
    let others := entry :: ends head
    let more := (List.range width).filter fun r =>
      others.any fun other => !head.coversSeen other (head.turned other width) r
    let thin := others.foldl (fun known other => known.meet other width) head
    let lost := (List.range head.next).filter fun a =>
      others.any fun other => !thin.coversRoot other (thin.turned other width) a
    if more.isEmpty && lost.isEmpty && others.all fun other => head.borne other width then head
    else
      Check.widened ends width entry tries
        { thin with
          seen := fun r => if r ∈ more then .gone else head.seen r
          root := fun a =>
            if a ∈ lost then (thin.root a).map fun root => { root with stale := true }
            else thin.root a }

/-- Adds heads to a loop until every state the body ends with is covered by one of them,
or the tries run out. With several heads a loop may come back in one of several shapes: a
variable that holds nothing in the first round and a list of its own in the next. -/
def Check.grownHeads (ends : Check → List Check) (width : Nat) : Nat → List Check → List Check
  | 0, heads => heads
  | tries + 1, heads =>
    match (heads.flatMap ends).filter fun after =>
        !(heads.any fun head => head.covers after width) with
    | [] => heads
    | first :: _ =>
      if heads.length < 6 then
        Check.grownHeads ends width tries (heads ++ [first.bald.tidy.narrowed width])
      else heads

/-- The states the code may fall out with, as far as the check can tell without proof. It
is used to guess the head of a loop, and for nothing else. -/
def Check.ends (sigs : Nat → Option Signature) (width : Nat) : Code → Check → List Check
  | .act a, c =>
    match c.step a with
    | some after => [after]
    | none => []
  | .skip, c => [c]
  | .seq first second, c =>
    (Check.ends sigs width first c).flatMap (Check.ends sigs width second)
  | .either yes no, c => Check.ends sigs width yes c ++ Check.ends sigs width no c
  | .stop, _ => []
  | .leave, _ => []
  | .loop body, c =>
    match (Check.widened (Check.ends sigs width body) width c 4 (c.tidy.narrowed width) ::
        Check.grownHeads (Check.ends sigs width body) width 4 [c.bald.tidy.narrowed width]).filter
        fun head => !(Check.ends sigs width body head).isEmpty with
    | [] => [c.tidy.narrowed width]
    | found => found
  | .call f args into, c =>
    match sigs f with
    | some sig =>
      match c.call sig args into with
      | some after => after :: (c.callNothing sig args into).toList
      | none => []
    | none => []
  | .callAny among args into, c =>
    match oneSignature sigs among with
    | some sig =>
      match c.call sig args into with
      | some after => after :: (c.callNothing sig args into).toList
      | none => []
    | none => []
  | .test r empty full, c =>
    match c.seen r with
    | .null => Check.ends sigs width empty c
    | .gone => Check.ends sigs width empty (c.set r .null) ++ Check.ends sigs width full c
    | .loose tops s =>
      Check.ends sigs width empty (c.set r .null) ++
        Check.ends sigs width full (c.filled r tops s)
    | _ => Check.ends sigs width full c

/-- The heads the check tries for a loop that comes back in several shapes. -/
def Check.heads (c : Check) (sigs : Nat → Option Signature) (width : Nat) (body : Code) :
    List Check :=
  (Check.grownHeads (Check.ends sigs width body) width 4 [c.bald.tidy.narrowed width]).map
    fun head => head.narrowed width

/-- The states the check tries at the head of a loop. They are guesses: each is tested,
so a bad one costs a refusal and nothing else. -/
def Check.guesses (c : Check) (sigs : Nat → Option Signature) (width : Nat) (body : Code) :
    List Check :=
  [Check.widened (Check.ends sigs width body) width c 4 (c.tidy.narrowed width), c.tidy,
    c.tidy.blurred body.written true, c.tidy.blurred body.written false]

/-- Walks every path of the code. `rest` says whether what follows the code passes from
the state the code falls out with; `done` says whether the function may return from the
state it is in. -/
def Check.passes (c : Check) (sigs : Nat → Option Signature) (width : Nat)
    (done : Check → Bool) : Code → (Check → Bool) → Bool
  | .act a, rest =>
    match c.step a with
    | some after => rest after
    | none => false
  | .skip, rest => rest c
  | .seq first second, rest =>
    c.passes sigs width done first fun after => after.passes sigs width done second rest
  | .either yes no, rest => c.passes sigs width done yes rest && c.passes sigs width done no rest
  | .stop, _ => true
  | .leave, _ => done c
  | .loop body, rest =>
    ((c.guesses sigs width body).any fun guess =>
      (guess.narrowed width).covers c width &&
        (guess.narrowed width).passes sigs width done body
          (fun after => (guess.narrowed width).covers after width) &&
        rest (guess.narrowed width)) ||
      (rest c && c.passes sigs width done body fun first =>
        (first.guesses sigs width body).any fun guess =>
          (guess.narrowed width).covers first width &&
            (guess.narrowed width).passes sigs width done body
              (fun after => (guess.narrowed width).covers after width) &&
            rest (guess.narrowed width)) ||
      (((c.heads sigs width body).any fun head => head.covers c width) &&
        (c.heads sigs width body).all fun head =>
          head.passes sigs width done body
            (fun after => (c.heads sigs width body).any fun other => other.covers after width) &&
          rest head)
  | .call f args into, rest =>
    match sigs f with
    | some sig =>
      match c.call sig args into with
      | some after =>
        rest after &&
          match c.callNothing sig args into with
          | some empty => rest empty
          | none => true
      | none => false
    | none => false
  | .callAny among args into, rest =>
    match oneSignature sigs among with
    | some sig =>
      match c.call sig args into with
      | some after =>
        rest after &&
          match c.callNothing sig args into with
          | some empty => rest empty
          | none => true
      | none => false
    | none => false
  | .test r empty full, rest =>
    match c.seen r with
    | .null => c.passes sigs width done empty rest
    | .gone =>
      (c.set r .null).passes sigs width done empty rest && c.passes sigs width done full rest
    | .loose tops s =>
      (c.set r .null).passes sigs width done empty rest &&
        (c.filled r tops s).passes sigs width done full rest
    | _ => c.passes sigs width done full rest

/-- The ledger lets a function that calls nothing pass: every path of it ends with
everything freed. -/
def allows (code : Code) : Bool :=
  Check.initial.passes (fun _ => none) code.width Check.settled code Check.settled

/-- What an end of a piece of code must be: no memory error; the check still describes the
machine; what follows passes, or the function may return; and what the function may not
touch is as it was at `start`. -/
def Ended.Good (frame : Blk → Prop) (guest : Blk → Option Shape) (origin : Nat → Option (Blk × Shape))
    (start : Machine) (done rest : Check → Bool) : Ended → Prop
  | .error => False
  | .stopped => True
  | .left m _ => ∃ place tag c, Fits frame guest origin place tag c m ∧ done c = true ∧ Kept frame guest start m
  | .fell m _ => ∃ place tag c, Fits frame guest origin place tag c m ∧ rest c = true ∧ Kept frame guest start m

/-- What has an end that is good from a later machine has an end that is good from an
earlier one, when what may not be touched stayed between the two. -/
theorem Ended.Good.since {start middle : Machine} {done rest : Check → Bool} {ended : Ended}
    (kept : Kept frame guest start middle) (good : ended.Good frame guest origin middle done rest) :
    ended.Good frame guest origin start done rest := by
  cases ended with
  | error => exact good
  | stopped => trivial
  | left machine luck =>
    obtain ⟨place, tag, c, fits, passed, later⟩ := good
    exact ⟨place, tag, c, fits, passed, kept.then later⟩
  | fell machine luck =>
    obtain ⟨place, tag, c, fits, passed, later⟩ := good
    exact ⟨place, tag, c, fits, passed, kept.then later⟩

/-- What the calls of a program must be for the code around them: when the check accepts a
call by the signature, the callee makes no memory error, the state the check holds after
the call describes the machine the callee came back with, and what the caller may not
touch stayed. -/
def CallsGood (sigs : Nat → Option Signature) (calls : Calls) : Prop :=
  ∀ (frame : Blk → Prop) (guest : Blk → Option Shape) (origin : Nat → Option (Blk × Shape)) (place : Nat → Blk)
    (tag : Blk → Option Tag) (c after : Check) (m : Machine) (f : Nat) (sig : Signature) (args : List Nat) (into : Nat)
    (luck : Nat → Luck),
    Fits frame guest origin place tag c m → sigs f = some sig → c.call sig args into = some after →
    match calls f (args.map m.reg) luck m with
    | .error => False
    | .stopped => True
    | .back machine result _ =>
      ((∃ moved marks, Fits frame guest origin moved marks after
          { machine with reg := fun x => if x = into then result else m.reg x }) ∨
        ∃ empty moved marks, c.callNothing sig args into = some empty ∧
          Fits frame guest origin moved marks empty
            { machine with reg := fun x => if x = into then result else m.reg x }) ∧
        Kept frame guest m machine

theorem callsGood_none : CallsGood (fun _ => none) Calls.none := by
  intro _ _ _ _ _ _ _ _ _ _ _ _ _ _ known
  cases known

/-- A loop: when the state at its head stands for the machine before every round, it
stands for it after any number of rounds. -/
theorem rounds_good {head : Check} {width : Nat} {done rest : Check → Bool}
    (body : (Nat → Luck) → Machine → Ended)
    (wide : ∀ r, width ≤ r → head.seen r = .gone)
    (bare : ∀ r, width ≤ r → head.note r = {})
    (trimmed : ∀ n, head.next ≤ n → head.root n = none)
    (again : ∀ (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine) (luck : Nat → Luck),
      Fits frame guest origin place tag head m →
      (body luck m).Good frame guest origin m done (fun after => head.covers after width))
    (passed : rest head = true) :
    ∀ (count : Nat) (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine) (luck : Nat → Luck),
      Fits frame guest origin place tag head m → (rounds body count luck m).Good frame guest origin m done rest
  | 0, place, tag, m, _, fits => ⟨place, tag, head, fits, passed, Kept.same _ _ _⟩
  | count + 1, place, tag, m, luck, fits => by
    have once := again place tag m luck fits
    unfold rounds
    cases result : body luck m with
    | error =>
      rw [result] at once
      exact once.elim
    | stopped => trivial
    | left machine left =>
      rw [result] at once
      exact once
    | fell machine left =>
      rw [result] at once
      obtain ⟨moved, marks, after, fits_after, covered, kept⟩ := once
      exact Ended.Good.since kept
        (rounds_good body wide bare trimmed again passed count _ _ machine left
          (fits_after.covered wide bare trimmed covered))

/-- A loop with several heads: when each round leaves a state that one of the heads
covers, some head stands for the machine after any number of rounds. -/
theorem rounds_many {heads : List Check} {width : Nat} {done rest : Check → Bool}
    (body : (Nat → Luck) → Machine → Ended)
    (wide : ∀ head ∈ heads, ∀ r, width ≤ r → head.seen r = .gone)
    (bare : ∀ head ∈ heads, ∀ r, width ≤ r → head.note r = {})
    (trimmed : ∀ head ∈ heads, ∀ n, head.next ≤ n → head.root n = none)
    (again : ∀ head ∈ heads, ∀ (place : Nat → Blk) (tag : Blk → Option Tag) (m : Machine) (luck : Nat → Luck),
      Fits frame guest origin place tag head m →
      (body luck m).Good frame guest origin m done
        (fun after => heads.any fun other => other.covers after width))
    (passed : ∀ head ∈ heads, rest head = true) :
    ∀ (count : Nat) (head : Check), head ∈ heads → ∀ (place : Nat → Blk) (tag : Blk → Option Tag)
      (m : Machine) (luck : Nat → Luck), Fits frame guest origin place tag head m →
      (rounds body count luck m).Good frame guest origin m done rest
  | 0, head, inside, place, tag, m, _, fits =>
    ⟨place, tag, head, fits, passed head inside, Kept.same _ _ _⟩
  | count + 1, head, inside, place, tag, m, luck, fits => by
    have once := again head inside place tag m luck fits
    unfold rounds
    cases result : body luck m with
    | error =>
      rw [result] at once
      exact once.elim
    | stopped => trivial
    | left machine left =>
      rw [result] at once
      exact once
    | fell machine left =>
      rw [result] at once
      obtain ⟨moved, marks, after, fits_after, covered, kept⟩ := once
      obtain ⟨other, among, covers⟩ := List.any_eq_true.mp covered
      exact Ended.Good.since kept
        (rounds_many body wide bare trimmed again passed count other among _ _ machine left
          (fits_after.covered (wide other among) (bare other among) (trimmed other among) covers))

/-- Writing into a register what it holds changes nothing. -/
theorem Machine.set_held (m : Machine) (r : Nat) : m.set r (m.reg r) = m := by
  unfold Machine.set
  cases m with
  | mk reg alive cells next =>
    congr 1
    funext x
    by_cases here : x = r
    · rw [if_yes here, here]
    · rw [if_no here]

theorem passes_good {sigs : Nat → Option Signature} {calls : Calls}
    (good : CallsGood sigs calls) : ∀ (code : Code) (width : Nat) (done rest : Check → Bool)
    (place : Nat → Blk) (tag : Blk → Option Tag) (c : Check) (m : Machine) (luck : Nat → Luck),
    Fits frame guest origin place tag c m → c.passes sigs width done code rest = true →
    (exec calls code luck m).Good frame guest origin m done rest
  | .act a, width, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    cases stepped : c.step a with
    | none => simp [stepped] at passed
    | some after =>
      simp only [stepped] at passed
      have next := step_fits fits (luck 0) a stepped
      unfold exec
      cases result : m.step (luck 0) a with
      | error =>
        rw [result] at next
        exact next.elim
      | stop => trivial
      | next machine =>
        rw [result] at next
        obtain ⟨⟨moved, marks, fits_after⟩, kept⟩ := next
        exact ⟨moved, marks, after, fits_after, passed, kept⟩
  | .skip, _, _, rest, place, tag, c, m, luck, fits, passed =>
    ⟨place, tag, c, fits, passed, Kept.same _ _ _⟩
  | .seq first second, width, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    have half := passes_good good first width done _ place tag c m luck fits passed
    unfold exec
    cases result : exec calls first luck m with
    | error =>
      rw [result] at half
      exact half.elim
    | stopped => trivial
    | left machine left =>
      rw [result] at half
      exact half
    | fell machine left =>
      rw [result] at half
      obtain ⟨moved, marks, after, fits_after, passed_after, kept⟩ := half
      exact Ended.Good.since kept
        (passes_good good second width done rest moved marks after machine left fits_after
          passed_after)
  | .either yes no, width, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    simp only [Bool.and_eq_true] at passed
    unfold exec
    by_cases way : (luck 0).yes = true
    · rw [if_yes way]
      exact passes_good good yes width done rest place tag c m _ fits passed.1
    · rw [if_no way]
      exact passes_good good no width done rest place tag c m _ fits passed.2
  | .stop, _, _, _, _, _, _, _, _, _, _ => trivial
  | .leave, _, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    exact ⟨place, tag, c, fits, passed, Kept.same _ _ _⟩
  | .loop body, width, done, rest, place, tag, c, m, luck, fits, passed => by
    have enter : ∀ (start : Check) (moved : Nat → Blk) (marks : Blk → Option Tag)
        (machine : Machine) (left : Nat → Luck) (count : Nat),
        Fits frame guest origin moved marks start machine →
        ((start.guesses sigs width body).any fun guess =>
          (guess.narrowed width).covers start width &&
            (guess.narrowed width).passes sigs width done body
              (fun after => (guess.narrowed width).covers after width) &&
            rest (guess.narrowed width)) = true →
        (rounds (exec calls body) count left machine).Good frame guest origin machine done rest := by
      intro start moved marks machine left count fits_start found
      simp only [List.any_eq_true, Bool.and_eq_true] at found
      obtain ⟨guess, _, ⟨covers_entry, passes_body⟩, rest_ok⟩ := found
      have wide : ∀ r, width ≤ r → (guess.narrowed width).seen r = .gone := by
        intro r far
        dsimp only [Check.narrowed]
        rw [if_no (Nat.not_lt.mpr far)]
      have trimmed : ∀ n, (guess.narrowed width).next ≤ n →
          (guess.narrowed width).root n = none := by
        intro n far
        dsimp only [Check.narrowed] at far ⊢
        rw [if_no (Nat.not_lt.mpr far)]
      have bare : ∀ r, width ≤ r → (guess.narrowed width).note r = {} := by
        intro r far
        dsimp only [Check.narrowed]
        rw [if_no (Nat.not_lt.mpr far)]
      exact rounds_good (exec calls body) wide bare trimmed
        (fun again marks' machine' left' fits_head =>
          passes_good good body width done _ again marks' (guess.narrowed width) machine' left'
            fits_head passes_body)
        rest_ok count _ _ machine left (fits_start.covered wide bare trimmed covers_entry)
    unfold Check.passes at passed
    unfold exec
    rcases Bool.or_eq_true_iff.mp passed with single | many
    case inr =>
      simp only [Bool.and_eq_true, List.any_eq_true, List.all_eq_true] at many
      obtain ⟨⟨first, among, covers_entry⟩, each⟩ := many
      have shape : ∀ head ∈ c.heads sigs width body,
          ∃ raw : Check, head = raw.narrowed width := by
        intro head inside
        unfold Check.heads at inside
        obtain ⟨raw, _, same⟩ := List.mem_map.mp inside
        exact ⟨raw, same.symm⟩
      have wide : ∀ head ∈ c.heads sigs width body, ∀ r, width ≤ r → head.seen r = .gone := by
        intro head inside r far
        obtain ⟨raw, same⟩ := shape head inside
        rw [same]
        dsimp only [Check.narrowed]
        rw [if_no (Nat.not_lt.mpr far)]
      have trimmed : ∀ head ∈ c.heads sigs width body, ∀ n, head.next ≤ n →
          head.root n = none := by
        intro head inside n far
        obtain ⟨raw, same⟩ := shape head inside
        rw [same] at far ⊢
        dsimp only [Check.narrowed] at far ⊢
        rw [if_no (Nat.not_lt.mpr far)]
      have bare : ∀ head ∈ c.heads sigs width body, ∀ r, width ≤ r → head.note r = {} := by
        intro head inside r far
        obtain ⟨raw, same⟩ := shape head inside
        rw [same]
        dsimp only [Check.narrowed]
        rw [if_no (Nat.not_lt.mpr far)]
      exact rounds_many (exec calls body) wide bare trimmed
        (fun head inside moved marks machine left fits_head => by
          have good_body := passes_good good body width done _ moved marks head machine left
            fits_head (each head inside).1
          cases result : exec calls body left machine with
          | error =>
            rw [result] at good_body
            exact good_body.elim
          | stopped => trivial
          | left after later =>
            rw [result] at good_body
            exact good_body
          | fell after later =>
            rw [result] at good_body
            obtain ⟨there, marks', state, fits_state, found, kept⟩ := good_body
            exact ⟨there, marks', state, fits_state, by simpa using found, kept⟩)
        (fun head inside => (each head inside).2) _ first among _ _ m _
        (fits.covered (wide first among) (bare first among) (trimmed first among)
          covers_entry)
    rcases Bool.or_eq_true_iff.mp single with whole | apart
    · exact enter c place tag m _ _ fits whole
    · simp only [Bool.and_eq_true] at apart
      obtain ⟨rest_now, first_round⟩ := apart
      cases count : (luck 0).count with
      | zero => exact ⟨place, tag, c, fits, rest_now, Kept.same _ _ _⟩
      | succ more =>
        have once := passes_good good body width done _ place tag c m (fun i => luck (i + 1)) fits
          first_round
        unfold rounds
        cases result : exec calls body (fun i => luck (i + 1)) m with
        | error =>
          rw [result] at once
          exact once.elim
        | stopped => trivial
        | left machine left =>
          rw [result] at once
          exact once
        | fell machine left =>
          rw [result] at once
          obtain ⟨moved, marks, first, fits_first, found, kept⟩ := once
          exact Ended.Good.since kept
            (enter first moved marks machine left more fits_first found)
  | .call f args into, width, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    cases known : sigs f with
    | none => simp [known] at passed
    | some sig =>
      simp only [known] at passed
      cases called : c.call sig args into with
      | none => simp [called] at passed
      | some after =>
        simp only [called] at passed
        have answer := good frame guest origin place tag c after m f sig args into luck fits known
          called
        unfold exec
        cases result : calls f (args.map m.reg) luck m with
        | error =>
          rw [result] at answer
          exact answer.elim
        | stopped => trivial
        | back machine value left =>
          rw [result] at answer
          simp only [Bool.and_eq_true] at passed
          obtain ⟨either, kept⟩ := answer
          rcases either with ⟨moved, marks, fits_after⟩ | ⟨empty, moved, marks, nothing, fits_after⟩
          · exact ⟨moved, marks, after, fits_after, passed.1,
              ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩⟩
          · have rest_empty := passed.2
            rw [nothing] at rest_empty
            exact ⟨moved, marks, empty, fits_after, rest_empty,
              ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩⟩
  | .callAny among args into, width, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    cases one : oneSignature sigs among with
    | none => simp [one] at passed
    | some sig =>
      simp only [one] at passed
      cases called : c.call sig args into with
      | none => simp [called] at passed
      | some after =>
        simp only [called] at passed
        unfold exec
        cases picked : among[(luck 0).index]? with
        | none => trivial
        | some f =>
          have known := oneSignature_some one f (List.mem_of_getElem? picked)
          have answer := good frame guest origin place tag c after m f sig args into
            (fun i => luck (i + 1)) fits known called
          dsimp only
          cases result : calls f (args.map m.reg) (fun i => luck (i + 1)) m with
          | error =>
            rw [result] at answer
            exact answer.elim
          | stopped => trivial
          | back machine value left =>
            rw [result] at answer
            simp only [Bool.and_eq_true] at passed
            obtain ⟨either, kept⟩ := answer
            rcases either with ⟨moved, marks, fits_after⟩ |
              ⟨empty, moved, marks, nothing, fits_after⟩
            · exact ⟨moved, marks, after, fits_after, passed.1,
                ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩⟩
            · have rest_empty := passed.2
              rw [nothing] at rest_empty
              exact ⟨moved, marks, empty, fits_after, rest_empty,
                ⟨kept.next, kept.alive, kept.cells, kept.sizes, kept.fixed, kept.still⟩⟩

  | .test r empty full, width, done, rest, place, tag, c, m, luck, fits, passed => by
    unfold Check.passes at passed
    have agree := fits.regs r
    unfold exec
    have filled : ∀ {x : Blk}, m.reg r = .ptr x → c.passes sigs width done full rest = true →
        (match m.reg r with
          | .null => exec calls empty luck m
          | _ => exec calls full luck m).Good frame guest origin m done rest := by
      intro x value passed_full
      rw [value]
      exact passes_good good full width done rest place tag c m luck fits passed_full
    have hollow : m.reg r = .null →
        (c.set r .null).passes sigs width done empty rest = true →
        (match m.reg r with
          | .null => exec calls empty luck m
          | _ => exec calls full luck m).Good frame guest origin m done rest := by
      intro value passed_empty
      have fits_empty : Fits frame guest origin place tag (c.set r .null) m := by
        have moved := fits.set r (s := .null) (v := .null) rfl
        rw [← value, Machine.set_held] at moved
        exact moved
      rw [value]
      exact passes_good good empty width done rest place tag (c.set r .null) m luck fits_empty
        passed_empty
    cases seen : c.seen r with
    | null =>
      simp only [seen] at passed
      rw [seen] at agree
      have value : m.reg r = .null := agree
      rw [value]
      exact passes_good good empty width done rest place tag c m luck fits passed
    | plain =>
      simp only [seen] at passed
      rw [seen] at agree
      have value : m.reg r = .plain := agree
      rw [value]
      exact passes_good good full width done rest place tag c m luck fits passed
    | root n =>
      simp only [seen] at passed
      rw [seen] at agree
      exact filled agree.2 passed
    | item tops s =>
      simp only [seen] at passed
      rw [seen] at agree
      obtain ⟨_, x, value, _⟩ := agree
      exact filled value passed
    | loose tops s =>
      simp only [seen, Bool.and_eq_true] at passed
      rw [seen] at agree
      obtain ⟨low, either⟩ := agree
      rcases either with nothing | ⟨x, value, inside⟩
      · exact hollow nothing passed.1
      · have fits_full : Fits frame guest origin place tag (c.set r (.item tops s)) m := by
          have moved := fits.set r (s := .item tops s) (v := .ptr x) ⟨low, x, rfl, inside⟩
          rw [← value, Machine.set_held] at moved
          exact moved
        have fits_firm : Fits frame guest origin place tag
            ((c.set r (.item tops s)).noted r (c.firm r)) m := by
          refine fits_full.noted r (c.firm r) fun firm tops' s' x' seen' value' live => ?_
          have same : Seen.item tops s = .item tops' s' := by
            simpa [Check.set] using seen'
          cases same
          exact fits.firms r tops s x' firm (Or.inr seen) value' live
        have fits_filled := fits_firm.filling (at_r := fits.note_at r) (by
          intro n i root came known alive
          exact fits.notes.cames r n i root came (by rw [value]; nofun) known alive)
        rw [value]
        exact passes_good good full width done rest place tag (c.filled r tops s) m luck
          fits_filled passed.2
    | gone =>
      simp only [seen, Bool.and_eq_true] at passed
      have either : m.reg r = .null ∨ (∃ x, m.reg r = .ptr x) ∨ m.reg r = .plain := by
        cases m.reg r <;> simp
      rcases either with value | ⟨x, value⟩ | value
      · exact hollow value passed.1
      · exact filled value passed.2
      · rw [value]
        exact passes_good good full width done rest place tag c m luck fits passed.2

/-- No memory error, and no block alive when the function ends. -/
def Ended.Clean : Ended → Prop
  | .error => False
  | .stopped => True
  | .left m _ => ∀ x, m.alive x = false
  | .fell m _ => ∀ x, m.alive x = false

/-- The claim with branches and loops: a function the ledger lets pass makes no memory
error and leaves no block alive, whichever way its branches go, however many rounds its
loops make and whatever its callees do. -/
theorem allowed_is_clean (code : Code) (allowed : allows code = true) (luck : Nat → Luck) :
    (exec Calls.none code luck .initial).Clean := by
  have good := passes_good callsGood_none code code.width Check.settled Check.settled _ _
    .initial .initial luck (fits_initial fun n => (n, 0)) allowed
  cases result : exec Calls.none code luck .initial with
  | error =>
    rw [result] at good
    exact good.elim
  | stopped => trivial
  | left machine left =>
    rw [result] at good
    obtain ⟨place, tag, c, fits, settled, _⟩ := good
    exact fits.empty settled
  | fell machine left =>
    rw [result] at good
    obtain ⟨place, tag, c, fits, settled, _⟩ := good
    exact fits.empty settled

end Tz.Ledger
