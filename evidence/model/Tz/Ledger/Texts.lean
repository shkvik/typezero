import Tz.Ledger.Blocks

/-!
Texts. A text that lies in the heap is a block without parts, and it has one owner: a
variable, a field or an item of a list. A constant that reads a field and a piece cut out of
a text are looks at the same block. So the acts of the machine say all a text does, and the
claims proved for blocks hold for texts. The functions below are the ways a program with
texts goes wrong, each next to the way the compiler mends it with a copy.

A short text and a text written in the program are not in the heap: nothing is touched
through them and nothing is freed. They are told as blocks all the same, each made where
its value appears. That asks more of the program than its run does: a value that is not in
memory cannot be freed twice and cannot be read after it is freed, so a run of the program
makes no error the run of the machine with a block for every text does not make. A text is
told as nothing only in a register or in a field, where a read of nothing goes on as the
program does; an item of a list is always told as a block, since the machine has no cell
for nothing in a list and its read of an item would not be the read of the program.
-/

namespace Tz.Ledger.Examples

/-- A text in the heap. -/
def text : Shape := .leaf

/-- An object with one field that holds a text: `class Doc { title: string }`. -/
def page : Shape := .own text .leaf

/-- `string[]` -/
def names : Shape := .list text

/-- `new Doc(label())` in the register `r`; `t` is a register for the text on its way. -/
def paged (r t : Nat) : List Act := [.make r page, .make t text, .store r 0 t, .clear t]

/-- `doc.title = label()`: the new text is made, the old one is taken out of the field,
the new one is put, the old one is freed. `t` and `u` are registers for the two texts. -/
def retitled (a t u : Nat) : List Act :=
  [.make t text, .take u a 0, .bare a 0, .push a 0 t, .dropIf u text, .clear t, .clear u]

/-! A look at a field, and the field is replaced. -/

/-- `const shown = doc.title; doc.title = label(); print(shown);` -/
def shownAfterRetitle : List Act :=
  paged 0 1 ++ [.item 2 0 0] ++ retitled 0 1 3 ++ [.read 2, .drop 0 page]

/-- The same with the copy the compiler puts where `shown` is declared. -/
def copiedBeforeRetitle : List Act :=
  paged 0 1 ++ [.item 2 0 0, .read 2, .make 4 text] ++ retitled 0 1 3 ++
    [.read 4, .drop 4 text, .drop 0 page]

/-- `const shown = doc.title; print(shown); doc.title = label();`: the look is read before
the change, no copy is needed. -/
def shownBeforeRetitle : List Act :=
  paged 0 1 ++ [.item 2 0 0, .read 2] ++ retitled 0 1 3 ++ [.drop 0 page]

example : accepts shownAfterRetitle = false := by decide
example : breaks shownAfterRetitle = true := by decide
example : accepts copiedBeforeRetitle = true := by decide
example : breaks copiedBeforeRetitle = false := by decide
example : accepts shownBeforeRetitle = true := by decide
example : breaks shownBeforeRetitle = false := by decide

/-! Two objects inside one value, and a look at a text of the first. -/

/-- `{ page: Doc, shelf: Doc }` -/
def desk : Shape := .own page (.own page .leaf)

/-- The object with both parts filled; the registers 1 and 2 are free after it. -/
def desked : List Act :=
  [.make 0 desk] ++ paged 1 2 ++ [.store 0 0 1] ++ paged 1 2 ++ [.store 0 1 1, .clear 1]

/-- `const shelf = desk.shelf; const shown = desk.page.title; shelf.title = label();
shelf.title = label(); print(shown);` The first change goes through a copy of the look at
the shelf: the look still goes into the second part after it, so the second change does not
touch what `shown` looks at either. -/
def shownBeside : List Act :=
  desked ++ [.item 4 0 0, .item 5 0 1, .item 6 4 0, .copy 7 5] ++ retitled 7 1 3 ++
    retitled 5 1 3 ++ [.read 6, .drop 0 desk]

