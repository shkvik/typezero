import Tz.Language

/-!
What a program does to memory when it runs. The memory knows which blocks are alive, so
touching a freed block, freeing a block twice and freeing a block of somebody else are
errors here. In a compiled program they would be silent.
-/

namespace Tz

inductive Value where
  | empty
  /-- `undefined`: there is nothing to free and nothing to look at. -/
  | nothing
  | own (block : Nat)
  | ref (block : Nat)
  deriving Repr, DecidableEq

structure Memory (n : Nat) where
  value : Fin n → Value
  alive : Nat → Bool
  next : Nat
  /-- What the items of the array in a block look at. Only an array of looks has any. -/
  items : Nat → List Nat

namespace Memory

def initial : Memory n :=
  { value := fun _ => .empty, alive := fun _ => false, next := 0, items := fun _ => [] }

def put (m : Memory n) (x : Fin n) (v : Value) : Memory n :=
  { m with value := fun z => if z = x then v else m.value z }

/-- Frees a block. `none` is a memory error: the block is not alive. -/
def free (m : Memory n) (block : Nat) : Option (Memory n) :=
  if m.alive block then
    some { m with alive := fun b => b != block && m.alive b }
  else
    none

/-- Frees what `x` owns. A borrow and an empty variable own nothing. What the items of an
array of looks look at stays. -/
def drop (m : Memory n) (x : Fin n) : Option (Memory n) :=
  match m.value x with
  | .own block => m.free block
  | _ => some m

/-- Frees the old value of `x` and stores the new one. -/
def store (m : Memory n) (x : Fin n) (v : Value) : Option (Memory n) :=
  (m.drop x).map fun rest => rest.put x v

def allocate (m : Memory n) : Memory n :=
  { m with
    alive := fun b => b == m.next || m.alive b
    next := m.next + 1
    items := fun b => if b = m.next then [] else m.items b }

/-- The array in `block` gets new items. -/
def gain (m : Memory n) (block : Nat) (new : List Nat) : Memory n :=
  { m with items := fun b => if b = block then m.items b ++ new else m.items b }

/-- Reads the block and what its items look at, `deep` steps far. `false` is a memory error:
something there is not alive. -/
def touch (m : Memory n) : Nat → Nat → Bool
  | 0, block => m.alive block
  | deep + 1, block => m.alive block && (m.items block).all (m.touch deep)

/-- What a look gets from the item of an array of looks. -/
def itemAt (m : Memory n) (block place : Nat) : Value :=
  match (m.items block)[place]? with
  | some item => .ref item
  | none => .nothing

/-- One simple statement. `none` is a memory error. -/
def act (m : Memory n) : Act n → Option (Memory n)
  | .make x => m.allocate.store x (.own m.next)
  | .move x y =>
    match m.value y with
    | .own block => (m.put y .empty).store x (.own block)
    | .nothing => (m.put y .empty).store x .nothing
    | _ => none
  | .look x y =>
    match m.value y with
    | .empty => none
    | .nothing => m.store x .nothing
    | .own block => if m.alive block then m.store x (.ref block) else none
    | .ref block => if m.alive block then m.store x (.ref block) else none
  | .read x deep =>
    match m.value x with
    | .empty => none
    | .nothing => some m
    | .own block => if m.touch deep block then some m else none
    | .ref block => if m.touch deep block then some m else none
  | .give x =>
    match m.value x with
    | .own _ => m.store x .empty
    | .nothing => m.store x .empty
    | _ => none
  | .gather x y =>
    match m.value x with
    | .own block =>
      if m.alive block then
        match m.value y with
        | .empty => none
        | .nothing => some m
        | .own item => if m.alive item then some (m.gain block [item]) else none
        | .ref item => if m.alive item then some (m.gain block [item]) else none
      else none
    | .nothing => some m
    | _ => none
  | .spread x y =>
    match m.value x with
    | .own block =>
      if m.alive block then
        match m.value y with
        | .empty => none
        | .nothing => some m
        | .own other => if m.alive other then some (m.gain block (m.items other)) else none
        | .ref other => if m.alive other then some (m.gain block (m.items other)) else none
      else none
    | .nothing => some m
    | _ => none
  | .clear x => m.store x .nothing
  | .pick x y place =>
    match m.value y with
    | .empty => none
    | .nothing => m.store x .nothing
    | .own block => if m.alive block then m.store x (m.itemAt block place) else none
    | .ref block => if m.alive block then m.store x (m.itemAt block place) else none

