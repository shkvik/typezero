import Tz.Ledger.Program

/-!
Judges the lists of acts a compiler wrote for a program (`tz build --emit-acts <file>`): of
every function the compiler could describe it says whether the check lets it pass against
its signature, and of one function whether some run of it from there makes a memory error
or leaves a block alive.

`lean --run Judge.lean <file> [title of the function to run]`
-/

namespace Tz.Ledger.Judge

structure Read where
  index : Nat
  title : String
  function : Option Function
  described : Bool
  /-- The pieces of every block, one by one, to say where a refusal is. -/
  parts : List (List Code × Exit) := []

def number (word : String) : Nat :=
  word.toNat?.getD 0

def shapeOf (shapes : Array Shape) (word : String) : Shape :=
  shapes.getD (number word) .leaf

def passOf : String → Pass
  | "o" => .own
  | "r" => .read
  | _ => .lent

/-- So many numbers from the front of the words. -/
def numbers : Nat → List String → List Nat × List String
  | 0, words => ([], words)
  | count + 1, word :: rest =>
    let (found, left) := numbers count rest
    (number word :: found, left)
  | _, [] => ([], [])

partial def params (shapes : Array Shape) : Nat → List String → List Param × List String
  | 0, words => ([], words)
  | count + 1, pass :: shape :: nullable :: many :: rest =>
    let (into, after) := numbers (number many) rest
    let (found, left) := params shapes count after
    ({ pass := passOf pass, shape := shapeOf shapes shape, nullable := nullable == "1",
       into := into } :: found, left)
  | _, words => ([], words)

def gives (shapes : Array Shape) : List String → Gives × List String
  | "f" :: shape :: many :: rest =>
    let (into, left) := numbers (number many) rest
    (.fresh (shapeOf shapes shape) into, left)
  | "l" :: param :: rest => (.look (number param), rest)
  | "i" :: param :: shape :: rest => (.item (number param) (shapeOf shapes shape), rest)
  | _ :: rest => (.nothing, rest)
  | [] => (.nothing, [])

def signature (shapes : Array Shape) : List String → Option Signature
  | "sig" :: "1" :: count :: rest =>
    let (found, after) := params shapes (number count) rest
    let (given, last) := gives shapes after
    some { params := found, gives := given, orNothing := last.head? == some "1" }
  | _ => none

partial def pieces (shapes : Array Shape) (found : List Code) : List String → List Code × List String
  | "mk" :: r :: shape :: rest =>
    pieces shapes (.act (.make (number r) (shapeOf shapes shape)) :: found) rest
  | "cp" :: r :: s :: rest => pieces shapes (.act (.copy (number r) (number s)) :: found) rest
  | "cl" :: r :: rest => pieces shapes (.act (.clear (number r)) :: found) rest
  | "mr" :: r :: rest => pieces shapes (.act (.mark (number r)) :: found) rest
  | "rd" :: r :: rest => pieces shapes (.act (.read (number r)) :: found) rest
  | "it" :: r :: a :: i :: rest =>
    pieces shapes (.act (.item (number r) (number a) (number i)) :: found) rest
  | "tk" :: r :: a :: i :: rest =>
    pieces shapes (.act (.take (number r) (number a) (number i)) :: found) rest
  | "pu" :: a :: i :: v :: rest =>
    pieces shapes (.act (.push (number a) (number i) (number v)) :: found) rest
  | "di" :: a :: shape :: rest =>
    pieces shapes (.act (.dropIf (number a) (shapeOf shapes shape)) :: found) rest
  | "ca" :: f :: into :: many :: rest =>
    let (args, left) := numbers (number many) rest
    pieces shapes (.call (number f) args (number into) :: found) left
  | words => (found.reverse, words)

def exit : List String → Exit
  | ";" :: "j" :: next :: _ => .jump (number next)
  | ";" :: "br" :: yes :: no :: _ => .branch (number yes) (number no)
  | ";" :: "tn" :: r :: empty :: full :: _ => .test (number r) (number empty) (number full)
  | ";" :: "lv" :: _ => .leave
  | _ => .stop

def parted (shapes : Array Shape) (line : String) : List Code × Exit :=
  match (line.splitOn " ").filter (· ≠ "") with
  | "b" :: rest =>
    let (found, left) := pieces shapes [] rest
    (found, exit left)
  | _ => ([.stop], .stop)

def block (shapes : Array Shape) (line : String) : Block :=
  let (found, way) := parted shapes line
  { body := Code.all found, exit := way }

def stopped : Graph := [{ body := .stop, exit := .stop }]

/-- The rounds of the search for the labels of a graph. -/
def rounds : Nat := 8

