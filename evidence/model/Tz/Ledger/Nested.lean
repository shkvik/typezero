import Tz.Ledger.Examples

/-!
Values inside values: lists of lists, objects with fields, and looks held in lists and in
fields. The check lets the good functions pass; it refuses the bad ones, and on the machine
those really make a memory error or leave a block alive.
-/

namespace Tz.Ledger.Examples

/-- A list of lists of blocks. -/
def rows : Shape := .list docs

/-- An object with two fields: a block, and a list of blocks. -/
def person : Shape := .own .leaf (.own docs .leaf)

/-- An object with one field that is a look at a block of somebody else. -/
def cursor : Shape := .look .leaf .leaf

/-! Nesting. -/

/-- A list of lists is built, a block two levels down is read, and all is freed by the
shape. -/
def grid : List Act :=
  [.make 0 rows, .make 1 docs, .make 2 .leaf, .push 1 0 2, .push 0 0 1, .item 3 0 0,
    .item 4 3 0, .read 4, .drop 0 rows]

/-- The list of lists is freed as a list of blocks: what the inner lists own is left. -/
def gridShallow : List Act :=
  [.make 0 rows, .make 1 docs, .make 2 .leaf, .push 1 0 2, .push 0 0 1, .drop 0 docs]

/-- `grid[0].push(doc)`: a block is put into a list inside the value. -/
def gridInner : List Act :=
  [.make 0 rows, .make 1 docs, .push 0 0 1, .item 3 0 0, .make 2 .leaf, .push 3 0 2,
    .readAll 3 0, .drop 0 rows]

/-- A look two levels down is used after the inner list was taken out and freed. -/
def gridLookAfterTake : List Act :=
  [.make 0 rows, .make 1 docs, .make 2 .leaf, .push 1 0 2, .push 0 0 1, .item 3 0 0,
    .item 4 3 0, .take 5 0 0, .drop 5 docs, .read 4, .drop 0 rows]

/-- One inner list is put into two lists of lists. -/
def gridTwice : List Act :=
  [.make 0 rows, .make 1 rows, .make 2 docs, .push 0 0 2, .push 1 0 2, .drop 0 rows,
    .drop 1 rows]

/-- `const row = grid.pop()`: the inner list is a value of its own from then on. -/
def gridTake : List Act :=
  [.make 0 rows, .make 1 docs, .make 2 .leaf, .push 1 0 2, .push 0 0 1, .take 5 0 0,
    .readAll 5 0, .drop 5 docs, .drop 0 rows]

example : accepts grid = true := by decide
example : breaks grid = false := by decide
example : accepts gridShallow = false := by decide
example : breaks gridShallow = true := by decide
example : accepts gridInner = true := by decide
example : breaks gridInner = false := by decide
example : accepts gridLookAfterTake = false := by decide
example : breaks gridLookAfterTake = true := by decide
example : accepts gridTwice = false := by decide
example : breaks gridTwice = true := by decide
example : accepts gridTake = true := by decide
example : breaks gridTake = false := by decide

/-! Fields. -/

/-- `const p = { name: new Doc(), docs: [] }; if (p.name != undefined) p.name.x;` -/
def personMade : Code :=
  .all [Act.make 0 person, Act.make 1 .leaf, Act.store 0 0 1, Act.make 2 docs,
    Act.store 0 1 2, Act.field 3 0 0, .test 3 .skip (Act.read 3), Act.drop 0 person]

/-- A field is written twice: the first block is lost. -/
def personOverwritten : Code :=
  .all [Act.make 0 person, Act.make 1 .leaf, Act.store 0 0 1, Act.make 2 .leaf,
    Act.store 0 0 2, Act.drop 0 person]

/-- `p.name = other`: the old value is taken out and freed, the new one is put in. -/
def personReplaced : Code :=
  .all [Act.make 0 person, Act.make 1 .leaf, Act.store 0 0 1, Act.make 2 .leaf,
    Act.field 3 0 0,
    .test 3 (Act.push 0 0 2) (.all [Act.take 4 0 0, Act.push 0 0 2, Act.drop 4 .leaf]),
    Act.drop 0 person]

