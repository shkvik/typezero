import Tz.Ledger.Nested

/-!
A block inside a value as an argument. `size(items[0])`: the callee reads the item; the
list and every look into it are after the call what they were before it. What is only read
may lie one inside another: `same(item, item)`, `same(items[0], items[1])`,
`measure(items[0], items)`. `grow(grid[0])`: the callee changes the row; the grid holds
what the callee left, and a look into the grid is gone when it may point deeper than the
row. The check refuses to give such a block away, and to pass for a change or to give away
a value that something read in the same call lies inside. What it refuses for a reason
really breaks on the machine.
-/

namespace Tz.Ledger.Parts

open Tz.Ledger.Examples

/-- `function size(doc: Read<Doc>)` -/
def fSize : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩], gives := .nothing }, body := read 0, out := 1 }

/-- `function eat(doc: Own<Doc>)` -/
def fEat : Function :=
  { sig := { params := [⟨.own, .leaf, false, [], false⟩], gives := .nothing }, body := free 0, out := 1 }

/-- `function poke(doc: Doc)`: the item is lent for a change. -/
def fPoke : Function :=
  { sig := { params := [⟨.lent, .leaf, false, [], false⟩], gives := .nothing }, body := read 0, out := 1 }

/-- `function same(a: Read<Doc>, b: Read<Doc>)` -/
def fSame : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩, ⟨.read, .leaf, false, [], false⟩], gives := .nothing }
    body := .all [read 0, read 1], out := 2 }

/-- `function count(items: Read<Doc[]>)` -/
def fTotal : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }, body := readAll 0, out := 1 }

/-- `function first(items: Read<Doc[]>): Read<Doc>`: a look at an item of the parameter. -/
def fFirst : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .item 0 .leaf }
    body := item 1 0, out := 1 }

/-- `function self(doc: Read<Doc>): Read<Doc>`: the very value of the parameter. -/
def fSelf : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩], gives := .look 0 }, body := copy 1 0, out := 1 }

/-- `function measure(doc: Read<Doc>, all: Read<Doc[]>)` -/
def fMeasure : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩, ⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := .all [read 0, readAll 1], out := 2 }

/-- `function each(items: Read<Doc[]>) { size(items[0]); }`: an item of a list the function
may only read is passed on to be read. -/
def fEach : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := .all [item 1 0, .call 0 [1] 2, read 1], out := 2 }

/-- `function grow(items: Doc[])`: puts a new item into the list it was lent. -/
def fGrowRow : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩], gives := .nothing }
    body := .all [make 1 false, push 0 1, clear 1], out := 1 }

/-- `function shrink(items: Doc[])`: takes an item out of the list it was lent and frees
it. -/
def fShrink : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩], gives := .nothing }
    body := .all [Act.take 1 0 0, free 1], out := 2 }

/-- `function cut(grid: Read<Doc[][]>) { shrink(grid[0]); }`: a row of a grid the function
may only read is lent for a change. -/
def fCut : Function :=
  { sig := { params := [⟨.read, rows, false, [], false⟩], gives := .nothing }
    body := .all [Act.item 1 0 0, .call 10 [1] 2], out := 2 }

def parts : List Function :=
  [fSize, fEat, fPoke, fSame, fTotal, fFirst, fSelf, fMeasure, fEach, fGrowRow, fShrink]

/-- A function without parameters and without a result. -/
def plain (acts : List Code) : Function :=
  { sig := { params := [], gives := .nothing }, body := .all acts, out := 9 }

def judged (function : Function) : Bool :=
  function.passes (Program.of (parts ++ [function])).sigs

def broken (function : Function) : Bool :=
  breaksProgram (parts ++ [function]) parts.length

example : Program.allPass parts = true := by native_decide

/-- `const item = items[0]; size(item); item.x; count(items);` -/
def pItem : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 0 [2] 3, read 2, .call 4 [0] 3,
    drop 0]

/-- `eat(items[0])`: an item is given away while its list holds it. -/
def pItemGiven : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 1 [2] 3, drop 0]

/-- `poke(items[0])`: an item is lent for a change. -/
def pItemLent : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 2 [2] 3, drop 0]

/-- `same(item, item)`: one block for two parameters that are read. -/
def pItemTwice : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 3 [2, 2] 3, drop 0]

/-- `same(items[0], items[1])`: two items of one list. -/
def pTwoItems : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, item 4 0, .call 3 [2, 4] 3, drop 0]

/-- `same(a[0], b[0])`: items of two lists. -/
def pTwoLists : Function :=
  plain [make 0 true, make 1 false, push 0 1, make 5 true, make 6 false, push 5 6, item 2 0,
    item 4 5, .call 3 [2, 4] 3, read 2, read 4, drop 0, drop 5]

/-- `measure(items[0], items)`: an item and its list, both read. -/
def pItemAndList : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 7 [2, 0] 3, drop 0]

/-- `count(grid[0]); const doc = first(grid[0]); doc.x;` -/
def pRow : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.make 2 .leaf, Act.push 1 0 2, Act.push 0 0 1,
    Act.item 3 0 0, .call 4 [3] 6, .call 5 [3] 4, Act.read 4, Act.drop 0 rows]

