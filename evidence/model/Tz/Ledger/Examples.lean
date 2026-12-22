import Tz.Ledger.Program

/-!
Functions that show the model means something: the check lets good ones pass, it refuses
the kinds of functions the measure of 20.12.2026 found the ledger of the compiler blind to,
and on the machine those really make a memory error or leave a block alive.
-/

namespace Tz.Ledger.Examples

/-- A list that owns blocks without parts, and a list of looks at such blocks. -/
def docs : Shape := .list .leaf

def views : Shape := .looks .leaf

/-! The acts of the first examples, in short: a block is a block without parts or a list
of them. -/

def make (r : Nat) (whole : Bool) : Act := .make r (if whole then docs else .leaf)
def looks (r : Nat) : Act := .make r views
def made (r : Nat) : Act := .made r
def copy (r s : Nat) : Act := .copy r s
def clear (r : Nat) : Act := .clear r
def read (r : Nat) : Act := .read r
def peek (r : Nat) : Act := .peek r
def readAll (a : Nat) : Act := .readAll a 0
def item (r a : Nat) : Act := .item r a 0
def push (a v : Nat) : Act := .push a 0 v
def free (r : Nat) : Act := .drop r .leaf
def shut (r : Nat) : Act := .drop r views
def drop (a : Nat) : Act := .drop a docs
def change (a : Nat) : Act := .change a
def freeIf (r : Nat) : Act := .dropIf r .leaf
def dropIf (a : Nat) : Act := .dropIf a docs

/-- The callee makes two items, a read picks the first, the callee throws every item away. -/
def hard : Nat → Luck := fun _ => { count := 2, index := 0, goes := fun _ => true }

/-- A memory error on the way, or a block alive at the end among the first few names. -/
def breaks (acts : List Act) : Bool :=
  match run hard acts .initial with
  | .error => true
  | .stopped => false
  | .done m => (List.range m.next).any fun n => (List.range 4).any fun j => m.alive (n, j)

/-! Good functions. -/

/-- `const docs = made(); count(docs);` and the list is freed with its items at the end. -/
def readThenDrop : List Act := [made 0, readAll 0, drop 0]

/-- A list is built item by item; the item is read through its own variable while the list
lives. -/
def built : List Act := [make 0 true, make 1 false, push 0 1, read 1, readAll 0, drop 0]

/-- `const first = docs[0]; first.name;` before the list is given to `consume`. -/
def lookThenGive : List Act := [made 0, item 1 0, read 1, drop 0]

/-- The list is changed, and only then an item is looked at. -/
def changeThenLook : List Act := [made 0, change 0, item 1 0, read 1, drop 0]

example : accepts readThenDrop = true := by decide
example : accepts built = true := by decide
example : accepts lookThenGive = true := by decide
example : accepts changeThenLook = true := by decide
example : breaks readThenDrop = false := by decide
example : breaks built = false := by decide

/-! Kind 1 of the measure: a value is used after it was given away.
`consume(docs); count(docs);` -/

def useAfterGive : List Act := [made 0, drop 0, readAll 0]

/-- `let other = docs; consume(other); docs.pop();`: the same block under two names. -/
def useAfterGiveOfCopy : List Act := [made 0, copy 1 0, drop 1, read 0]

/-- The variable is emptied after the give, and then read: a read through nothing. -/
def useOfEmptied : List Act := [made 0, drop 0, clear 0, read 0]

/-- `keep(doc); size(doc);` where `size` tests for nothing first: the variable holds
nothing after the give, so no memory is touched. The answer of the program is wrong, the
memory is not broken: this is for the ownership check to refuse, not for the ledger. -/
def testedAfterGive : List Act := [make 0 false, free 0, clear 0, peek 0]

example : accepts testedAfterGive = true := by decide
example : breaks testedAfterGive = false := by decide
example : accepts useAfterGive = false := by decide
example : breaks useAfterGive = true := by decide
example : accepts useAfterGiveOfCopy = false := by decide
example : breaks useAfterGiveOfCopy = true := by decide
example : accepts useOfEmptied = false := by decide
example : breaks useOfEmptied = true := by decide

/-! Kind 2: a look outlives its owner. -/

/-- `const first = docs[0]; consume(docs); first.name;` -/
def lookAfterGive : List Act := [made 0, item 1 0, drop 0, read 1]

/-- `const first = docs[0]; docs.splice(0); first.name;` -/
def lookAfterChange : List Act := [made 0, item 1 0, change 0, read 1, drop 0]

