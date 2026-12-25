/-!
The machine the memory ledger judges.

The ledger reads the machine code of a function, and machine code knows nothing of owners
and looks: a value is nothing, a number or the address of a block, and a block is cells that
hold addresses. So this machine keeps no marks of who owns what. It only knows which blocks
are alive, how many parts each has room for and what their cells point at, and it calls
four things an error: touching a block that is not alive, touching through nothing, touching
a part past the end of a block, and freeing a block that is not alive. A block still alive
at the end is a leak.

A value is freed the way the compiled code frees it: the code walks the cells by the type
of the value, frees what the owning cells point at, and then the block. The type is written
in the act as a `Shape`; the machine follows the cells the shape names and no others.

What the ledger cannot know is given from outside as `Luck`: how many items a callee made,
which item a read picks, which items a callee threw away, and which way a branch goes.
-/

namespace Tz.Ledger

/-- The name of a block. `(n, 0)` is the block made by the act that got the number `n`,
`(n, j + 1)` are the items a callee made at that act. The machine never looks inside a name,
it only compares names; the two numbers let the checker count blocks as the machine does. -/
abbrev Blk := Nat × Nat

inductive Val where
  | null
  | ptr (b : Blk)
  /-- A number that is not nothing, as a flag that is set. Nothing can be touched through
  it. -/
  | plain
  deriving DecidableEq, Repr

/-- The type of a block, as far as freeing goes: its parts, one after another. The cells of
a part hold addresses. A part that owns frees what its cells point at, each as a block of
the shape `item`; a part that looks does not. A list is a block with one part, an object
has a part for every field that holds an address. -/
inductive Shape where
  /-- No more parts. -/
  | leaf
  | own (item rest : Shape)
  | look (item rest : Shape)
  /-- A part that owns as `own` does, and that is fixed: once it holds a block, nothing is
  taken out of it and nothing is added to it for as long as its block lives. So a field that
  is written once, when its object is made, is. -/
  | fix (item rest : Shape)
  /-- A part that owns and is fixed, as `fix` is, and that stands for one class of a value
  that is of one of several classes: of the parts of a block that are marked so, one holds
  a block. So a value of the type `Cat | Dog` is told: the part of the class it was made as
  holds its fields. -/
  | pick (item rest : Shape)
  /-- The type number `k` of a group of types that hold themselves or one another. `defs`
  lists the types of the group as the items of owning parts, one after another; in it
  `.var j` stands for the type number `j` of the group. -/
  | knot (defs : Shape) (k : Nat)
  /-- In the list of a group: the type number `j` of the group. -/
  | var (j : Nat)
  deriving DecidableEq, Repr

inductive Part where
  | own (item : Shape)
  | look (item : Shape)
  deriving DecidableEq, Repr

namespace Shape

/-- The type number `k` of the list of a group. -/
def nth : Shape → Nat → Shape
  | .own item _, 0 => item
  | .own _ rest, k + 1 => rest.nth k
  | .leaf, _ => .leaf
  | .look _ _, _ => .leaf
  | .fix _ _, _ => .leaf
  | .pick _ _, _ => .leaf
  | .knot _ _, _ => .leaf
  | .var _, _ => .leaf

/-- The shape with every `.var j` turned into the type number `j` of the group `defs`. -/
def tied (defs : Shape) : Shape → Shape
  | .leaf => .leaf
  | .own item rest => .own (tied defs item) (tied defs rest)
  | .look item rest => .look (tied defs item) (tied defs rest)
  | .fix item rest => .fix (tied defs item) (tied defs rest)
  | .pick item rest => .pick (tied defs item) (tied defs rest)
  | .knot other k => .knot other k
  | .var j => .knot defs j

/-- The parts of a block of the shape, written out one after another: a type of a group is
what its group says it is. -/
def flat : Shape → Shape
  | .knot defs k => tied defs (defs.nth k)
  | s => s

/-- The part `i` of the parts written out. -/
def partIn : Shape → Nat → Option Part
  | .own item _, 0 => some (.own item)
  | .look item _, 0 => some (.look item)
  | .fix item _, 0 => some (.own item)
  | .pick item _, 0 => some (.own item)
  | .own _ rest, i + 1 => rest.partIn i
  | .look _ rest, i + 1 => rest.partIn i
  | .fix _ rest, i + 1 => rest.partIn i
  | .pick _ rest, i + 1 => rest.partIn i
  | .leaf, _ => none
  | .knot _ _, _ => none
  | .var _, _ => none

