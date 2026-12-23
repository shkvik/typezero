import Tz.Ledger.Nested

/-!
The helpers of the library the compiler calls for arrays, objects and text, one by one.
Each is written as code of the model with the signature it has for the ledger, and each is
judged by the check as any function is. So a program that calls them is covered by the
claim for whole programs, and what a helper may do to memory is what its signature says.

The kinds are the kinds of the compiler (`CalleeKind`). Where a kind is one act of the
model, the act is named. How the body of a helper in the library is really written is not
read here: the bodies below say what the helper does to owners and looks, and no more.

- `ArrayMade`, `ObjectMade`: the act `make` with the shape of the value.
- `ArrayAppended`, `ArrayUnshifted`: the act `push` of a root into an owning part.
- `ArrayLentAppended`: the act `push` of a look into a looking part.
- `LastTaken`: `lastTaken` below; the act `take` after a test that there is an item.
- `Freed`: the act `drop` with the shape of a block without parts.
- `Drop`, `ObjectDrop`, `SealedDrop`: the act `drop` with the shape of the value; when the
  drop is found at run time, a call through an address over the drops of the shapes.
- `Retain`, `Release`: a new holder and a holder that lets go (`Counts`): `make` and `drop`
  of a block without parts. For a value that holds texts and other values with a count:
  `Insides`; how its holders are told as acts: `Told` for one function, `Whole` for a whole
  program (the helpers with roles there: one more holder, a holder of a part, a new value).
- `Lasting`: a value the start code makes and lends to read (`World`).
- `Thunk`: a call through an address. `Start`: the function the program starts with.
- `Signed`: a call by a signature. `Plain`, `Ignored`: a call that is passed no address.
-/

namespace Tz.Ledger.Examples

/-- `ArrayAppended`: `items.push(value)`. -/
def hAppended : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩, ⟨.own, .leaf, false, [], false⟩], gives := .nothing }
    body := Act.push 0 0 1, out := 2 }

/-- `ArrayTakenAppended`: `items.push(...more)`, where `more` is taken: its items move into
`items`, and what is left of it is freed. -/
def hTakenAppended : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩, ⟨.own, docs, false, [], false⟩], gives := .nothing }
    body := .all [.loop (.all [Act.field 3 1 0,
        .test 3 .skip (.all [Act.take 2 1 0, Act.push 0 0 2, Act.clear 3])]),
      Act.drop 1 docs]
    out := 4 }

/-- `ArrayLengthSet`, `ArraySpliced`, `ArrayKept`: some items are thrown away and freed. -/
def hShortened : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩], gives := .nothing }
    body := .loop (.all [Act.field 3 0 0,
      .test 3 .skip (.all [Act.take 2 0 0, Act.drop 2 .leaf, Act.clear 3])])
    out := 4 }

/-- `ArrayGrown`: room is made for more items; no owner and no look changes. -/
def hGrown : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩], gives := .nothing }, body := .skip, out := 4 }

/-- `ArrayLentSliced`: a list of looks at items of the list. -/
def hLentSliced : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .fresh views [0] }
    body := .all [Act.make 1 views, .loop (.all [Act.item 2 0 0, Act.push 1 0 2])], out := 1 }

/-- `Copy`: a new list with new items. -/
def hCopied : Function :=
  { sig := { params := [⟨.read, docs, false, [], false⟩], gives := .fresh docs [] }
    body := .all [Act.make 1 docs, .loop (.all [Act.make 2 .leaf, Act.push 1 0 2])], out := 1 }

/-- `Unique`: the value itself comes back, to the one owner. -/
def hUnique : Function :=
  { sig := { params := [⟨.own, docs, false, [], false⟩], gives := .fresh docs [] }, body := .skip, out := 0 }

/-- `LastTaken`: `items.pop()`. The last item becomes a value of the caller's own, or
nothing comes back when the list is empty. -/
def hLastTaken : Function :=
  { sig := { params := [⟨.lent, docs, false, [], false⟩], gives := .fresh .leaf [], orNothing := true }
    body := .all [Act.field 2 0 0, .test 2 (Act.clear 1) (Act.take 1 0 0)], out := 1 }

/-- `Freed`: a block without parts is freed. -/
def hFreed : Function :=
  { sig := { params := [⟨.own, .leaf, false, [], false⟩], gives := .nothing }
    body := Act.drop 0 .leaf, out := 1 }

/-- `Drop`: a list is freed with its items. -/
def hDropped : Function :=
  { sig := { params := [⟨.own, docs, false, [], false⟩], gives := .nothing }
    body := Act.drop 0 docs, out := 1 }

/-- `TextAppended`: the first text is taken, the second is read, a new text comes back. -/
def hTextAppended : Function :=
  { sig :=
      { params := [⟨.own, .leaf, false, [], false⟩, ⟨.read, .leaf, false, [], false⟩], gives := .fresh .leaf [] }
    body := .all [Act.read 1, Act.drop 0 .leaf, Act.make 2 .leaf], out := 2 }

/-- `Seen`: a text is read. -/
def hSeen : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩], gives := .nothing }
    body := Act.read 0, out := 1 }

/-- `Retain`: one more holder of a value with a count. For the check it is a new owner. -/
def hRetained : Function :=
  { sig := { params := [⟨.read, .leaf, false, [], false⟩], gives := .fresh .leaf [] }
    body := .all [Act.read 0, Act.make 1 .leaf], out := 1 }

def helpers : List Function :=
  [hAppended, hTakenAppended, hShortened, hGrown, hLentSliced, hCopied, hUnique, hLastTaken,
    hFreed, hDropped, hTextAppended, hSeen, hRetained]

example : Program.allPass helpers = true := by native_decide

/-- A program that uses the helpers:
`const items = []; items.push(new Doc()); const more = copy(items); items.push(...more);
const view = items.slice(); const last = items.pop(); if (last != undefined) free(last);
shorten(items); drop(items);` The list of looks is freed before the list is changed. -/
def hMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 docs, Act.make 1 .leaf, .call 0 [0, 1] 9, .call 5 [0] 2,
      .call 1 [0, 2] 9, .call 3 [0] 9, .call 4 [0] 3, Act.readAll 3 0, Act.drop 3 views,
      .call 7 [0] 4, .test 4 .skip (.call 8 [4] 9), .call 2 [0] 9, .call 9 [0] 9]
    out := 9 }

/-- The same, but the list of looks is read after the last item was taken out. -/
def hLooksAfterPop : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 docs, Act.make 1 .leaf, .call 0 [0, 1] 9, .call 4 [0] 3,
      .call 7 [0] 4, .test 4 .skip (.call 8 [4] 9), Act.readAll 3 0, Act.drop 3 views,
      .call 9 [0] 9]
    out := 9 }

/-- `const last = items.pop(); free(last);` with no test for nothing. -/
def hPopUntested : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 docs, .call 7 [0] 4, .call 8 [4] 9, .call 9 [0] 9], out := 9 }

example : Program.allPass (helpers ++ [hMain]) = true := by native_decide
example : breaksProgram (helpers ++ [hMain]) 13 = false := by native_decide
example : hLooksAfterPop.passes (Program.of helpers).sigs = false := by native_decide
example : breaksProgram (helpers ++ [hLooksAfterPop]) 13 = true := by native_decide
example : hPopUntested.passes (Program.of helpers).sigs = false := by native_decide
example : breaksProgram (helpers ++ [hPopUntested]) 13 = true := by native_decide

end Tz.Ledger.Examples