example : accepts lookAfterGive = false := by decide
example : breaks lookAfterGive = true := by decide
example : accepts lookAfterChange = false := by decide
example : breaks lookAfterChange = true := by decide

/-! Kind 3: a look is stored where an owner is wanted, so the block is freed twice. -/

/-- An item of one list is put into another list that owns its items. -/
def lookStoredAsOwner : List Act :=
  [made 0, make 1 true, item 2 0, push 1 2, drop 1, drop 0]

/-- The same block is put into a list twice. -/
def pushedTwice : List Act := [make 0 true, make 1 false, push 0 1, push 0 1, drop 0]

example : accepts lookStoredAsOwner = false := by decide
example : breaks lookStoredAsOwner = true := by decide
example : accepts pushedTwice = false := by decide
example : breaks pushedTwice = true := by decide

/-! Kind 4: a list that owns its items is freed alone, and the items leak; or nothing is
freed at all. -/

def freedAlone : List Act := [made 0, free 0]

def neverFreed : List Act := [made 0, readAll 0]

example : accepts freedAlone = false := by decide
example : breaks freedAlone = true := by decide
example : accepts neverFreed = false := by decide
example : breaks neverFreed = true := by decide

/-! Lists of looks: what `filter` gives. The list is a block of its own, its items belong
to the list it was made from. -/

/-- `const some = docs.filter(...); count(some);`, the list of looks is freed alone, the
list of owners with its items. -/
def filtered : List Act := [made 0, looks 1, item 2 0, push 1 2, readAll 1, shut 1, drop 0]

/-- A list of looks at a block that is not in any list. -/
def lookAtOne : List Act := [make 0 false, looks 1, push 1 0, readAll 1, shut 1, free 0]

example : accepts filtered = true := by decide
example : breaks filtered = false := by decide
example : accepts lookAtOne = true := by decide
example : breaks lookAtOne = false := by decide

/-- H117: the list of looks is freed with its items, as if it owned them. -/
def looksDropped : List Act := [made 0, looks 1, item 2 0, push 1 2, drop 1, drop 0]

/-- `const some = docs.filter(...); consume(docs); count(some);` -/
def looksAfterGive : List Act :=
  [made 0, looks 1, item 2 0, push 1 2, drop 0, readAll 1, shut 1]

/-- `const some = docs.filter(...); docs.splice(0); count(some);` -/
def looksAfterChange : List Act :=
  [made 0, looks 1, item 2 0, push 1 2, change 0, readAll 1, shut 1, drop 0]

/-- The block a list of looks looks at is freed before the list is read. -/
def looksAfterFree : List Act := [make 0 false, looks 1, push 1 0, free 0, readAll 1, shut 1]

/-- The list of looks itself is never freed. -/
def looksLeaked : List Act := [made 0, looks 1, item 2 0, push 1 2, readAll 1, drop 0]

example : accepts looksDropped = false := by decide
example : breaks looksDropped = true := by decide
example : accepts looksAfterGive = false := by decide
example : breaks looksAfterGive = true := by decide
example : accepts looksAfterChange = false := by decide
example : breaks looksAfterChange = true := by decide
example : accepts looksAfterFree = false := by decide
example : breaks looksAfterFree = true := by decide
example : accepts looksLeaked = false := by decide
example : breaks looksLeaked = true := by decide

/-! Branches, returns and loops. -/

/-- A run with the given way of every branch and so many rounds of every loop breaks. -/
def breaksWith (yes : Bool) (rounds : Nat) (code : Code) : Bool :=
  match exec Calls.none code
    (fun _ => { count := rounds, index := 0, goes := fun _ => true, yes := yes }) .initial with
  | .error => true
  | .stopped => false
  | .left m _ => (List.range m.next).any fun n => (List.range 4).any fun j => m.alive (n, j)
  | .fell m _ => (List.range m.next).any fun n => (List.range 4).any fun j => m.alive (n, j)

/-- `if (c) { consume(docs); }`, and at the end the compiler frees what is still there. -/
def givenInOneBranch : Code := .all [made 0, .either (.all [drop 0, clear 0]) .skip, dropIf 0]

/-- The same, but the end frees the list whatever the branch did. -/
def givenThenFreed : Code := .all [made 0, .either (drop 0) .skip, drop 0]

/-- The list is given in one branch and nothing frees it in the other. -/
def givenOrLeaked : Code := .all [made 0, .either (drop 0) .skip]