/-- `const doc = first(grid[0]); const row = grid.pop(); drop(row); doc.x;` -/
def pRowStale : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.make 2 .leaf, Act.push 1 0 2, Act.push 0 0 1,
    Act.item 3 0 0, .call 5 [3] 4, Act.take 5 0 0, Act.drop 5 docs, Act.read 4,
    Act.drop 0 rows]

/-- `const doc = self(items[0]); doc.x;` -/
def pSelf : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 6 [2] 3, read 3, drop 0]

/-- `const doc = self(items[0]); consume(items); doc.x;` -/
def pSelfStale : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 6 [2] 3, drop 0, read 3]

/-- `const found = [items[0]]; size(items[0]); found[0].x;`: a list of looks into the list
is read after the call. -/
def pLooksKept : Function :=
  plain [make 0 true, make 1 false, push 0 1, looks 4, item 2 0, push 4 2, .call 0 [2] 3,
    item 5 4, read 5, shut 4, drop 0]

/-- `const p = { name, docs }; if (p.docs != undefined) count(p.docs);` -/
def pField : Function :=
  plain [Act.make 0 person, Act.make 2 docs, Act.store 0 1 2, Act.field 3 0 1,
    .test 3 .skip (.call 4 [3] 5), Act.drop 0 person]

/-- `size(items[0])` with a callee that wants a list. -/
def pWrongShape : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 4 [2] 3, drop 0]

/-- `each(items)` -/
def pEach : Function :=
  plain [make 0 true, make 1 false, push 0 1, .call 8 [0] 2, drop 0]

/-- `const item = items[0]; consume(items); size(item);`: a look that is gone is passed. -/
def pGoneItem : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, drop 0, .call 0 [2] 3]

example : judged pItem = true := by native_decide
example : broken pItem = false := by native_decide
example : judged pItemGiven = false := by native_decide
example : broken pItemGiven = true := by native_decide
example : judged pItemLent = true := by native_decide
example : broken pItemLent = false := by native_decide
example : judged pItemTwice = true := by native_decide
example : broken pItemTwice = false := by native_decide
example : judged pTwoItems = true := by native_decide
example : broken pTwoItems = false := by native_decide
example : judged pTwoLists = true := by native_decide
example : broken pTwoLists = false := by native_decide
example : judged pItemAndList = true := by native_decide
example : broken pItemAndList = false := by native_decide
example : judged pRow = true := by native_decide
example : broken pRow = false := by native_decide
example : judged pRowStale = false := by native_decide
example : broken pRowStale = true := by native_decide
example : judged pSelf = true := by native_decide
example : broken pSelf = false := by native_decide
example : judged pSelfStale = false := by native_decide
example : broken pSelfStale = true := by native_decide
example : judged pLooksKept = true := by native_decide
example : broken pLooksKept = false := by native_decide
example : judged pField = true := by native_decide
example : broken pField = false := by native_decide
example : judged pWrongShape = false := by native_decide
example : judged pEach = true := by native_decide
example : broken pEach = false := by native_decide
example : judged pGoneItem = false := by native_decide
example : broken pGoneItem = true := by native_decide

/-! A block inside a value lent for a change. -/

/-- `const row = grid[0]; grow(row); grow(row); count(grid[0]);` -/
def pRowGrown : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.push 0 0 1, Act.item 3 0 0, .call 9 [3] 6,
    .call 9 [3] 6, Act.item 4 0 0, .call 4 [4] 6, Act.drop 0 rows]

/-- `const doc = grid[0][0]; shrink(grid[0]); doc.x;`: a look into the row is read after
the callee changed the row. -/
def pRowShrunk : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.make 2 .leaf, Act.push 1 0 2, Act.push 0 0 1,
    Act.item 3 0 0, Act.item 4 3 0, .call 10 [3] 6, Act.read 4, Act.drop 0 rows]

/-- `const other = grid[1]; grow(grid[0]); count(other);`: a look at another row is still
good: a row cannot be deeper than the row that was lent. -/
def pOtherRow : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.push 0 0 1, Act.make 2 docs, Act.push 0 0 2,
    Act.item 3 0 0, Act.item 4 0 0, .call 9 [3] 6, .call 4 [4] 6, Act.drop 0 rows]

/-- `const p = { name, docs }; grow(p.docs); count(p.docs);`: a method that changes a
field. -/
def pFieldGrown : Function :=
  plain [Act.make 0 person, Act.make 2 docs, Act.store 0 1 2, Act.field 3 0 1,
    .test 3 .skip (.call 9 [3] 5), Act.field 4 0 1, .test 4 .skip (.call 4 [4] 5),
    Act.drop 0 person]

/-- `eat(grid[0][0])` stays refused, and so does `consume(grid[0])`. -/
def pRowGiven : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.push 0 0 1, Act.item 3 0 0,
    .call 11 [3] 6, Act.drop 0 rows]

/-- `function consume(items: Own<Doc[]>)` -/
def fTakeRow : Function :=
  { sig := { params := [⟨.own, docs, false, [], false⟩], gives := .nothing }, body := drop 0, out := 1 }