def widthIn : Shape → Nat
  | .own _ rest => rest.widthIn + 1
  | .look _ rest => rest.widthIn + 1
  | .fix _ rest => rest.widthIn + 1
  | .pick _ rest => rest.widthIn + 1
  | .leaf => 0
  | .knot _ _ => 0
  | .var _ => 0

def fixedIn : Shape → Nat → Bool
  | .fix _ _, 0 => true
  | .pick _ _, 0 => true
  | .own _ _, 0 => false
  | .look _ _, 0 => false
  | .own _ rest, i + 1 => rest.fixedIn i
  | .look _ rest, i + 1 => rest.fixedIn i
  | .fix _ rest, i + 1 => rest.fixedIn i
  | .pick _ rest, i + 1 => rest.fixedIn i
  | .leaf, _ => false
  | .knot _ _, _ => false
  | .var _, _ => false

def part (s : Shape) (i : Nat) : Option Part := s.flat.partIn i

def width (s : Shape) : Nat := s.flat.widthIn

/-- The part is fixed. -/
def fixed (s : Shape) (i : Nat) : Bool := s.flat.fixedIn i

def pickedIn : Shape → Nat → Bool
  | .pick _ _, 0 => true
  | .fix _ _, 0 => false
  | .own _ _, 0 => false
  | .look _ _, 0 => false
  | .own _ rest, i + 1 => rest.pickedIn i
  | .look _ rest, i + 1 => rest.pickedIn i
  | .fix _ rest, i + 1 => rest.pickedIn i
  | .pick _ rest, i + 1 => rest.pickedIn i
  | .leaf, _ => false
  | .knot _ _, _ => false
  | .var _, _ => false

/-- The parts written out, with no part marked as standing for a class. -/
def plainIn : Shape → Shape
  | .own item rest => .own item rest.plainIn
  | .look item rest => .look item rest.plainIn
  | .fix item rest => .fix item rest.plainIn
  | .pick item rest => .fix item rest.plainIn
  | .leaf => .leaf
  | .knot _ _ => .leaf
  | .var _ => .leaf

/-- The part stands for one class of a value that is of one of several classes. -/
def picked (s : Shape) (i : Nat) : Bool := s.flat.pickedIn i

/-- The block is of one of several classes: some of its parts are marked so. -/
def choice (s : Shape) : Bool := (List.range s.width).any s.picked

/-- A list that owns its items. -/
def list (item : Shape) : Shape := .own item .leaf

/-- A list of looks at blocks of somebody else. -/
def looks (item : Shape) : Shape := .look item .leaf

def ownsIn : Shape → Bool
  | .own _ _ => true
  | .look _ rest => rest.ownsIn
  | .fix _ _ => true
  | .pick _ _ => true
  | .leaf => false
  | .knot _ _ => false
  | .var _ => false

/-- Some part of the block owns what its cells point at. -/
def owns (s : Shape) : Bool := s.flat.ownsIn

/-- A look is held somewhere in a value of this shape. Of a type of a group the answer is
cautious: a look is held somewhere in the types of the group. -/
def hasLooks : Shape → Bool
  | .leaf => false
  | .own item rest => item.hasLooks || rest.hasLooks
  | .look _ _ => true
  | .fix item rest => item.hasLooks || rest.hasLooks
  | .pick item rest => item.hasLooks || rest.hasLooks
  | .knot defs _ => defs.hasLooks
  | .var _ => false

/-- A value of the shape `u` is owned somewhere inside a value of this shape, deeper than
the value itself. Of a type of a group the answer is cautious: anything may be inside. -/
def holds : Shape → Shape → Bool
  | .leaf, _ => false
  | .own item rest, u => item == u || item.holds u || rest.holds u
  | .look _ rest, u => rest.holds u
  | .fix item rest, u => item == u || item.holds u || rest.holds u
  | .pick item rest, u => item == u || item.holds u || rest.holds u
  | .knot _ _, _ => true
  | .var _, _ => false

/-- Every part of a block of the shape is fixed, and so is every part of what the parts
own, all the way down: nothing can be taken out of such a value and nothing can be added to
it once it is filled. Of a type of a group the answer is cautious: no. -/
def still : Shape → Bool
  | .leaf => true
  | .fix item rest => item.still && rest.still
  | .pick item rest => item.still && rest.still
  | .own _ _ => false
  | .look _ _ => false
  | .knot _ _ => false
  | .var _ => false