/-- `if (c) { consume(docs); return; } count(docs);` -/
def returnsEarly : Code :=
  .all [made 0, .either (.all [drop 0, .leave]) .skip, readAll 0, drop 0]

example : allows givenInOneBranch = true := by decide
example : allows givenThenFreed = false := by decide
example : breaksWith true 0 givenThenFreed = true := by decide
example : allows givenOrLeaked = false := by decide
example : breaksWith false 0 givenOrLeaked = true := by decide
example : allows returnsEarly = true := by decide

/-- `while (c) { count(docs); }` -/
def readInLoop : Code := .all [made 0, .loop (readAll 0), drop 0]

/-- `while (c) { docs = made(); }`: each round frees the old list and holds a new one. -/
def remadeInLoop : Code := .all [made 0, .loop (.all [drop 0, made 0]), drop 0]

/-- `while (c) { const more = made(); count(more); }` -/
def localInLoop : Code := .loop (.all [made 1, readAll 1, drop 1])

/-- `while (c) { consume(docs); }`: the second round gives what is gone. -/
def givenInLoop : Code := .all [made 0, .loop (drop 0)]

/-- `const first = docs[0]; while (c) { first.name; docs.pop(); }` -/
def lookAcrossRounds : Code :=
  .all [made 0, item 1 0, .loop (.all [read 1, change 0]), drop 0]

/-- `while (c) { docs = made(); }` with nothing freeing the old list. -/
def leakInLoop : Code := .all [.loop (made 0), dropIf 0]

example : allows readInLoop = true := by decide
example : allows remadeInLoop = true := by decide
example : allows localInLoop = true := by decide
example : allows givenInLoop = false := by decide
example : breaksWith true 2 givenInLoop = true := by decide
example : allows lookAcrossRounds = false := by decide
example : breaksWith true 2 lookAcrossRounds = true := by decide
example : allows leakInLoop = false := by decide
example : breaksWith true 2 leakInLoop = true := by decide

/-! Whole programs: every function is judged against its signature, a call by the
signature of the callee. -/

/-- `function made(): Doc[]` -/
def fMade : Function :=
  { sig := { params := [], gives := .fresh docs [] }, body := made 0, out := 0 }

/-- `function consume(items: Own<Doc[]>)` -/
def fConsume : Function :=
  { sig := { params := [⟨.own, docs, false, [], false⟩], gives := .nothing }, body := drop 0, out := 0 }

/-- `function count(items: Read<Doc[]>)` -/
def fCount : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }, body := readAll 0, out := 0 }

/-- `function grow(items: Doc[])`: pushes a new item into the list it was lent. -/
def fGrow : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩], gives := .nothing }
    body := .all [make 1 false, push 0 1, clear 1], out := 1 }

/-- `function pass(items: Own<Doc[]>): Doc[]`: gives back what it was given. -/
def fPass : Function :=
  { sig := { params := [⟨.own, docs, false, [], false⟩], gives := .fresh docs [] }, body := .skip, out := 0 }

/-- `function twice(items: Read<Doc[]>)`: calls `count` two times, and itself once. -/
def fTwice : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := .all [.call 2 [0] 1, .call 2 [0] 1, .either (.call 5 [0] 1) .skip], out := 1 }

/-- `const docs = made(); count(docs); grow(docs); twice(docs); consume(pass(docs));` -/
def fMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 2 [0] 1, .call 3 [0] 1, .call 5 [0] 1, .call 4 [0] 2,
      .call 1 [2] 1]
    out := 1 }

def good : List Function := [fMade, fConsume, fCount, fGrow, fPass, fTwice, fMain]

/-- A run of the program from the function `main` breaks. -/
def breaksProgram (functions : List Function) (main : Nat) : Bool :=
  match (Program.of functions).run 12 main []
    (fun _ => { count := 2, index := 0, goes := fun _ => true }) .initial with
  | .error => true
  | .stopped => false
  | .back m _ _ => (List.range m.next).any fun n => (List.range 4).any fun j => m.alive (n, j)

example : Program.allPass good = true := by native_decide
example : breaksProgram good 6 = false := by native_decide

/-- `consume(docs); count(docs);` -/
def fUseAfterGive : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 1 [0] 1, .call 2 [0] 1], out := 1 }

example : fUseAfterGive.passes (Program.of (good ++ [fUseAfterGive])).sigs = false := by decide
example : breaksProgram (good ++ [fUseAfterGive]) 7 = true := by native_decide

/-- `function count(items: Read<Doc[]>)` that frees the list it may only read. -/
def fCountFrees : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }, body := drop 0, out := 0 }