/-- A field that may be nothing is read without a test. -/
def personUntested : Code :=
  .all [Act.make 0 person, Act.field 3 0 0, Act.read 3, Act.drop 0 person]

/-- `const c = { at: doc }; c.at.x;` while the block lives. -/
def cursorGood : Code :=
  .all [Act.make 0 .leaf, Act.make 1 cursor, Act.store 1 0 0, Act.item 2 1 0, Act.read 2,
    Act.drop 1 cursor, Act.drop 0 .leaf]

/-- The block is freed, and then read through the look the object holds. -/
def cursorStale : Code :=
  .all [Act.make 0 .leaf, Act.make 1 cursor, Act.store 1 0 0, Act.drop 0 .leaf,
    Act.item 2 1 0, Act.read 2, Act.drop 1 cursor]

example : allows personMade = true := by decide
example : breaksWith true 0 personMade = false := by decide
example : allows personOverwritten = false := by decide
example : breaksWith true 0 personOverwritten = true := by decide
example : allows personReplaced = true := by decide
example : breaksWith true 0 personReplaced = false := by decide
example : allows personUntested = false := by decide
example : breaksWith true 0 personUntested = true := by decide
example : allows cursorGood = true := by decide
example : breaksWith true 0 cursorGood = false := by decide
example : allows cursorStale = false := by decide
example : breaksWith true 0 cursorStale = true := by decide

/-! Lists of looks, to the end: a look is read out of the list, a look is taken out of
it, and functions take and give such lists. -/

/-- `const some = docs.filter(...); some[0].name;` -/
def viewItem : List Act :=
  [made 0, looks 1, item 2 0, push 1 2, item 3 1, read 3, shut 1, drop 0]

/-- The same after the list of owners was given away. -/
def viewItemAfterGive : List Act :=
  [made 0, looks 1, item 2 0, push 1 2, drop 0, item 3 1, read 3, shut 1]

/-- `const one = some.pop(); one.name;` -/
def viewTake : List Act :=
  [made 0, looks 1, item 2 0, push 1 2, .take 3 1 0, read 3, shut 1, drop 0]

example : accepts viewItem = true := by decide
example : breaks viewItem = false := by decide
example : accepts viewItemAfterGive = false := by decide
example : breaks viewItemAfterGive = true := by decide
example : accepts viewTake = true := by decide
example : breaks viewTake = false := by decide

/-- `function filter(items: Read<Doc[]>): Read<Doc>[]`: the looks of the result look into
the parameter. -/
def fFilter : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .fresh views [0] }
    body := .all [looks 1, item 2 0, push 1 2], out := 1 }

/-- `function tally(view: Read<Doc>[], from: Read<Doc[]>)`: the looks of the first
parameter look into the second. -/
def fTally : Function :=
  { sig :=
      { params := [⟨.read, views, false, [1], false⟩, ⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := .all [item 2 0, read 2, readAll 0], out := 2 }

/-- `const docs = made(); const some = filter(docs); tally(some, docs); consume(docs);` -/
def fFilterMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 10 [0] 1, readAll 1, .call 11 [1, 0] 3, shut 1,
      .call 1 [0] 3]
    out := 3 }

/-- `const some = filter(docs); consume(docs); count(some);` -/
def fFilterOutlives : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 10 [0] 1, .call 1 [0] 3, readAll 1, shut 1], out := 3 }

def filters : List Function := lookers ++ [fFilter, fTally]

example : Program.allPass (filters ++ [fFilterMain]) = true := by native_decide
example : breaksProgram (filters ++ [fFilterMain]) 12 = false := by native_decide
example : fFilterOutlives.passes (Program.of filters).sigs = false := by native_decide
example : breaksProgram (filters ++ [fFilterOutlives]) 12 = true := by native_decide

end Tz.Ledger.Examples