/-- The parts written out, with every owning part fixed. -/
def lockIn : Shape → Shape
  | .own item rest => .fix item rest.lockIn
  | .look item rest => .look item rest.lockIn
  | .fix item rest => .fix item rest.lockIn
  | .pick item rest => .pick item rest.lockIn
  | .leaf => .leaf
  | .knot _ _ => .leaf
  | .var _ => .leaf

/-- The shape of a block of this shape after it is locked: the same parts, and every part
that owns is fixed. What the parts own is of the shapes it was. So a list that was filled
and will not be changed any more is told from a list that may be. -/
def locked (s : Shape) : Shape := s.flat.lockIn

end Shape

/-- What happens outside the function and is not written in its code. -/
structure Luck where
  /-- How many items the callee made. -/
  count : Nat
  /-- Which item is read. -/
  index : Nat
  /-- Which items the callee threw away. -/
  goes : Blk → Bool
  /-- Which way a branch goes. -/
  yes : Bool := true
  /-- How deep the machine can go into a value while it frees it. A value that is deeper
  stops the program, as a stack that has run out does. -/
  deep : Nat := 64

inductive Act where
  /-- A new block with nothing in its cells. `shape` is the note of the compiler: what the
  block is. The machine does not read the note. -/
  | make (r : Nat) (shape : Shape)
  /-- A call that returns a new list with items the function never saw. The items are
  blocks without parts. -/
  | made (r : Nat)
  | copy (r s : Nat)
  | clear (r : Nat)
  /-- Puts a number that is not nothing into the register. -/
  | mark (r : Nat)
  /-- Touches the block `r` points at. -/
  | read (r : Nat)
  /-- Touches the block if the register holds an address; with nothing in it the code,
  which tests for nothing first, touches no memory. -/
  | peek (r : Nat)
  /-- Touches the block and everything the cells of its part `i` point at. -/
  | readAll (a i : Nat)
  /-- Takes the address in some cell of the part `i`. With no such cell the program stops,
  as after a read past the end of a list. -/
  | item (r a i : Nat)
  /-- Loads the first cell of the part `i`: an address, or nothing when the part is
  empty. So a field that may be nothing is read. -/
  | field (r a i : Nat)
  /-- Adds a cell with the address in `v` to the part `i` of the block. -/
  | push (a i v : Nat)
  /-- Writes the address in `v` over the part `i` of the block: what was there is not
  freed, it is forgotten. -/
  | store (a i v : Nat)
  /-- Takes the address out of some cell of the part `i`: the register gets it, and the
  cell is no more. The program stops only when the part has no cell. -/
  | take (r a i : Nat)
  /-- Frees the value the way its type says: what its owning parts point at, and so on
  down, and then the block. A call that takes the value is the same act: for the giver the
  blocks are gone. -/
  | drop (a : Nat) (shape : Shape)
  /-- Frees the value if the register still holds one. So the compiler frees a variable at
  the end of its scope when some path gave the value away: the variable holds nothing on
  that path. -/
  | dropIf (a : Nat) (shape : Shape)
  /-- A call that may change a list of blocks without parts: it throws some items away
  and makes new ones. -/
  | change (a : Nat)
  /-- From here on the compiler holds the value for locked: nothing will be taken out of
  the parts of its block and nothing will be added to them. `shape` is the note of the
  compiler: what the block is from here on. The machine does nothing. -/
  | lock (a : Nat) (shape : Shape)
  /-- The part `i` of the block holds nothing here. The compiler names the act where a cell
  that holds one address at most was just read as nothing, or was just taken out. The
  program stops when the part has a cell. -/
  | bare (a i : Nat)
  /-- Loads what the part `i` holds, with no test: the fields of the last class of a value
  that is of one of several classes. The code has ruled out the classes of the parts
  `others` by its tests. With the part empty and one of the others full the code is not
  here, and the program stops. With all of them empty the code reads fields that are not
  there: a memory error. -/
  | last (r a i : Nat) (others : List Nat)
  deriving Repr

/-- Frees a block alone. -/
def Act.free (r : Nat) : Act := .drop r .leaf

/-- Frees a block alone, if the register still holds one. -/
def Act.freeIf (r : Nat) : Act := .dropIf r .leaf