/-- The same, but `shown` is the title of the shelf itself. -/
def shownWithin : List Act :=
  desked ++ [.item 5 0 1, .item 6 5 0, .copy 7 5] ++ retitled 7 1 3 ++ retitled 5 1 3 ++
    [.read 6, .drop 0 desk]

/-- A field that was filled holds something: it is read with no test. -/
def filledRead : List Act := paged 0 1 ++ [.field 2 0 0, .read 2, .drop 0 page]

example : accepts shownBeside = true := by decide
example : breaks shownBeside = false := by decide
example : accepts shownWithin = false := by decide
example : breaks shownWithin = true := by decide
example : accepts filledRead = true := by decide
example : breaks filledRead = false := by decide

/-! A piece of a text, and the text grows. `text += more` may move the text: the old block
is given up, a new one comes back. -/

/-- `const part = line.slice(4, 20); line += more; print(part);` -/
def pieceAfterGrow : List Act :=
  [.make 0 text, .copy 1 0, .drop 0 text, .make 0 text, .read 1, .drop 0 text]

/-- `const part = line.slice(4, 20); print(part); line += more;` -/
def pieceBeforeGrow : List Act :=
  [.make 0 text, .copy 1 0, .read 1, .drop 0 text, .make 0 text, .drop 0 text]

/-- The piece is copied where it is cut out, as the compiler does when the text is changed
while the piece is still read. -/
def pieceCopied : List Act :=
  [.make 0 text, .read 0, .make 1 text, .drop 0 text, .make 0 text, .read 1, .drop 1 text,
    .drop 0 text]

example : accepts pieceAfterGrow = false := by decide
example : breaks pieceAfterGrow = true := by decide
example : accepts pieceBeforeGrow = true := by decide
example : breaks pieceBeforeGrow = false := by decide
example : accepts pieceCopied = true := by decide
example : breaks pieceCopied = false := by decide

/-! A text goes where an owner is wanted. -/

/-- `names.push(doc.title)` with no copy: the list and the object both free the text. -/
def fieldPushed : List Act :=
  paged 0 1 ++ [.make 2 names, .item 3 0 0, .push 2 0 3, .drop 2 names, .drop 0 page]

/-- The same with the copy: the text stays in the field. -/
def fieldCopiedPushed : List Act :=
  paged 0 1 ++
    [.make 2 names, .item 3 0 0, .read 3, .make 4 text, .push 2 0 4, .clear 4, .drop 2 names,
      .drop 0 page]

/-- `const title = label(); names.push(title);`: the last use moves the text, no copy. -/
def lastUsePushed : List Act :=
  [.make 2 names, .make 1 text, .push 2 0 1, .clear 1, .drop 2 names]

/-- `const title = label(); names.push(title); names.push(title);` with no copy. -/
def pushedTwiceText : List Act :=
  [.make 2 names, .make 1 text, .push 2 0 1, .push 2 0 1, .drop 2 names]

/-- A copy that nothing frees. -/
def copyLeaked : List Act :=
  paged 0 1 ++ [.item 2 0 0, .read 2, .make 3 text, .read 3, .drop 0 page]

example : accepts fieldPushed = false := by decide
example : breaks fieldPushed = true := by decide
example : accepts fieldCopiedPushed = true := by decide
example : breaks fieldCopiedPushed = false := by decide
example : accepts lastUsePushed = true := by decide
example : breaks lastUsePushed = false := by decide
example : accepts pushedTwiceText = false := by decide
example : breaks pushedTwiceText = true := by decide
example : accepts copyLeaked = false := by decide
example : breaks copyLeaked = true := by decide

/-! A text that is not in the heap. -/

/-- `names.push("ab"); print("ab");`: a block for each place the text is written at; the
one that is only read is freed after the read. -/
def writtenTexts : List Act :=
  [.make 2 names, .make 1 text, .push 2 0 1, .clear 1, .make 1 text, .read 1, .drop 1 text,
    .drop 2 names]

