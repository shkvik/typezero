import Tz.Ledger.Helpers

/-!
A look that is given back when nothing was passed.

`function find(node: Lent<Node | undefined>): Read<Node> | undefined` gives back a look into
its parameter, or nothing. When nothing is passed for the parameter there is no value to
look into, so the function can only give nothing; the check knows it (`Check.absent` in
`replied`), and the proof takes it from the callee: a look into the value of a parameter
says that the register of the argument held an address.

Before, the caller had to test the argument and call only when it held something:
`return find(node.left)` was refused, and `if (node.left != undefined) return find(node.left)`
was not.
-/

namespace Tz.Ledger.Examples

/-- An object with one field that owns a block, or holds nothing. -/
def holder : Shape := .own .leaf .leaf

/-- `function same(item: Lent<Doc | undefined>): Read<Doc> | undefined`: gives back what it
got. -/
def aSame : Function :=
  { sig :=
      { params := [⟨.read, .leaf, true, [], false⟩], gives := .item [0] .leaf, orNothing := true }
    body := .test 0 (Act.clear 1) (Act.copy 1 0), out := 1 }

/-- `function first(box: Read<Box>): void { const found = same(box.item); if (found) read(found); }`:
the field may hold nothing, and the call is made either way. -/
def aFirst : Function :=
  { sig := { params := [⟨.read, holder, false, [], false⟩], gives := .nothing }
    body := .all [Act.field 1 0 0, .test 1 (.call 0 [1] 2) (.call 0 [1] 2),
      .test 2 .skip (Act.read 2)]
    out := 9 }

/-- `const box = new Box(); first(box); box.item = new Doc(); first(box); drop(box);` -/
def aMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 holder, .call 1 [0] 9, Act.make 1 .leaf, Act.push 0 0 1,
      .call 1 [0] 9, Act.drop 0 holder]
    out := 9 }

/-- The look that was given back is read after the box is freed. -/
def aLate : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 holder, Act.make 1 .leaf, Act.push 0 0 1, Act.field 1 0 0,
      .test 1 (.call 0 [1] 2) (.call 0 [1] 2), Act.drop 0 holder, .test 2 .skip (Act.read 2)]
    out := 9 }

example : Program.allPass [aSame, aFirst, aMain] = true := by native_decide
example : breaksProgram [aSame, aFirst, aMain] 2 = false := by native_decide
example : aLate.passes (Program.of [aSame, aFirst]).sigs = false := by native_decide
example : breaksProgram [aSame, aFirst, aLate] 2 = true := by native_decide

end Tz.Ledger.Examples
