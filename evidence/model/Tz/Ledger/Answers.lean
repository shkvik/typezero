import Tz.Ledger.Paths

/-!
Answers for ledger_compare.py: reads functions as lines of acts and says of each whether
the check accepts it and whether some run of it makes a memory error or leaves a block.
-/

namespace Tz.Ledger.Answers

/-- A list that owns blocks without parts, and a list of looks at such blocks. -/
def docs : Shape := .list .leaf

def views : Shape := .looks .leaf

/-- A list of lists of blocks. -/
def rows : Shape := .list docs

/-- One act from the front of the words. The values of the functions the tool writes are
blocks without parts, lists of them and lists of looks at them. -/
def act : List String → Option (Act × List String)
  | "mk" :: r :: whole :: rest => do
    some (.make (← r.toNat?) (if (← whole.toNat?) != 0 then docs else .leaf), rest)
  | "lk" :: r :: rest => do some (.make (← r.toNat?) views, rest)
  | "md" :: r :: rest => do some (.made (← r.toNat?), rest)
  | "cp" :: r :: s :: rest => do some (.copy (← r.toNat?) (← s.toNat?), rest)
  | "cl" :: r :: rest => do some (.clear (← r.toNat?), rest)
  | "rd" :: r :: rest => do some (.read (← r.toNat?), rest)
  | "pk" :: r :: rest => do some (.peek (← r.toNat?), rest)
  | "ra" :: a :: rest => do some (.readAll (← a.toNat?) 0, rest)
  | "it" :: r :: a :: rest => do some (.item (← r.toNat?) (← a.toNat?) 0, rest)
  | "pu" :: a :: v :: rest => do some (.push (← a.toNat?) 0 (← v.toNat?), rest)
  | "fr" :: r :: rest => do some (.drop (← r.toNat?) .leaf, rest)
  | "dr" :: a :: rest => do some (.drop (← a.toNat?) docs, rest)
  | "sh" :: a :: rest => do some (.drop (← a.toNat?) views, rest)
  | "ch" :: a :: rest => do some (.change (← a.toNat?), rest)
  | "fi" :: r :: rest => do some (.dropIf (← r.toNat?) .leaf, rest)
  | "di" :: a :: rest => do some (.dropIf (← a.toNat?) docs, rest)
  | "si" :: a :: rest => do some (.dropIf (← a.toNat?) views, rest)
  | "mg" :: r :: rest => do some (.make (← r.toNat?) rows, rest)
  | "fd" :: r :: a :: rest => do some (.field (← r.toNat?) (← a.toNat?) 0, rest)
  | "tk" :: r :: a :: rest => do some (.take (← r.toNat?) (← a.toNat?) 0, rest)
  | "dg" :: a :: rest => do some (.drop (← a.toNat?) rows, rest)
  | "gi" :: a :: rest => do some (.dropIf (← a.toNat?) rows, rest)
  | _ => none

/-- The pieces of code up to the end of a block: `if{ a }{ b }`, `null{ r a }{ b }` (a
test of a register for nothing), `loop{ a }`, `stop`, `leave` and acts. -/
partial def block (words : List String) (found : List Code) : Option (List Code × List String) :=
  match words with
  | [] => some (found.reverse, [])
  | "}" :: _ => some (found.reverse, words)
  | "}{" :: _ => some (found.reverse, words)
  | "stop" :: rest => block rest (.stop :: found)
  | "leave" :: rest => block rest (.leave :: found)
  | "loop{" :: rest => do
    let (body, after) ← block rest []
    match after with
    | "}" :: tail => block tail (.loop (Code.all body) :: found)
    | _ => none
  | "null{" :: r :: rest => do
    let (empty, after) ← block rest []
    match after with
    | "}{" :: more => do
      let (full, last) ← block more []
      match last with
      | "}" :: tail => block tail (.test (← r.toNat?) (Code.all empty) (Code.all full) :: found)
      | _ => none
    | _ => none
  | "if{" :: rest => do
    let (yes, after) ← block rest []
    match after with
    | "}{" :: more => do
      let (no, last) ← block more []
      match last with
      | "}" :: tail => block tail (.either (Code.all yes) (Code.all no) :: found)
      | _ => none
    | _ => none
  | _ => do
    let (one, rest) ← act words
    block rest (.act one :: found)

def code (line : String) : Option Code :=
  match block ((line.trimAscii.toString.splitOn " ").filter (· ≠ "")) [] with
  | some (pieces, []) => some (Code.all pieces)
  | _ => none

/-- What may happen outside: the callees make three items, two or none and throw every item
away or none; a loop runs as many rounds; the branches go every way three in a row can. -/
def lucks : List (Nat → Luck) :=
  [3, 2, 0].flatMap fun count =>
    [true, false].flatMap fun goes =>
      (List.range 8).map fun ways => fun turn =>
        { count := count, index := 0, goes := fun _ => goes, yes := ways.testBit (turn % 3) }

/-- A memory error on the way, or a block alive at the end among the first names. -/
def broken : Ended → Bool
  | .error => true
  | .stopped => false
  | .left m _ => (List.range m.next).any fun n => (List.range 5).any fun j => m.alive (n, j)
  | .fell m _ => (List.range m.next).any fun n => (List.range 5).any fun j => m.alive (n, j)

def canBreak (function : Code) : Bool :=
  lucks.any fun luck => broken (exec Calls.none function luck .initial)

def answer (line : String) : String :=
  match code line with
  | none => "unread"
  | some function =>
    let check := if allows function then "accepted" else "refused"
    let ran := if canBreak function then "breaks" else "clean"
    s!"{check} {ran}"

end Tz.Ledger.Answers

partial def serve (input : IO.FS.Stream) : IO Unit := do
  let line ← input.getLine
  if line.isEmpty then return
  IO.println (Tz.Ledger.Answers.answer line)
  serve input

def main : IO Unit := do
  serve (← IO.getStdin)