/-- `const word = "ab"; print(word);` told as nothing: the read tests for nothing, and the
end of the scope frees what is there. -/
def shortText : List Act := [.clear 0, .peek 0, .dropIf 0 text]

/-- `doc.title = "ab"; print(doc.title);`: the field holds no block after it, and the read
of the field tests for nothing. -/
def shortStored : List Act :=
  paged 0 1 ++ [.take 1 0 0, .bare 0 0, .dropIf 1 text, .field 2 0 0, .peek 2, .drop 0 page]

example : accepts writtenTexts = true := by decide
example : breaks writtenTexts = false := by decide
example : accepts shortText = true := by decide
example : breaks shortText = false := by decide
example : accepts shortStored = true := by decide
example : breaks shortStored = false := by decide

/-! A variable that owns its text on one way and looks at a text of another on the other
way. The compiler keeps a flag beside it and frees the text when the flag is set. -/

/-- The acts one after another, as a piece of code. -/
def told (acts : List Act) : Code := .all (acts.map .act)

/-- `const title = isNew ? label() : doc.title; print(title);` -/
def ownOrLook : Code :=
  .all [told (paged 0 1),
    .either (.all [Act.make 2 text, Act.mark 3]) (.all [Act.item 2 0 0, Act.clear 3]),
    Act.read 2, .test 3 .skip (Act.drop 2 text), Act.drop 0 page]

/-- The same with the text freed whatever the flag says. -/
def ownOrLookFreed : Code :=
  .all [told (paged 0 1),
    .either (.all [Act.make 2 text, Act.mark 3]) (.all [Act.item 2 0 0, Act.clear 3]),
    Act.read 2, Act.drop 2 text, Act.drop 0 page]

example : allows ownOrLook = true := by decide
example : breaksWith true 0 ownOrLook = false := by decide
example : breaksWith false 0 ownOrLook = false := by decide
example : allows ownOrLookFreed = false := by decide
example : breaksWith false 0 ownOrLookFreed = true := by decide

/-- `const title = isNew ? label() : doc.title; names.push(title);`: the text moves into
the list when the variable owns it, and is copied when it only looks. -/
def ownOrLookKept : Code :=
  .all [told (paged 0 1), Act.make 4 names,
    .either (.all [Act.make 2 text, Act.mark 3]) (.all [Act.item 2 0 0, Act.clear 3]),
    .test 3 (.all [Act.read 2, Act.make 5 text, Act.push 4 0 5]) (Act.push 4 0 2),
    Act.drop 4 names, Act.drop 0 page]

/-- The same with the text put into the list whatever the flag says. -/
def ownOrLookPushed : Code :=
  .all [told (paged 0 1), Act.make 4 names,
    .either (.all [Act.make 2 text, Act.mark 3]) (.all [Act.item 2 0 0, Act.clear 3]),
    Act.push 4 0 2, Act.drop 4 names, Act.drop 0 page]

example : allows ownOrLookKept = true := by decide
example : breaksWith true 0 ownOrLookKept = false := by decide
example : breaksWith false 0 ownOrLookKept = false := by decide
example : allows ownOrLookPushed = false := by decide
example : breaksWith false 0 ownOrLookPushed = true := by decide

/-! A field that may hold no text: `class Doc { note: string | undefined }`. -/

/-- `if (doc.note != undefined) { print(doc.note); }` -/
def noteTested : Code :=
  .all [Act.make 0 page, Act.field 2 0 0, .test 2 .skip (Act.read 2), Act.drop 0 page]

/-- `print(doc.note)` with no test. -/
def noteUntested : Code :=
  .all [Act.make 0 page, Act.field 2 0 0, Act.read 2, Act.drop 0 page]

example : allows noteTested = true := by decide
example : breaksWith true 0 noteTested = false := by decide
example : allows noteUntested = false := by decide
example : breaksWith true 0 noteUntested = true := by decide

