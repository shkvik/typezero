import Tz.Ledger.Examples

/-!
Programs whose functions are graphs of blocks, as a compiler has them: loops, `break` and
calls by signature in one function. The claim of the whole program holds for them.
-/

namespace Tz.Ledger.Examples

/-- `const docs = made(); while (turn()) { if (flag()) { break; } count(docs); } consume(docs);`
as blocks: the `break` is a jump to the block after the loop. -/
def gMainLoop : Function :=
  { sig := { params := [], gives := .nothing }
    body := .skip
    out := 1
    graph := some
      ([⟨.call 0 [] 0, .jump 1⟩, ⟨.skip, .branch 2 4⟩, ⟨.skip, .branch 4 3⟩,
        ⟨.call 2 [0] 1, .jump 1⟩, ⟨.all [.call 1 [0] 1, clear 0], .leave⟩], 4) }

/-- The same, but the list is given away inside the loop too. -/
def gMainGiven : Function :=
  { sig := { params := [], gives := .nothing }
    body := .skip
    out := 1
    graph := some
      ([⟨.call 0 [] 0, .jump 1⟩, ⟨.skip, .branch 2 4⟩, ⟨.skip, .branch 4 3⟩,
        ⟨.call 1 [0] 1, .jump 1⟩, ⟨.all [.call 1 [0] 1, clear 0], .leave⟩], 4) }

/-- `function drained(items: Own<Doc[]>)` as blocks: a drop flag in register 1 says whether
the list is still the function's own at the end. -/
def gDrained : Function :=
  { sig := { params := [⟨.own, docs, false, [], false⟩], gives := .nothing }
    body := .skip
    out := 2
    graph := some
      ([⟨.act (.mark 1), .branch 1 2⟩, ⟨.all [.call 1 [0] 2, clear 0, clear 1], .jump 2⟩,
        ⟨.skip, .test 1 4 3⟩, ⟨.all [drop 0, clear 0], .jump 4⟩, ⟨clear 1, .leave⟩], 4) }

/-- `drained(made())` -/
def gMainDrained : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 3 [0] 1], out := 1 }

/-- A run with these ways of the branches and so many rounds breaks. -/
def breaksWays (functions : List Function) (main : Nat) (ways : Nat) : Bool :=
  match (Program.of functions).run 12 main []
    (fun turn => { count := 9, index := 0, goes := fun _ => true, yes := ways.testBit turn })
    .initial with
  | .error => true
  | .stopped => false
  | .back m _ _ => (List.range m.next).any fun n => (List.range 4).any fun j => m.alive (n, j)

def breaksAny (functions : List Function) (main : Nat) : Bool :=
  (List.range 64).any (breaksWays functions main)

example : Program.allPass [fMade, fConsume, fCount, gMainLoop] = true := by native_decide
example : breaksAny [fMade, fConsume, fCount, gMainLoop] 3 = false := by native_decide
example : Program.allPass [fMade, fConsume, fCount, gMainGiven] = false := by native_decide
example : breaksAny [fMade, fConsume, fCount, gMainGiven] 3 = true := by native_decide
example : Program.allPass [fMade, fConsume, fCount, gDrained, gMainDrained] = true := by
  native_decide
example : breaksAny [fMade, fConsume, fCount, gDrained, gMainDrained] 4 = false := by
  native_decide

end Tz.Ledger.Examples
