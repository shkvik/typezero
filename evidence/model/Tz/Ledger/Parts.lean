import Tz.Ledger.Nested

/-!
A block inside a value as an argument: `size(items[0])`. The callee reads the item; the
list and every look into it are after the call what they were before it. The check refuses
to give such a block away, and what it refuses for a reason really breaks on the machine.
-/

namespace Tz.Ledger.Parts

open Tz.Ledger.Examples

/-- `function size(doc: Read<Doc>)` -/
def fSize : Function :=
  { sig := { params := [⟨.read, .leaf, false, []⟩], gives := .nothing }, body := read 0, out := 1 }

/-- `function eat(doc: Own<Doc>)` -/
def fEat : Function :=
  { sig := { params := [⟨.own, .leaf, false, []⟩], gives := .nothing }, body := free 0, out := 1 }

/-- `function poke(doc: Doc)`: the item is lent for a change. -/
def fPoke : Function :=
  { sig := { params := [⟨.lent, .leaf, false, []⟩], gives := .nothing }, body := read 0, out := 1 }

/-- `function same(a: Read<Doc>, b: Read<Doc>)` -/
def fSame : Function :=
  { sig := { params := [⟨.read, .leaf, false, []⟩, ⟨.read, .leaf, false, []⟩], gives := .nothing }
    body := .all [read 0, read 1], out := 2 }

/-- `function count(items: Read<Doc[]>)` -/
def fTotal : Function :=
  { sig := { params := [⟨.read, docs, false, []⟩], gives := .nothing }, body := readAll 0, out := 1 }

/-- `function first(items: Read<Doc[]>): Read<Doc>`: a look at an item of the parameter. -/
def fFirst : Function :=
  { sig := { params := [⟨.read, docs, false, []⟩], gives := .item 0 .leaf }
    body := item 1 0, out := 1 }

/-- `function self(doc: Read<Doc>): Read<Doc>`: the very value of the parameter. -/
def fSelf : Function :=
  { sig := { params := [⟨.read, .leaf, false, []⟩], gives := .look 0 }, body := copy 1 0, out := 1 }

/-- `function measure(doc: Read<Doc>, all: Read<Doc[]>)` -/
def fMeasure : Function :=
  { sig := { params := [⟨.read, .leaf, false, []⟩, ⟨.read, docs, false, []⟩], gives := .nothing }
    body := .all [read 0, readAll 1], out := 2 }

/-- `function each(items: Read<Doc[]>) { size(items[0]); }`: an item of a list the function
may only read is passed on to be read. -/
def fEach : Function :=
  { sig := { params := [⟨.read, docs, false, []⟩], gives := .nothing }
    body := .all [item 1 0, .call 0 [1] 2, read 1], out := 2 }

def parts : List Function :=
  [fSize, fEat, fPoke, fSame, fTotal, fFirst, fSelf, fMeasure, fEach]

/-- A function without parameters and without a result. -/
def plain (acts : List Code) : Function :=
  { sig := { params := [], gives := .nothing }, body := .all acts, out := 9 }

def judged (function : Function) : Bool :=
  function.passes (Program.of (parts ++ [function])).sigs

def broken (function : Function) : Bool :=
  breaksProgram (parts ++ [function]) 9

example : Program.allPass parts = true := by native_decide

/-- `const item = items[0]; size(item); item.x; count(items);` -/
def pItem : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 0 [2] 3, read 2, .call 4 [0] 3,
    drop 0]

/-- `eat(items[0])`: an item is given away while its list holds it. -/
def pItemGiven : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 1 [2] 3, drop 0]

/-- `poke(items[0])`: an item is lent for a change. The model does not have it yet. -/
def pItemLent : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 2 [2] 3, drop 0]

/-- `same(item, item)`: one block for two parameters. The model does not have it. -/
def pItemTwice : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, .call 3 [2, 2] 3, drop 0]

/-- `same(items[0], items[1])`: two items of one list. The model does not have it. -/
def pTwoItems : Function :=
  plain [make 0 true, make 1 false, push 0 1, item 2 0, item 4 0, .call 3 [2, 4] 3, drop 0]

/-- `same(a[0], b[0])`: items of two lists. -/
def pTwoLists : Function :=
  plain [make 0 true, make 1 false, push 0 1, make 5 true, make 6 false, push 5 6, item 2 0,
    item 4 5, .call 3 [2, 4] 3, read 2, read 4, drop 0, drop 5]

/-- `measure(items[0], items)`: an item and its list. The model does not have it. -/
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
example : judged pItemLent = false := by native_decide
example : broken pItemLent = false := by native_decide
example : judged pItemTwice = false := by native_decide
example : broken pItemTwice = false := by native_decide
example : judged pTwoItems = false := by native_decide
example : broken pTwoItems = false := by native_decide
example : judged pTwoLists = true := by native_decide
example : broken pTwoLists = false := by native_decide
example : judged pItemAndList = false := by native_decide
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

end Tz.Ledger.Parts