structure Machine where
  reg : Nat → Val
  alive : Blk → Bool
  /-- What the cells of a part of a block point at. -/
  cells : Blk → Nat → List Blk
  /-- How many parts the block has room for: what was asked of the heap when it was made. -/
  size : Blk → Nat
  next : Nat

namespace Machine

def initial : Machine :=
  { reg := fun _ => .null, alive := fun _ => false, cells := fun _ _ => [],
    size := fun _ => 0, next := 0 }

def set (m : Machine) (r : Nat) (v : Val) : Machine :=
  { m with reg := fun x => if x = r then v else m.reg x }

/-- The alive block a register points at. `none` is a memory error. -/
def target (m : Machine) (r : Nat) : Option Blk :=
  match m.reg r with
  | .ptr b => if m.alive b then some b else none
  | _ => none

/-- The alive block a register points at, when the block has the part `i`. `none` is a
memory error: the block is not alive, or the part is past its end. -/
def part (m : Machine) (r i : Nat) : Option Blk :=
  match m.target r with
  | some b => if i < m.size b then some b else none
  | none => none

/-- The cells of the part `i` of the block `b` become `items`. -/
def write (m : Machine) (b : Blk) (i : Nat) (items : List Blk) : Machine :=
  { m with cells := fun y j => if y = b ∧ j = i then items else m.cells y j }

end Machine

/-- The names of the `count` items made at the act with the number `n`. -/
def newKids (n : Nat) : Nat → List Blk
  | 0 => []
  | count + 1 => (n, count + 1) :: newKids n count

/-- What freeing came to. -/
inductive Freed where
  /-- The blocks that are alive after it. -/
  | ok (alive : Blk → Bool)
  /-- A memory error: a block is not alive, or a part is past the end of its block. -/
  | bad
  /-- The value is deeper than the machine can go. -/
  | deep

/-- Frees the blocks one by one, each with what `inner` frees of it first. -/
def freeAll (inner : Blk → (Blk → Bool) → Freed) : List Blk → (Blk → Bool) → Freed
  | [], alive => .ok alive
  | x :: rest, alive =>
    if alive x then
      match inner x alive with
      | .ok after => freeAll inner rest (fun y => y != x && after y)
      | .bad => .bad
      | .deep => .deep
    else .bad

/-- Frees what `left` parts of the block own, from the part `i` on; `inner` frees what a
block of a shape owns. Reading a part past the end of the block is a memory error. -/
def freeParts (cells : Blk → Nat → List Blk) (size : Blk → Nat)
    (inner : Shape → Blk → (Blk → Bool) → Freed) (shape : Shape) (b : Blk) :
    Nat → Nat → (Blk → Bool) → Freed
  | 0, _, alive => .ok alive
  | left + 1, i, alive =>
    match shape.part i with
    | some (.own item) =>
      if i < size b then
        match freeAll (inner item) (cells b i) alive with
        | .ok after => freeParts cells size inner shape b left (i + 1) after
        | .bad => .bad
        | .deep => .deep
      else .bad
    | _ => freeParts cells size inner shape b left (i + 1) alive

/-- Frees what a block of the shape owns, going no deeper than `fuel` blocks. -/
def freeBlock (cells : Blk → Nat → List Blk) (size : Blk → Nat) :
    Nat → Shape → Blk → (Blk → Bool) → Freed
  | 0, _, _, _ => .deep
  | fuel + 1, shape, b, alive =>
    freeParts cells size (freeBlock cells size fuel) shape b shape.width 0 alive

/-- Frees a value of the shape: the block and all it owns. -/
def freeTree (cells : Blk → Nat → List Blk) (size : Blk → Nat) (fuel : Nat) (shape : Shape)
    (b : Blk) (alive : Blk → Bool) : Freed :=
  freeAll (freeBlock cells size fuel shape) [b] alive

/-- A new block with room for `width` parts and with `count` new items in its first part;
the register gets its address. The cells of new memory hold nothing, and the new items
have no parts. -/
def Machine.grown (m : Machine) (r : Nat) (count : Nat) (width : Nat) : Machine :=
  { reg := fun x => if x = r then .ptr (m.next, 0) else m.reg x
    alive := fun x => x == (m.next, 0) || decide (x ∈ newKids m.next count) || m.alive x
    cells := fun x i =>
      if x = (m.next, 0) then (if i = 0 then newKids m.next count else [])
      else if x ∈ newKids m.next count then []
      else m.cells x i
    size := fun x =>
      if x = (m.next, 0) then width
      else if x ∈ newKids m.next count then 0
      else m.size x
    next := m.next + 1 }