/-! Whole programs: the functions of the library that work on texts are called by their
signatures, as every function is. -/

/-- `class History { docs: Doc[] }`, told as the list alone. -/
def history : Shape := .list page

/-- `function label(): string` -/
def tLabel : Function :=
  { sig := { params := [], gives := .fresh text [] }, body := Act.make 0 text, out := 0 }

/-- `function print(line: Read<string>)` -/
def tPrint : Function :=
  { sig := { params := [⟨.read, text, false, [], false⟩], gives := .nothing }
    body := Act.read 0, out := 1 }

/-- The copy of a text: the text is read, a new one comes back. -/
def tCopied : Function :=
  { sig := { params := [⟨.read, text, false, [], false⟩], gives := .fresh text [] }
    body := .all [Act.read 0, Act.make 1 text], out := 1 }

/-- `line.slice(4, 20)`: a look into the text it was cut out of. -/
def tSliced : Function :=
  { sig := { params := [⟨.read, text, false, [], false⟩], gives := .look 0 }
    body := Act.read 0, out := 0 }

/-- `line += more`: the first text is given up, the second is read, a new one comes
back. -/
def tAppended : Function :=
  { sig :=
      { params := [⟨.own, text, false, [], false⟩, ⟨.read, text, false, [], false⟩]
        gives := .fresh text [] }
    body := .all [Act.read 0, Act.read 1, Act.make 2 text, Act.drop 0 text], out := 2 }

/-- `function opened(): History`, with one document in it. -/
def tOpened : Function :=
  { sig := { params := [], gives := .fresh history [] }
    body := told ([.make 0 history] ++ paged 1 2 ++ [.push 0 0 1, .clear 1]), out := 0 }

/-- `current(): Read<Doc>` of the history: a look at a document in it. -/
def tCurrent : Function :=
  { sig := { params := [⟨.read, history, false, [], false⟩], gives := .item [0] page }
    body := Act.item 1 0 0, out := 1 }

/-- `renamed(title: Read<string>)` of the history: the document is thrown away, the title
is read, a new document is put. -/
def tRenamed : Function :=
  { sig :=
      { params := [⟨.lent, history, false, [], false⟩, ⟨.read, text, false, [], false⟩]
        gives := .nothing }
    body := told ([.take 2 0 0, .drop 2 page, .clear 2, .read 1] ++ paged 3 4 ++
      [.push 0 0 3, .clear 3])
    out := 5 }

/-- `undo()` of the history: the document is thrown away. -/
def tUndo : Function :=
  { sig := { params := [⟨.lent, history, false, [], false⟩], gives := .nothing }
    body := told [.take 1 0 0, .drop 1 page, .clear 1], out := 2 }

def texts : List Function :=
  [tLabel, tPrint, tCopied, tSliced, tAppended, tOpened, tCurrent, tRenamed, tUndo]

example : Program.allPass texts = true := by native_decide

/-- `history.renamed(history.current().title)`: the text is read by the function that
frees its owner. -/
def tRenamedByLook : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 5 [] 0, .call 6 [0] 1, Act.item 2 1 0, .call 7 [0, 2] 3,
      Act.drop 0 history]
    out := 3 }

/-- The same with the copy of the text made before the call and freed after it. -/
def tRenamedByCopy : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 5 [] 0, .call 6 [0] 1, Act.item 2 1 0, .call 2 [2] 4,
      .call 7 [0, 4] 3, Act.drop 4 text, Act.drop 0 history]
    out := 3 }

/-- `print(history.current().title, history.undo())`: the text is read, the history is
changed, and then the text is printed. -/
def tPrintedAfterUndo : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 5 [] 0, .call 6 [0] 1, Act.item 2 1 0, .call 8 [0] 3, .call 1 [2] 3,
      Act.drop 0 history]
    out := 3 }