/-- `const doc = grid[0][0]; cut(grid); doc.x;`: the caller trusts that `cut` only reads. -/
def pCut : Function :=
  plain [Act.make 0 rows, Act.make 1 docs, Act.make 2 .leaf, Act.push 1 0 2, Act.push 0 0 1,
    Act.item 3 0 0, Act.item 4 3 0, .call 11 [0] 6, Act.read 4, Act.drop 0 rows]

example : judged pRowGrown = true := by native_decide
example : broken pRowGrown = false := by native_decide
example : judged pRowShrunk = false := by native_decide
example : broken pRowShrunk = true := by native_decide
example : judged pOtherRow = true := by native_decide
example : broken pOtherRow = false := by native_decide
example : judged pFieldGrown = true := by native_decide
example : broken pFieldGrown = false := by native_decide
example : (plain [Act.make 0 rows, Act.make 1 docs, Act.push 0 0 1, Act.item 3 0 0,
    .call 11 [3] 6, Act.drop 0 rows]).passes
      (Program.of (parts ++ [fTakeRow, pRowGiven])).sigs = false := by native_decide
example : breaksProgram (parts ++ [fTakeRow, pRowGiven]) 12 = true := by native_decide
example : fCut.passes (Program.of (parts ++ [fCut, pCut])).sigs = false := by native_decide
example : pCut.passes (Program.of (parts ++ [fCut, pCut])).sigs = true := by native_decide
example : breaksProgram (parts ++ [fCut, pCut]) 12 = true := by native_decide

/-! What is only read may lie one inside another; what is changed or taken may not hold what
is read in the same call. -/

/-- `function describe(p: Read<Person>, docs: Read<Doc[]>)` -/
def fDescribe : Function :=
  { sig := { params := [⟨.read, person, false, [], false⟩, ⟨.read, docs, false, [], false⟩]
             gives := .nothing }
    body := .all [Act.read 0, readAll 1], out := 2 }

/-- `const p = { name, docs }; if (p.docs != undefined) describe(p, p.docs);`: an object
and its field. -/
def pObjectAndField : Function :=
  plain [Act.make 0 person, Act.make 2 docs, Act.store 0 1 2, Act.field 3 0 1,
    .test 3 .skip (.call 11 [0, 3] 5), Act.drop 0 person]

/-- `same(doc, doc)`: one whole value for two parameters that are read. -/
def pRootTwice : Function :=
  plain [make 1 false, .call 3 [1, 1] 3, free 1]

/-- `function swallow(doc: Read<Doc>, all: Own<Doc[]>)`: frees the list and then reads the
item. For the callee the two are two values. -/
def fSwallow : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩, ⟨.own, docs, false, [], false⟩]
             gives := .nothing }
    body := .all [drop 1, read 0], out := 2 }

/-- `swallow(items[0], items)`: what is read lies inside what is taken. -/
def pItemAndListTaken : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 11 [2, 0] 3]

/-- `function trim(doc: Read<Doc>, all: Doc[])`: takes an item out of the list it was lent,
frees it and reads the first parameter. -/
def fTrim : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩, ⟨.lent, docs, false, [], false⟩]
             gives := .nothing }
    body := .all [Act.take 2 1 0, free 2, read 0], out := 3 }

/-- `trim(items[0], items)`: what is read lies inside what is lent for a change. -/
def pItemAndListLent : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 11 [2, 0] 3, drop 0]

/-- `function hide(a: Read<Doc>, b: Read<Doc>) { free(a); b.x; }`: a callee may not free
what it was passed to read, whether its parameters are one block or two. -/
def fHide : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩, ⟨.read, .leaf, false, [], false⟩]
             gives := .nothing }
    body := .all [free 0, read 1], out := 2 }

example : fDescribe.passes (Program.of (parts ++ [fDescribe, pObjectAndField])).sigs =
    true := by native_decide
example : pObjectAndField.passes (Program.of (parts ++ [fDescribe, pObjectAndField])).sigs =
    true := by native_decide
example : breaksProgram (parts ++ [fDescribe, pObjectAndField]) 12 = false := by native_decide
example : judged pRootTwice = true := by native_decide
example : broken pRootTwice = false := by native_decide
example : fSwallow.passes (Program.of (parts ++ [fSwallow, pItemAndListTaken])).sigs =
    true := by native_decide
example : pItemAndListTaken.passes (Program.of (parts ++ [fSwallow, pItemAndListTaken])).sigs =
    false := by native_decide
example : breaksProgram (parts ++ [fSwallow, pItemAndListTaken]) 12 = true := by native_decide
example : fTrim.passes (Program.of (parts ++ [fTrim, pItemAndListLent])).sigs =
    true := by native_decide
example : pItemAndListLent.passes (Program.of (parts ++ [fTrim, pItemAndListLent])).sigs =
    false := by native_decide
example : breaksProgram (parts ++ [fTrim, pItemAndListLent]) 12 = true := by native_decide
example : fHide.passes (Program.of (parts ++ [fHide])).sigs = false := by native_decide

end Tz.Ledger.Parts
