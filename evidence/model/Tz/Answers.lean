import Tz.Resolve

/-!
Answers for programs read from the input, one program a line:

- the number of variables;
- for each of them `-` when it belongs to one call, `own` when it is a constant that owns its
  value, `looks:0,1` when it is a constant that looks at those constants, `list:0,1` when it is
  an array of looks at them; `-:2` and `own:2` when its values call the function `2` as they
  are freed;
- the number of functions and their bodies;
- the top level of the module.

Each statement stands before its parts. For every program it prints whether the check accepts
it and whether some run of it makes a memory error.
-/

namespace Tz.Answers

abbrev Reading (n : Nat) := Option (Source n × List String)

def indexed (n : Nat) (word : String) : Option (Fin n) := do
  let index ← word.toNat?
  if inside : index < n then some ⟨index, inside⟩ else none

partial def statement (n : Nat) : List String → Reading n
  | "skip" :: rest => some (.plain .skip, rest)
  | "stop" :: rest => some (.plain .stop, rest)
  | "again" :: rest => some (.plain .again, rest)
  | "call" :: f :: rest => do return (.plain (.call (← f.toNat?)), rest)
  | "make" :: x :: rest => do return (.plain (.act (.make (← indexed n x))), rest)
  | "read" :: x :: rest => do return (.plain (.act (.read (← indexed n x) 4)), rest)
  | "give" :: x :: rest => do return (.plain (.act (.give (← indexed n x))), rest)
  | "assign" :: x :: y :: rest => do
    return (.assign (← indexed n x) (← indexed n y), rest)
  | "look" :: x :: y :: rest => do
    return (.plain (.act (.look (← indexed n x) (← indexed n y))), rest)
  | "clear" :: x :: rest => do return (.plain (.act (.clear (← indexed n x))), rest)
  | "gather" :: x :: y :: rest => do
    return (.plain (.act (.gather (← indexed n x) (← indexed n y))), rest)
  | "spread" :: x :: y :: rest => do
    return (.plain (.act (.spread (← indexed n x) (← indexed n y))), rest)
  | "pick" :: x :: y :: place :: rest => do
    return (.plain (.act (.pick (← indexed n x) (← indexed n y) (← place.toNat?))), rest)
  | "scope" :: x :: rest => do
    let (s, rest) ← statement n rest
    return (.scope (← indexed n x) s, rest)
  | "seq" :: rest => do
    let (s, rest) ← statement n rest
    let (t, rest) ← statement n rest
    return (.seq s t, rest)
  | "ite" :: rest => do
    let (s, rest) ← statement n rest
    let (t, rest) ← statement n rest
    return (.ite s t, rest)
  | "loop" :: rest => do
    let (s, rest) ← statement n rest
    let (t, rest) ← statement n rest
    return (.loop s t, rest)
  | _ => none

/-- What a variable is, as its word says. -/
structure Kind where
  isShared : Bool := false
  owns : Bool := false
  refs : Bool := false
  looks : List Nat := []
  disposer : Option Nat := none

def kind (word : String) : Option Kind :=
  match word.splitOn ":" with
  | ["-"] => some {}
  | ["-", f] => some { disposer := f.toNat? }
  | ["own"] => some { isShared := true, owns := true }
  | ["own", f] => some { isShared := true, owns := true, disposer := f.toNat? }
  | ["looks", targets] =>
    some { isShared := true, refs := true
           looks := (targets.splitOn ",").filterMap String.toNat? }
  | ["list", targets] =>
    some { isShared := true, owns := true
           looks := (targets.splitOn ",").filterMap String.toNat? }
  | _ => none

def functions (n : Nat) : Nat → List String → Option (List (Source n) × List String)
  | 0, words => some ([], words)
  | more + 1, words => do
    let (first, words) ← statement n words
    let (rest, words) ← functions n more words
    return (first :: rest, words)

def written (n : Nat) (words : List String) : Option (Written n) := do
  let kinds ← (words.take n).mapM kind
  match words.drop n with
  | count :: words =>
    let (bodies, words) ← functions n (← count.toNat?) words
    let (main, rest) ← statement n words
    if !rest.isEmpty then none
    let of := fun (x : Fin n) => kinds.getD x {}
    return { functions := bodies, main := main
             isShared := fun x => (of x).isShared
             disposer := fun x => (of x).disposer
             owns := fun x => (of x).owns
             refs := fun x => (of x).refs
             looks := fun x y => (of x).looks.contains y.val }
  | [] => none

def lists : Nat → List (List Bool)
  | 0 => [[]]
  | length + 1 => (lists length).flatMap fun rest => [true :: rest, false :: rest]

def canFail (code : Code n) (main : Stmt n) (length : Nat) : Bool :=
  (lists length).any fun answers =>
    match runProgram code 400 main answers with
    | .error => true
    | _ => false

/-- A program that the check refuses has no meaning of its own, so it is run twice: with
every `x = y;` made a move, and with every one made a look. -/
def failsAnyway (w : Written n) (length : Nat) : Bool :=
  [true, false].all fun isMove =>
    let code := w.code
    let bodies := w.functions.map fun s => s.everywhere isMove code .function
    canFail { code with functions := bodies } (w.main.everywhere isMove code .top) length

def answer (length : Nat) (line : String) : String :=
  match (line.trimAscii.toString.splitOn " ").filter (· ≠ "") with
  | count :: words =>
    match count.toNat? with
    | none => "unread"
    | some n =>
      match written n words with
      | some w =>
        match accepted w with
        | some (code, main) =>
          if canFail code main length then "accepted fails" else "accepted runs"
        | none => if failsAnyway w length then "refused fails" else "refused runs"
      | none => "unread"
  | [] => "unread"

end Tz.Answers

partial def serve (length : Nat) (input : IO.FS.Stream) : IO Unit := do
  let line ← input.getLine
  if line.isEmpty then return
  IO.println (Tz.Answers.answer length line)
  serve length input

def main (arguments : List String) : IO Unit := do
  let length := (arguments.head?.bind String.toNat?).getD 6
  serve length (← IO.getStdin)
