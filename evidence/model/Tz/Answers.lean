import Tz.Resolve

/-!
Answers for programs read from the input, one program a line: the number of variables and
the statements, each before its parts. For every program it prints whether the check accepts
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
  | "make" :: x :: rest => do return (.plain (.act (.make (← indexed n x))), rest)
  | "read" :: x :: rest => do return (.plain (.act (.read (← indexed n x))), rest)
  | "give" :: x :: rest => do return (.plain (.act (.give (← indexed n x))), rest)
  | "assign" :: x :: y :: rest => do
    return (.assign (← indexed n x) (← indexed n y), rest)
  | "look" :: x :: y :: rest => do
    return (.plain (.act (.look (← indexed n x) (← indexed n y))), rest)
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

def lists : Nat → List (List Bool)
  | 0 => [[]]
  | length + 1 => (lists length).flatMap fun rest => [true :: rest, false :: rest]

def canFail (s : Stmt n) (length : Nat) : Bool :=
  (lists length).any fun answers =>
    match runProgram 400 s answers with
    | .error => true
    | _ => false

/-- The program with every `x = y;` made a move, or every one made a look. A program that the
check refuses has no meaning of its own, so both are tried. -/
def everywhere (isMove : Bool) : Source n → Stmt n
  | .plain s => s
  | .assign x y => if isMove then .act (.move x y) else .act (.look x y)
  | .seq s t => .seq (everywhere isMove s) (everywhere isMove t)
  | .ite s t => .ite (everywhere isMove s) (everywhere isMove t)
  | .scope x s => .scope x (everywhere isMove s)
  | .loop s t => .loop (everywhere isMove s) (everywhere isMove t)

def answer (length : Nat) (line : String) : String :=
  match (line.trimAscii.toString.splitOn " ").filter (· ≠ "") with
  | count :: words =>
    match count.toNat? with
    | none => "unread"
    | some n =>
      match statement n words with
      | some (s, []) =>
        match accepted s with
        | some found => if canFail found length then "accepted fails" else "accepted runs"
        | none =>
          if canFail (everywhere true s) length && canFail (everywhere false s) length then
            "refused fails"
          else
            "refused runs"
      | _ => "unread"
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