/-- `function grow(items: Read<Doc[]>)`: changes a list it may only read. -/
def fReadChanges : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }, body := change 0, out := 0 }

/-- `function made(): Doc[]` that gives nothing back and frees nothing. -/
def fMadeLeaks : Function :=
  { sig := { params := [], gives := .nothing }, body := made 0, out := 0 }

/-- `const first = docs[0]; grow(docs); first.name;`: a look into a list that was lent for
a change. -/
def fLookAfterGrow : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, item 1 0, .call 3 [0] 2, read 1, drop 0], out := 2 }

/-- `const first = docs[0]; count(docs); first.name;`: a look into a list that was only
read stays good. -/
def fLookAfterCount : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, item 1 0, .call 2 [0] 2, read 1, drop 0], out := 2 }

example : fCountFrees.passes (Program.of good).sigs = false := by decide
example : fReadChanges.passes (Program.of good).sigs = false := by decide
example : fMadeLeaks.passes (Program.of good).sigs = false := by decide
example : fLookAfterGrow.passes (Program.of good).sigs = false := by decide
example : fLookAfterCount.passes (Program.of good).sigs = true := by decide

/-! Functions that give back a look, and calls through an address. -/

/-- `function same(items: Read<Doc[]>): Read<Doc[]> { return items; }` -/
def fSame : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .look 0 }, body := .skip, out := 0 }

/-- `function first(items: Read<Doc[]>): Read<Doc> { return items[0]; }` -/
def fFirst : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .item [0] .leaf }, body := item 1 0, out := 1 }

/-- A second function with the signature of `count`. -/
def fCountAgain : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := .all [readAll 0, readAll 0], out := 0 }

def lookers : List Function := good ++ [fSame, fFirst, fCountAgain]

/-- `const docs = made(); const view = same(docs); count(view); const one = first(docs);
one.name; counter(docs); consume(docs);` where `counter` is `count` or its twin, found when
the program runs. -/
def fLooksMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 7 [0] 1, .call 2 [1] 3, .call 8 [0] 2, read 2,
      .callAny [2, 9] [0] 3, .call 1 [0] 3]
    out := 3 }

/-- `const view = same(docs); consume(docs); count(view);` -/
def fLookOutlives : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 7 [0] 1, .call 1 [0] 3, .call 2 [1] 3], out := 3 }

/-- A `same` that gives back a list of its own where its signature promises a look. -/
def fSameLies : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .look 0 }, body := made 1, out := 1 }

/-- A call through an address where the two functions have two signatures: one takes the
list, the other only reads it. -/
def fMixedAddress : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .callAny [1, 2] [0] 1, drop 0], out := 1 }

example : Program.allPass (lookers ++ [fLooksMain]) = true := by native_decide
example : breaksProgram (lookers ++ [fLooksMain]) 10 = false := by native_decide
example : fLookOutlives.passes (Program.of lookers).sigs = false := by decide
example : breaksProgram (lookers ++ [fLookOutlives]) 10 = true := by native_decide
example : fSameLies.passes (Program.of lookers).sigs = false := by decide
example : fMixedAddress.passes (Program.of lookers).sigs = false := by decide

/-! A parameter that may be nothing: the callee is judged with it and without it. -/

/-- `function size(item: Read<Doc> | undefined) { if (item == undefined) return; item.name }` -/
def fSize : Function :=
  { sig := { params := [⟨.read, .leaf, true, [], false⟩], gives := .nothing }
    body := .test 0 .skip (read 0), out := 0 }

/-- The same without the test: it reads through nothing when nothing is passed. -/
def fSizeBlind : Function :=
  { sig := { params := [⟨.read, .leaf, true, [], false⟩], gives := .nothing }, body := read 0, out := 0 }

/-- `const one = new Doc(); size(one); size(undefined);` -/
def fSizeMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [make 0 false, .call 0 [0] 2, .call 0 [1] 2, free 0], out := 2 }

example : Program.allPass [fSize, fSizeMain] = true := by native_decide
example : breaksProgram [fSize, fSizeMain] 1 = false := by native_decide
example : fSizeBlind.passes (Program.of [fSizeBlind, fSizeMain]).sigs = false := by decide
example : breaksProgram [fSizeBlind, fSizeMain] 1 = true := by native_decide

end Tz.Ledger.Examples

#print axioms Tz.Ledger.accepted_is_clean
#print axioms Tz.Ledger.allowed_is_clean
#print axioms Tz.Ledger.program_is_clean