/-- One function from the front of the lines. -/
partial def function (shapes : Array Shape) : List String → Option (Read × List String)
  | head :: sig :: body :: rest =>
    match (head.splitOn " ").filter (· ≠ ""), (body.splitOn " ").filter (· ≠ "") with
    | "fn" :: index :: _ :: title :: _, "body" :: described :: "out" :: out :: "width" :: _ ::
        "blocks" :: count :: _ =>
      let lines := rest.take (number count)
      let after := (rest.drop (number count)).dropWhile (· ≠ "end")
      let graph := lines.map (block shapes)
      let made := (signature shapes ((sig.splitOn " ").filter (· ≠ ""))).map fun known =>
        ({ sig := known, body := .skip, out := number out,
           graph := some (if described == "1" then graph else stopped, rounds) } : Function)
      some ({ index := number index, title := title, function := made,
              described := described == "1", parts := lines.map (parted shapes) },
        after.drop 1)
    | _, _ => none
  | _ => none

partial def functions (shapes : Array Shape) (found : List Read) : List String → List Read
  | lines =>
    match function shapes lines with
    | some (one, rest) => functions shapes (one :: found) rest
    | none => found.reverse

def shape (shapes : Array Shape) (line : String) : Shape :=
  match (line.splitOn " ").filter (· ≠ "") with
  | "s" :: "O" :: item :: rest :: _ => .own (shapeOf shapes item) (shapeOf shapes rest)
  | "s" :: "K" :: item :: rest :: _ => .look (shapeOf shapes item) (shapeOf shapes rest)
  | _ => .leaf

def program (found : List Read) : Program := fun f =>
  (found.find? fun one => one.index == f).bind (·.function)

/-- What may happen outside, for a run: the branches go every way six in a row can, and
every function may walk sixty blocks. -/
def lucks : List (Nat → Luck) :=
  (List.range 64).map fun ways => fun turn =>
    { count := 60, index := 0, goes := fun _ => true, yes := ways.testBit (turn % 6) }

def broken (p : Program) (main : Nat) : Bool :=
  lucks.any fun luck =>
    match p.run 8 main [] luck .initial with
    | .error => true
    | .stopped => false
    | .back m _ _ =>
      (List.range m.next).any fun n => (List.range 6).any fun j => m.alive (n, j)

/-- Walks the pieces of a block from a state; says at which piece no state is left. -/
def stuck (sigs : Nat → Option Signature) (width : Nat) :
    List Code → Nat → List Check → Option Nat × List Check
  | [], _, states => (none, states)
  | piece :: rest, at_, states =>
    match states.flatMap (Check.ends sigs width piece) with
    | [] => (some at_, [])
    | next => stuck sigs width rest (at_ + 1) next

/-- Where the check refuses a function: the blocks and pieces, for every choice of the
parameters that are present. -/
def why (sigs : Nat → Option Signature) (one : Read) : List String :=
  match one.function with
  | none => []
  | some made =>
    match made.graph with
    | none => []
    | some (g, tries) =>
      (variants made.sig.params).flatMap fun present =>
        let entry := Check.entry made.sig.params present
        let labels := g.search sigs g.width entry tries
        let done := Check.returnsOf made.sig made.out
        let start :=
          if Graph.reached labels g.width 0 entry then [] else ["  the first block has no label"]
        start ++ (List.range one.parts.length).flatMap fun here =>
          match one.parts[here]? with
          | none => []
          | some (found, way) =>
            (Graph.labelsAt labels g.width here).flatMap fun label =>
              match stuck sigs g.width found 0 [label] with
              | (some piece, _) => [s!"  block {here}: piece {piece} is refused"]
              | (none, ends) =>
                if ends.all fun after => after.exits sigs labels g.width done way then []
                else [s!"  block {here}: the exit is refused"]

def judged (text : String) (wanted : Option String) : List String :=
  let lines := (text.splitOn "\n").map fun line => (line.replace "\r" "")
  match lines with
  | head :: rest =>
    let count := number (((head.splitOn " ").filter (· ≠ "")).getD 1 "0")
    let shapes := (rest.take count).foldl (fun known line => known.push (shape known line)) #[]
    let found := functions shapes [] ((rest.drop count).drop 1)
    let p := program found
    let checks := (found.filter (·.described)).flatMap fun one =>
      match one.function with
      | some made =>
        if made.passes p.sigs then [s!"{one.index} {one.title} accepted"]
        else s!"{one.index} {one.title} refused" :: (why p.sigs one).eraseDups
      | none => [s!"{one.index} {one.title} unsigned"]
    let runs :=
      match wanted with
      | some title =>
        (found.filter fun one => one.title == title && one.described).map fun one =>
          s!"run {one.index} {one.title} {if broken p one.index then "breaks" else "clean"}"
      | none => []
    checks ++ runs
  | [] => []

end Tz.Ledger.Judge

def main (args : List String) : IO Unit := do
  match args with
  | path :: rest =>
    let text ← IO.FS.readFile path
    for line in Tz.Ledger.Judge.judged text rest.head? do
      IO.println line
  | [] => IO.println "usage: Judge.lean <acts file> [title]"