/-- The same with the copy of the text made where it is read. -/
def tCopiedBeforeUndo : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 5 [] 0, .call 6 [0] 1, Act.item 2 1 0, .call 2 [2] 4, .call 8 [0] 3,
      .call 1 [4] 3, Act.drop 4 text, Act.drop 0 history]
    out := 3 }

example : tRenamedByLook.passes (Program.of texts).sigs = false := by native_decide
example : breaksProgram (texts ++ [tRenamedByLook]) 9 = true := by native_decide
example : tRenamedByCopy.passes (Program.of texts).sigs = true := by native_decide
example : breaksProgram (texts ++ [tRenamedByCopy]) 9 = false := by native_decide
example : tPrintedAfterUndo.passes (Program.of texts).sigs = false := by native_decide
example : breaksProgram (texts ++ [tPrintedAfterUndo]) 9 = true := by native_decide
example : tCopiedBeforeUndo.passes (Program.of texts).sigs = true := by native_decide
example : breaksProgram (texts ++ [tCopiedBeforeUndo]) 9 = false := by native_decide

/-- `let line = label(); const part = line.slice(4, 20); line += label(); print(part);` -/
def tPieceAfterGrow : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 3 [0] 1, .call 0 [] 2, .call 4 [0, 2] 0,
      Act.drop 2 text, .call 1 [1] 3, Act.drop 0 text]
    out := 3 }

/-- `let line = label(); const part = line.slice(4, 20); print(part); line += label();` -/
def tPieceBeforeGrow : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 3 [0] 1, .call 1 [1] 3, .call 0 [] 2,
      .call 4 [0, 2] 0, Act.drop 2 text, Act.drop 0 text]
    out := 3 }

/-- `let line = label(); while (more()) { line += label(); } print(line);` -/
def tGrownInLoop : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0,
      .loop (.all [.call 0 [] 2, .call 4 [0, 2] 0, Act.drop 2 text, Act.clear 2]),
      .call 1 [0] 3, Act.drop 0 text]
    out := 3 }

/-- `line += line` with no copy: the text that is given up is the text that is read. The
check refuses it, as it refuses any look into what the same call takes. -/
def tGrownByItself : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 4 [0, 0] 0, Act.drop 0 text], out := 3 }

example : tPieceAfterGrow.passes (Program.of texts).sigs = false := by native_decide
example : breaksProgram (texts ++ [tPieceAfterGrow]) 9 = true := by native_decide
example : tPieceBeforeGrow.passes (Program.of texts).sigs = true := by native_decide
example : breaksProgram (texts ++ [tPieceBeforeGrow]) 9 = false := by native_decide
example : tGrownInLoop.passes (Program.of texts).sigs = true := by native_decide
example : breaksProgram (texts ++ [tGrownInLoop]) 9 = false := by native_decide
example : tGrownByItself.passes (Program.of texts).sigs = false := by native_decide

/-! A function that keeps a text it was only lent to read. -/

/-- `titled(doc: Doc, title: Read<string>) { doc.title = title; }` with the copy. -/
def tTitled : Function :=
  { sig :=
      { params := [⟨.lent, page, false, [], false⟩, ⟨.read, text, false, [], false⟩]
        gives := .nothing }
    body := told [.read 1, .make 2 text, .take 3 0 0, .bare 0 0, .push 0 0 2, .dropIf 3 text]
    out := 4 }

/-- The same with no copy: the field owns a text that belongs to the caller. -/
def tTitledByLook : Function :=
  { sig :=
      { params := [⟨.lent, page, false, [], false⟩, ⟨.read, text, false, [], false⟩]
        gives := .nothing }
    body := told [.take 3 0 0, .bare 0 0, .push 0 0 1, .dropIf 3 text]
    out := 4 }

/-- `const doc = new Doc(label()); const title = label(); titled(doc, title);` -/
def tTitledMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [told (paged 0 1), .call 0 [] 2, .call 9 [0, 2] 3, Act.drop 2 text,
      Act.drop 0 page]
    out := 3 }