inductive Step where
  | next (m : Machine)
  /-- The program stops at once, as after a read past the end of a list. -/
  | stop
  | error

def Machine.step (m : Machine) (luck : Luck) : Act → Step
  | .make r shape => .next (m.grown r 0 shape.width)
  | .made r => .next (m.grown r luck.count 1)
  | .copy r s => .next (m.set r (m.reg s))
  | .clear r => .next (m.set r .null)
  | .mark r => .next (m.set r .plain)
  | .read r =>
    match m.target r with
    | some _ => .next m
    | none => .error
  | .peek r =>
    match m.reg r with
    | .ptr b => if m.alive b then .next m else .error
    | _ => .next m
  | .readAll a i =>
    match m.part a i with
    | some b => if (m.cells b i).all m.alive then .next m else .error
    | none => .error
  | .item r a i =>
    match m.part a i with
    | some b =>
      match (m.cells b i)[luck.index]? with
      | some x => .next (m.set r (.ptr x))
      | none => .stop
    | none => .error
  | .field r a i =>
    match m.part a i with
    | some b =>
      match m.cells b i with
      | x :: _ => .next (m.set r (.ptr x))
      | [] => .next (m.set r .null)
    | none => .error
  | .push a i v =>
    match m.part a i with
    | some b =>
      match m.reg v with
      | .ptr x => .next (m.write b i (x :: m.cells b i))
      | _ => .next m
    | none => .error
  | .store a i v =>
    match m.part a i with
    | some b =>
      match m.reg v with
      | .ptr x => .next (m.write b i [x])
      | _ => .next (m.write b i [])
    | none => .error
  | .take r a i =>
    match m.part a i with
    | some b =>
      match (m.cells b i)[luck.index % (m.cells b i).length]? with
      | some x => .next ((m.write b i ((m.cells b i).erase x)).set r (.ptr x))
      | none => .stop
    | none => .error
  | .drop a shape =>
    match m.target a with
    | some b =>
      match freeTree m.cells m.size luck.deep shape b m.alive with
      | .ok alive => .next { m with alive := alive }
      | .bad => .error
      | .deep => .stop
    | none => .error
  | .dropIf a shape =>
    match m.reg a with
    | .null => .next m
    | .plain => .error
    | .ptr b =>
      match freeTree m.cells m.size luck.deep shape b m.alive with
      | .ok alive => .next { m with alive := alive }
      | .bad => .error
      | .deep => .stop
  | .change a =>
    match m.target a with
    | some b =>
      match freeAll (fun _ alive => .ok alive) ((m.cells b 0).filter luck.goes) m.alive with
      | .ok alive =>
        .next
          { m with
            alive := fun x => decide (x ∈ newKids m.next luck.count) || alive x
            cells := fun y j =>
              if y = b ∧ j = 0 then
                newKids m.next luck.count ++ (m.cells b 0).filter (fun x => !luck.goes x)
              else if y ∈ newKids m.next luck.count then []
              else m.cells y j
            size := fun y => if y ∈ newKids m.next luck.count then 0 else m.size y
            next := m.next + 1 }
      | _ => .error
    | none => .error
  | .lock _ _ => .next m
  | .bare a i =>
    match m.part a i with
    | some b =>
      match m.cells b i with
      | [] => .next m
      | _ :: _ => .stop
    | none => .error
  | .last r a i others =>
    match m.part a i with
    | some b =>
      match m.cells b i with
      | x :: _ => .next (m.set r (.ptr x))
      | [] => if others.any (fun j => !(m.cells b j).isEmpty) then .stop else .error
    | none => .error

inductive Outcome where
  /-- The program touched a block that is not alive, or freed one twice. -/
  | error
  | stopped
  | done (m : Machine)

/-- Runs the acts. Each act gets its own luck. -/
def run (luck : Nat → Luck) : List Act → Machine → Outcome
  | [], m => .done m
  | a :: rest, m =>
    match m.step (luck 0) a with
    | .next after => run (fun i => luck (i + 1)) rest after
    | .stop => .stopped
    | .error => .error

/-- No memory error on the way and no block left alive at the end. -/
def Outcome.Clean : Outcome → Prop
  | .error => False
  | .stopped => True
  | .done m => ∀ x, m.alive x = false

end Tz.Ledger
