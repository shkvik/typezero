import Tz.Ledger.Helpers

/-!
What lives outside the values of a function: globals, values that last for the whole run,
variables that are cells of the stack, and the flags that say whether a variable still
holds its value. The model needs nothing new for them. Each is written with what it has,
and the claim for whole programs covers it.

- A global is a part of one block, the globals, that the function the program starts with
  makes and frees. A function that reads or changes a global is passed the globals: to
  read, or lent for a change. So the signature says which functions touch globals, and a
  look into a global dies at a call that may change it, as any look into a lent value does.
- A value that lasts is a part of a block the start code makes and lends to read. The
  start code ends with `stop`: the memory of the program goes back to the system, and
  nothing in the program frees a lasting value.
- A variable whose address is taken is a block with one part; its address is passed as any
  lent value is.
- A flag is a register that holds a number or nothing: `mark` sets it, `clear` clears it,
  the test for nothing reads it. The check walks every path, so on each path it knows the
  flag.
- A block has room for the parts its shape names. Touching a part past its end is a memory
  error, and so is freeing a value by a shape that names more parts than the block has.
-/

namespace Tz.Ledger.Examples

/-! Globals. -/

/-- The globals of a program: a list of blocks, and a block that may be nothing. -/
def world : Shape := .own docs (.own .leaf .leaf)

/-- `function remember(doc: Own<Doc>) { registry.push(doc); }` -/
def gRemember : Function :=
  { sig := { params := [⟨.lent, world, false, [], false⟩, ⟨.own, .leaf, false, [], false⟩], gives := .nothing }
    body := .all [Act.item 2 0 0, Act.push 2 0 1], out := 3 }

/-- `function report() { count(registry); }` -/
def gReport : Function :=
  { sig := { params := [⟨.read, world, false, [], false⟩], gives := .nothing }
    body := .all [Act.item 2 0 0, Act.readAll 2 0], out := 3 }

/-- `function forget() { registry.pop(); }` -/
def gForget : Function :=
  { sig := { params := [⟨.lent, world, false, [], false⟩], gives := .nothing }
    body := .all [Act.item 2 0 0, Act.field 4 2 0,
      .test 4 .skip (.all [Act.take 3 2 0, Act.drop 3 .leaf])]
    out := 5 }

/-- The function the program starts with: it makes the globals, runs, and frees them.
`remember(new Doc()); report(); const first = registry[0]; first.name; forget();` -/
def gMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 world, Act.make 1 docs, Act.store 0 0 1, Act.make 2 .leaf,
      .call 0 [0, 2] 9, .call 1 [0] 9, Act.item 3 0 0, Act.item 4 3 0, Act.read 4,
      .call 2 [0] 9, Act.drop 0 world]
    out := 9 }

/-- `const first = registry[0]; forget(); first.name;`: a look into a global is used after
a call that changes the global. -/
def gLookAcrossForget : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 world, Act.make 1 docs, Act.store 0 0 1, Act.make 2 .leaf,
      .call 0 [0, 2] 9, Act.item 3 0 0, Act.item 4 3 0, .call 2 [0] 9, Act.read 4,
      Act.drop 0 world]
    out := 9 }

/-- `const first = registry[0]; report(); first.name;`: a call that only reads the globals
keeps the look. -/
def gLookAcrossReport : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 world, Act.make 1 docs, Act.store 0 0 1, Act.make 2 .leaf,
      .call 0 [0, 2] 9, Act.item 3 0 0, Act.item 4 3 0, .call 1 [0] 9, Act.read 4,
      Act.drop 0 world]
    out := 9 }

def globals : List Function := [gRemember, gReport, gForget]

example : Program.allPass (globals ++ [gMain]) = true := by native_decide
example : breaksProgram (globals ++ [gMain]) 3 = false := by native_decide
example : gLookAcrossForget.passes (Program.of globals).sigs = false := by native_decide
example : breaksProgram (globals ++ [gLookAcrossForget]) 3 = true := by native_decide
example : gLookAcrossReport.passes (Program.of globals).sigs = true := by native_decide
example : breaksProgram (globals ++ [gLookAcrossReport]) 3 = false := by native_decide

/-! Values that last. -/

/-- The program itself: it is lent the lasting values to read. It keeps a look at one of
them across a call that is passed them too. -/
def lProgram : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := .all [Act.item 1 0 0, Act.read 1, .call 0 [0] 9, Act.read 1], out := 9 }

/-- A function that reads the lasting values. -/
def lReader : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := Act.readAll 0 0, out := 9 }

