import Tz.Ledger.World

/-!
How a `Shared` is told to the ledger: with what the ledger has.

The ledger knows no counts and no classes. A `Shared<T>` is told to it in two parts:

- A holder of the `Shared` is a block without parts with one owner, as a holder of any
  value with a count is (`Told`, `Whole`): one more holder is a read and a new block, a
  holder that lets go is a block that is freed.
- What the holders hold in common, the `T` itself, is an item of a list that the function
  the program starts with makes and frees: the pool of the class. There is one pool for a
  class, as there is one block of globals (`World`). A function that looks into a `Shared`
  of the class is passed the pool to read; a function that changes one, makes one, or lets
  go of a holder of one is passed the pool lent for a change.

So the rule of the class comes from the rule for globals: a look into a pool dies at a
call that is lent the pool. While a function looks into one `Shared` of a class, it calls
nothing that changes a `Shared` of that class, makes one or lets one go.

The count is luck here. When a holder lets go, the real program frees the `T` if that was
the last holder. The ledger is told that the call may take an item out of the pool and
free it, or may not. A program the ledger lets pass is safe whichever way that goes, so it
is safe the way the count says: `Pools` proves that a run of the program that frees by its
counts is one of the runs the ledger has judged. That the count is right is `Shares` and
`Frames`; that
nothing is left when the classes have levels is `shared_is_empty`: the pool is freed with
all it holds at the end, so the ledger cannot tell a `Shared` that was never let go.
-/

namespace Tz.Ledger.Examples

/-- What is shared: the content of a `Shared<Note[]>`, a list of notes. -/
def notes : Shape := .list .leaf

/-- The pool of the class: the contents of all its `Shared`. -/
def pool : Shape := .list notes

/-- A value that is passed to be read. -/
def seen (shape : Shape) : Param := ⟨.read, shape, false, [], false⟩

/-- A value that is lent for a change. -/
def lent (shape : Shape) : Param := ⟨.lent, shape, false, [], false⟩

/-- A value that is given. -/
def given (shape : Shape) : Param := ⟨.own, shape, false, [], false⟩

/-- `new Shared<Note[]>()`: a new content goes into the pool, and a holder is given back. -/
def cFresh : Function :=
  { sig := { params := [lent pool], gives := .fresh .leaf [] }
    body := .all [Act.make 1 notes, Act.push 0 0 1, Act.make 2 .leaf], out := 2 }

/-- One more holder. -/
def cRetain : Function :=
  { sig := { params := [seen .leaf], gives := .fresh .leaf [] }
    body := .all [Act.read 0, Act.make 1 .leaf], out := 1 }

/-- A holder lets go: its block is freed, and the content is freed if this was the last
holder. The ledger does not know whether it was. -/
def cRelease : Function :=
  { sig := { params := [lent pool, given .leaf], gives := .nothing }
    body := .all [Act.drop 1 .leaf, .either (.all [Act.take 2 0 0, Act.drop 2 notes]) .skip]
    out := 3 }

/-- `shared.push(note)`: the content is changed. -/
def cAdd : Function :=
  { sig := { params := [lent pool, seen .leaf,
      given .leaf], gives := .nothing }
    body := .all [Act.read 1, Act.item 3 0 0, Act.push 3 0 2], out := 4 }

/-- `shared[0]`: a look at an item of the content. -/
def cFirst : Function :=
  { sig := { params := [seen pool, seen .leaf], gives := .item [0] .leaf }
    body := .all [Act.read 1, Act.item 2 0 0, Act.item 3 2 0], out := 3 }

/-- `shared.length`: the content is read. -/
def cCount : Function :=
  { sig := { params := [seen pool, seen .leaf], gives := .nothing }
    body := .all [Act.read 1, Act.item 2 0 0, Act.readAll 2 0], out := 3 }

/-- `shared.pop()`: an item is taken out of the content and freed. -/
def cPop : Function :=
  { sig := { params := [lent pool, seen .leaf], gives := .nothing }
    body := .all [Act.read 1, Act.item 2 0 0, Act.field 4 2 0,
      .test 4 .skip (.all [Act.take 3 2 0, Act.drop 3 .leaf])]
    out := 5 }

def commons : List Function := [cFresh, cRetain, cRelease, cAdd, cFirst, cCount, cPop]

/-- `const red = new Shared(); const blue = red; blue.push(note); const first = red[0];
count(blue); first.text;` and both holders let go. -/
def cMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 pool, .call 0 [0] 1, .call 1 [1] 2, Act.make 3 .leaf,
      .call 3 [0, 2, 3] 9, .call 4 [0, 1] 4, .call 5 [0, 2] 9, Act.read 4,
      .call 2 [0, 1] 9, .call 2 [0, 2] 9, Act.drop 0 pool]
    out := 9 }

/-- `const first = red[0]; blue.pop(); first.text;`: a look into one `Shared` is kept over
a change of another holder of the class. -/
def cLookAcrossPop : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 pool, .call 0 [0] 1, .call 1 [1] 2, Act.make 3 .leaf,
      .call 3 [0, 2, 3] 9, .call 4 [0, 1] 4, .call 6 [0, 2] 9, Act.read 4,
      .call 2 [0, 1] 9, .call 2 [0, 2] 9, Act.drop 0 pool]
    out := 9 }

/-- `const first = red[0];` and the only holder lets go while the look is needed. -/
def cLookAcrossRelease : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 pool, .call 0 [0] 1, Act.make 3 .leaf,
      .call 3 [0, 1, 3] 9, .call 4 [0, 1] 4, .call 2 [0, 1] 9, Act.read 4,
      Act.drop 0 pool]
    out := 9 }

/-- A holder is used after it let go. -/
def cUsedAfterRelease : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 pool, .call 0 [0] 1, .call 2 [0, 1] 9, .call 5 [0, 1] 9,
      Act.drop 0 pool]
    out := 9 }

/-- A holder never lets go. -/
def cNeverReleased : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 pool, .call 0 [0] 1, Act.drop 0 pool], out := 9 }

example : Program.allPass (commons ++ [cMain]) = true := by native_decide
example : breaksProgram (commons ++ [cMain]) 7 = false := by native_decide
example : cLookAcrossPop.passes (Program.of commons).sigs = false := by native_decide
example : breaksProgram (commons ++ [cLookAcrossPop]) 7 = true := by native_decide
example : cLookAcrossRelease.passes (Program.of commons).sigs = false := by native_decide
example : breaksProgram (commons ++ [cLookAcrossRelease]) 7 = true := by native_decide
example : cUsedAfterRelease.passes (Program.of commons).sigs = false := by native_decide
example : breaksProgram (commons ++ [cUsedAfterRelease]) 7 = true := by native_decide
example : cNeverReleased.passes (Program.of commons).sigs = false := by native_decide

end Tz.Ledger.Examples