end Memory

namespace Memory

/-- The memory a called function starts with: it sees the constants, its own variables are
empty. The variables of the caller wait, and nobody can reach them. -/
def entered (m : Memory n) (code : Code n) : Memory n :=
  { m with value := fun x => if code.isShared x then m.value x else .empty }

/-- The memory after the call: the variables of the caller are back. -/
def returned (m : Memory n) (code : Code n) (caller : Memory n) : Memory n :=
  { m with value := fun x => if code.isShared x then m.value x else caller.value x }

/-- Frees the variables one by one, as the end of a function does. -/
def close (m : Memory n) : List (Fin n) → Option (Memory n)
  | [] => some m
  | x :: rest => (m.store x .empty).bind fun after => after.close rest

end Memory

/-- The function that runs when the value of `x` is freed, if there is something to free. -/
def Memory.disposed (m : Memory n) (code : Code n) (x : Fin n) : Option Nat :=
  match m.value x with
  | .own _ => code.disposer x
  | _ => none

/-- The function that runs after a simple statement, because the statement freed a value. -/
def Memory.after (m : Memory n) (code : Code n) (a : Act n) : Option Nat :=
  a.frees.bind (m.disposed code)

/-- How a statement ended. -/
inductive Exit where
  | normal
  | stopped
  | continued
  deriving Repr, DecidableEq

inductive Outcome (n : Nat) where
  /-- The program touched freed memory, freed twice or used an empty variable. -/
  | error
  /-- The steps or the answers ran out before the end. -/
  | unfinished
  | done (exit : Exit) (m : Memory n) (answers : List Bool)

/-- Runs a statement for at most `steps` nested steps. -/
def run (code : Code n) : Nat → Stmt n → Memory n → List Bool → Outcome n
  | 0, _, _, _ => .unfinished
  | steps + 1, s, m, answers =>
    match s with
    | .skip => .done .normal m answers
    | .stop => .done .stopped m answers
    | .again => .done .continued m answers
    | .act a =>
      match m.act a with
      | none => .error
      | some after =>
        match m.after code a with
        | none => .done .normal after answers
        | some f => run code steps (.call f) after answers
    | .seq s t =>
      match run code steps s m answers with
      | .done .normal after rest => run code steps t after rest
      | other => other
    | .ite s t =>
      match answers with
      | [] => .unfinished
      | true :: rest => run code steps s m rest
      | false :: rest => run code steps t m rest
    | .scope x s =>
      match m.store x .empty with
      | none => .error
      | some opened =>
        match run code steps s opened answers with
        | .done exit after rest =>
          match after.store x .empty with
          | none => .error
          | some closed =>
            match after.disposed code x with
            | none => .done exit closed rest
            | some f =>
              match run code steps (.call f) closed rest with
              | .done _ last left => .done exit last left
              | other => other
        | other => other
    | .loop body step =>
      match run code steps body m answers with
      | .done .stopped after rest => .done .normal after rest
      | .done _ after rest =>
        match run code steps step after rest with
        | .done .stopped last left => .done .normal last left
        | .done _ last left => run code steps (.loop body step) last left
        | other => other
      | other => other
    | .call f =>
      match run code steps (code.body f) (m.entered code) answers with
      | .done _ after rest =>
        match after.close code.locals with
        | none => .error
        | some closed => .done .normal (closed.returned code m) rest
      | other => other

/-- Runs a whole program from the empty memory and frees its variables at the end. The
program ends there, so what the constants hold is freed without running any code. -/
def runProgram (code : Code n) (steps : Nat) (s : Stmt n) (answers : List Bool) : Outcome n :=
  match run code steps s .initial answers with
  | .done exit m rest =>
    match m.close (List.finRange n) with
    | none => .error
    | some closed => .done exit closed rest
  | other => other

end Tz