/-- The start code: it makes the lasting values, runs the program, and the run ends. -/
def lStart : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 docs, Act.make 1 .leaf, Act.push 0 0 1, .call 1 [0] 9, .stop]
    out := 9 }

/-- A program that frees a lasting value it was lent to read. -/
def lFrees : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .nothing }
    body := Act.drop 0 docs, out := 9 }

example : Program.allPass [lReader, lProgram, lStart] = true := by native_decide
example : breaksProgram [lReader, lProgram, lStart] 2 = false := by native_decide
example : lFrees.passes (Program.of [lReader, lProgram, lStart]).sigs = false := by
  native_decide

/-! Variables that are cells of the stack, and flags. -/

/-- A variable that holds a block of its own, kept in memory: its address can be passed. -/
def cell : Shape := .own .leaf .leaf

/-- `function produce(out: Doc)`: writes a new block into the variable it was passed the
address of, and frees what the variable held. -/
def sProduce : Function :=
  { sig := { params := [⟨.lent, cell, false, [], false⟩], gives := .nothing }
    body := .all [Act.make 1 .leaf, Act.field 2 0 0,
      .test 2 (Act.push 0 0 1)
        (.all [Act.take 3 0 0, Act.push 0 0 1, Act.drop 3 .leaf])]
    out := 4 }

/-- `let doc; produce(&doc); produce(&doc); doc.name;` and the variable is freed with
what it holds at the end of its block. -/
def sMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 cell, .call 0 [0] 9, .call 0 [0] 9, Act.field 1 0 0,
      .test 1 .skip (Act.read 1), Act.drop 0 cell]
    out := 9 }

/-- The same, but the variable is freed as a block without parts: what it holds is left. -/
def sLeaks : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 cell, .call 0 [0] 9, Act.drop 0 .leaf], out := 9 }

example : Program.allPass [sProduce, sMain] = true := by native_decide
example : breaksProgram [sProduce, sMain] 1 = false := by native_decide
example : sLeaks.passes (Program.of [sProduce]).sigs = false := by native_decide
example : breaksProgram [sProduce, sLeaks] 1 = true := by native_decide

/-- `if (c) consume(docs);` with a flag: the flag is set when the variable gets its value
and cleared when the value is given away; at the end the value is freed if the flag is
set. -/
def flagged : Code :=
  .all [Act.made 0, Act.mark 9, .either (.all [Act.drop 0 docs, Act.clear 9]) .skip,
    .test 9 .skip (Act.drop 0 docs)]

/-- The flag is not cleared when the value is given away: it is freed twice. -/
def flagForgotten : Code :=
  .all [Act.made 0, Act.mark 9, .either (Act.drop 0 docs) .skip,
    .test 9 .skip (Act.drop 0 docs)]

/-- The flag is cleared, but the value was not given away: nothing frees it. -/
def flagLies : Code :=
  .all [Act.made 0, Act.mark 9, .either (Act.clear 9) .skip, .test 9 .skip (Act.drop 0 docs)]

/-- A flag kept across the rounds of a loop: the value is given away in some round, and
no round gives it twice. -/
def flagInLoop : Code :=
  .all [Act.made 0, Act.mark 9,
    .loop (.test 9 .skip (.either (.all [Act.drop 0 docs, Act.clear 9]) .skip)),
    .test 9 .skip (Act.drop 0 docs)]

example : allows flagged = true := by decide
example : breaksWith true 0 flagged = false := by decide
example : breaksWith false 0 flagged = false := by decide
example : allows flagForgotten = false := by decide
example : breaksWith true 0 flagForgotten = true := by decide
example : allows flagLies = false := by decide
example : breaksWith true 0 flagLies = true := by decide
example : allows flagInLoop = true := by native_decide
example : breaksWith true 3 flagInLoop = false := by native_decide

/-! Sizes. -/

/-- An address is put into a part of a block that has no parts. -/
def pastTheEnd : List Act := [.make 0 .leaf, .make 1 .leaf, .push 0 0 1]

/-- A part past the end of a list is read. -/
def readPastTheEnd : List Act := [.make 0 docs, .readAll 0 1, .drop 0 docs]

/-- A block without parts is freed by the shape of a list. -/
def freedTooWide : List Act := [.make 0 .leaf, .drop 0 docs]

example : accepts pastTheEnd = false := by decide
example : breaks pastTheEnd = true := by decide
example : accepts readPastTheEnd = false := by decide
example : breaks readPastTheEnd = true := by decide
example : accepts freedTooWide = false := by decide
example : breaks freedTooWide = true := by decide

end Tz.Ledger.Examples