example : tTitled.passes (Program.of texts).sigs = true := by native_decide
example : breaksProgram (texts ++ [tTitled, tTitledMain]) 10 = false := by native_decide
example : tTitledByLook.passes (Program.of texts).sigs = false := by native_decide
example : breaksProgram (texts ++ [tTitledByLook, tTitledMain]) 10 = true := by native_decide

/-! A function that takes a text, a function that gives back a look at a text, and a call
through an address. -/

/-- `kept(names: string[], title: Own<string>) { names.push(title); }` -/
def tKept : Function :=
  { sig :=
      { params := [⟨.lent, names, false, [], false⟩, ⟨.own, text, false, [], false⟩]
        gives := .nothing }
    body := Act.push 0 0 1, out := 2 }

/-- `titleOf(doc: Read<Doc>): Read<string> { return doc.title; }` -/
def tTitleOf : Function :=
  { sig := { params := [⟨.read, page, false, [], false⟩], gives := .item [0] text }
    body := Act.item 1 0 0, out := 1 }

def keepers : List Function := texts ++ [tKept, tTitleOf]

/-- `const names = []; const title = label(); kept(names, title); print(names[0]);` -/
def tKeptMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 names, .call 0 [] 1, .call 9 [0, 1] 3, Act.clear 1,
      Act.item 2 0 0, .call 1 [2] 3, Act.drop 0 names]
    out := 3 }

/-- `kept(names, title); print(title);`: the text is read after it was given away. The
check refuses it; the machine does not break, since the list keeps the text alive. Here
the check asks more than memory does. -/
def tKeptThenRead : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 names, .call 0 [] 1, .call 9 [0, 1] 3, .call 1 [1] 3,
      Act.drop 0 names]
    out := 3 }

/-- The text is given away, and the end of the scope frees it once more. -/
def tKeptThenFreed : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 names, .call 0 [] 1, .call 9 [0, 1] 3, Act.drop 1 text,
      Act.drop 0 names]
    out := 3 }

/-- `kept(names, titleOf(doc))` with no copy: the list and the document own one text. -/
def tKeptLook : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [told (paged 4 5), Act.make 0 names, .call 10 [4] 1, .call 9 [0, 1] 3,
      Act.drop 0 names, Act.drop 4 page]
    out := 3 }

/-- The same with the copy. -/
def tKeptCopy : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [told (paged 4 5), Act.make 0 names, .call 10 [4] 1, .call 2 [1] 2,
      .call 9 [0, 2] 3, Act.clear 2, Act.drop 0 names, Act.drop 4 page]
    out := 3 }

/-- `const change = () => history.undo(); print(history.current().title, change());`: the
change is a call through an address. -/
def tPrintedAfterChange : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 5 [] 0, .call 6 [0] 1, Act.item 2 1 0, .callAny [8] [0] 3,
      .call 1 [2] 3, Act.drop 0 history]
    out := 3 }

example : Program.allPass (keepers ++ [tKeptMain]) = true := by native_decide
example : breaksProgram (keepers ++ [tKeptMain]) 11 = false := by native_decide
example : tKeptThenRead.passes (Program.of keepers).sigs = false := by native_decide
example : breaksProgram (keepers ++ [tKeptThenRead]) 11 = false := by native_decide
example : tKeptThenFreed.passes (Program.of keepers).sigs = false := by native_decide
example : breaksProgram (keepers ++ [tKeptThenFreed]) 11 = true := by native_decide
example : tKeptLook.passes (Program.of keepers).sigs = false := by native_decide
example : breaksProgram (keepers ++ [tKeptLook]) 11 = true := by native_decide
example : tKeptCopy.passes (Program.of keepers).sigs = true := by native_decide
example : breaksProgram (keepers ++ [tKeptCopy]) 11 = false := by native_decide
example : tPrintedAfterChange.passes (Program.of keepers).sigs = false := by native_decide
example : breaksProgram (keepers ++ [tPrintedAfterChange]) 11 = true := by native_decide

end Tz.Ledger.Examples
