import Tz.Ledger.Machine

/-!
The check of the ledger: what it must know of every register and of every block to be sure
that the machine makes no memory error.

It knows a block by a number only if the function made it or got it as its own or for a
time: such a block is a root, and the value of the root is the block with all it owns, down
to the depth its shape says. The check numbers its roots as it likes; the numbers are not
the names of the machine. The blocks inside a value are not known one by one. Of a register
the check knows one of these: it holds nothing, it holds a number, it points at a root, it
points at a block inside the value of one of some roots, or it points at something that may
be freed already.

A part that looks holds addresses of blocks of somebody else. Of a root the check knows
which roots the looks held anywhere in its value look into. Whatever the check does not
know, it refuses.
-/

namespace Tz.Ledger

inductive Seen where
  | null
  /-- A number that is not nothing. -/
  | plain
  | root (n : Nat)
  /-- A block of this shape inside the value of one of the roots: the root itself or
  something it owns. It lives while the roots live and are not changed. -/
  | item (tops : List Nat) (shape : Shape)
  /-- Nothing, or such a block: what a field that may be nothing was read as. -/
  | loose (tops : List Nat) (shape : Shape)
  /-- An address of something that may be freed. Nothing may be done through it. -/
  | gone
  deriving DecidableEq, Repr

structure Root where
  alive : Bool
  shape : Shape
  /-- The roots the looks held in the value look into. -/
  srcs : List Nat := []
  /-- One of those roots was changed: the looks held in the value may point at freed
  memory. -/
  stale : Bool := false
  /-- The block belongs to the caller: the function may not free it or give it away. -/
  lent : Bool := false
  /-- The value may only be read: the function may not change it. -/
  frozen : Bool := false
  /-- The block is the value of this parameter of the function. -/
  param : Option Nat := none
  /-- The parts of the block that hold nothing for sure: it was just made. -/
  empty : List Nat := []
  /-- The parts of the block that hold something for sure: the code has tested it. -/
  full : List Nat := []
  deriving Repr

/-- What else the check knows of the value in a register. -/
structure Note where
  /-- `(n, i)`: the block the register points at is what the part `i` of the block of the
  root `n` owns, or is under it. -/
  way : Option (Nat × Nat) := none
  /-- `(n, i)`: the register was read from the part `i` of the block of the root `n`, and
  holds nothing only when that part holds nothing. -/
  came : Option (Nat × Nat) := none
  deriving DecidableEq, Repr

/-- The note without what it says of the roots `lost` names. -/
def Note.without (note : Note) (lost : Nat → Nat → Bool) : Note :=
  { way :=
      match note.way with
      | some (n, i) => if lost n i then none else some (n, i)
      | none => none
    came :=
      match note.came with
      | some (n, i) => if lost n i then none else some (n, i)
      | none => none }

/-- The looks held in the value look into the root `n`, which was changed: they are not to
be read any more. -/
def Root.marked (root : Root) (n : Nat) : Root :=
  if n ∈ root.srcs then { root with stale := true } else root

/-- The value holds one more look, into the roots `tops`, in its part `i`. -/
def Root.looking (root : Root) (tops : List Nat) (i : Nat) : Root :=
  { root with srcs := tops ++ root.srcs, empty := root.empty.filter (· != i) }

/-- The root `k` became a part of the root `n`. -/
def rename (k n j : Nat) : Nat :=
  if j = k then n else j

/-- The two are ways into the value of the root `n` through two parts of its block. -/
def parted (n : Nat) : Option (Nat × Nat) → Option (Nat × Nat) → Bool
  | some (k, i), some (l, j) => k == n && l == n && i != j
  | _, _ => false

/-- The pair speaks of the root `n`. -/
def within (n : Nat) : Option (Nat × Nat) → Bool
  | some (k, _) => k == n
  | none => false

structure Check where
  seen : Nat → Seen
  /-- `none`: no block with this number is known, or the block became a part of another
  value. -/
  root : Nat → Option Root
  next : Nat
  /-- The register holds a look that was read through fixed parts only, from a whole
  value: the block it points at stays where it is for as long as that value lives. -/
  firm : Nat → Bool := fun _ => false
  note : Nat → Note := fun _ => {}

namespace Check

def initial : Check :=
  { seen := fun _ => .null, root := fun _ => none, next := 0 }

def set (c : Check) (r : Nat) (s : Seen) : Check :=
  { c with
    seen := fun x => if x = r then s else c.seen x
    firm := fun x => if x = r then false else c.firm x
    note := fun x => if x = r then {} else c.note x }

/-- The register is noted as holding a look read through fixed parts only, or not. -/
def noted (c : Check) (r : Nat) (firm : Bool) : Check :=
  { c with firm := fun x => if x = r then firm else c.firm x }

/-- What else is known of the value in the register. -/
def remarked (c : Check) (r : Nat) (note : Note) : Check :=
  { c with note := fun x => if x = r then note else c.note x }

def put (c : Check) (n : Nat) (root : Root) : Check :=
  { c with root := fun k => if k = n then some root else c.root k }

/-- The alive root a register points at. -/
def owner (c : Check) (r : Nat) : Option (Nat × Root) :=
  match c.seen r with
  | .root n =>
    match c.root n with
    | some root => if root.alive then some (n, root) else none
    | none => none
  | _ => none

/-- The alive root a register points at, when it is the function's own to free or give. -/
def mine (c : Check) (r : Nat) : Option (Nat × Root) :=
  match c.owner r with
  | some (n, root) => if root.lent then none else some (n, root)
  | none => none

/-- The alive root a register points at, when the function may change it. -/
def soft (c : Check) (r : Nat) : Option (Nat × Root) :=
  match c.owner r with
  | some (n, root) => if root.frozen then none else some (n, root)
  | none => none

/-- The root is known and alive. -/
def live (c : Check) (n : Nat) : Bool :=
  match c.root n with
  | some root => root.alive
  | none => false

/-- What a register points at that may be read: a block of this shape inside the value of
one of these roots, all of them alive. -/
def node (c : Check) (r : Nat) : Option (List Nat × Shape) :=
  match c.seen r with
  | .root n =>
    match c.root n with
    | some root => if root.alive then some ([n], root.shape) else none
    | none => none
  | .item tops shape => if tops.all c.live then some (tops, shape) else none
  | _ => none

/-- What a register points at that may be changed: a block of this shape inside the value
of one alive root that is not frozen. -/
def inner (c : Check) (r : Nat) : Option (Nat × Root × Shape) :=
  match c.seen r with
  | .root n =>
    match c.root n with
    | some root => if root.alive && !root.frozen then some (n, root, root.shape) else none
    | none => none
  | .item [n] shape =>
    match c.root n with
    | some root => if root.alive && !root.frozen then some (n, root, shape) else none
    | none => none
  | _ => none

/-- The looks held in the value of the root can be read: the root is alive, none of the
roots they look into was changed, and all of those are alive. -/
def clear (c : Check) (t : Nat) : Bool :=
  match c.root t with
  | some root => root.alive && !root.stale && root.srcs.all c.live
  | none => false

/-- What the looks held in the values of these roots look into, when they can be read. -/
def views (c : Check) (tops : List Nat) : Option (List Nat) :=
  if tops.all c.clear then
    some (tops.flatMap fun t =>
      match c.root t with
      | some root => root.srcs
      | none => [])
  else none

/-- What a cell of the part `i` of the block the register points at points at. -/
def reach (c : Check) (a i : Nat) : Option (List Nat × Shape) :=
  match c.node a with
  | some (tops, shape) =>
    match shape.part i with
    | some (.own s) => some (tops, s)
    | some (.look s) => (c.views tops).map fun srcs => (srcs, s)
    | none => none
  | none => none

/-- The part `i` of the block the register points at holds nothing for sure: the register
points at a whole value of the function's own or lent for a change, and the check still
holds the part for empty. -/
def bare (c : Check) (a i : Nat) : Bool :=
  match c.owner a with
  | some (_, root) => !root.frozen && root.empty.contains i && (root.shape.part i).isSome
  | none => false

/-- What is read from the part `i` of the block the register points at is read through
fixed parts only: the part is fixed, and the register points at a whole value or holds
such a look itself. -/
def steady (c : Check) (a i : Nat) : Bool :=
  match c.seen a with
  | .root n =>
    match c.root n with
    | some root => root.shape.fixed i
    | none => false
  | .item _ shape => c.firm a && shape.fixed i
  | _ => false

/-- The way, when it is into the value of a root the function may change. -/
def softWay (c : Check) : Option (Nat × Nat) → Option (Nat × Nat)
  | some (n, i) =>
    match c.root n with
    | some root => if root.frozen then none else some (n, i)
    | none => none
  | none => none

/-- What the part `i` of the block the register points at owns is what this part of the
block of a root owns, or is under it. It is noted only of roots the function may change:
what may only be read is not changed anyway. -/
def wayAt (c : Check) (a i : Nat) : Option (Nat × Nat) :=
  match c.seen a with
  | .root n =>
    match c.root n with
    | some root =>
      match root.shape.part i with
      | some (.own _) => if root.frozen then none else some (n, i)
      | _ => none
    | none => none
  | .item _ shape =>
    match shape.part i with
    | some (.own _) => c.softWay (c.note a).way
    | _ => none
  | _ => none

/-- The part `i` of the block the register points at is this part of the block of a root:
the register points at a whole value. -/
def cameAt (c : Check) (a i : Nat) : Option (Nat × Nat) :=
  match c.owner a with
  | some (n, _) => some (n, i)
  | none => none

/-- The part `i` of the block the register points at holds something for sure. -/
def brims (c : Check) (a i : Nat) : Bool :=
  match c.owner a with
  | some (_, root) => root.full.contains i
  | none => false

/-- When something is taken out of the part `i` of the block the register points at, inside
the value of the root `n`, the part `j` of the block of the root keeps what it holds. -/
def spared (c : Check) (n a i j : Nat) : Bool :=
  match c.seen a with
  | .root _ => i != j
  | .item _ _ => within n (c.note a).way
  | _ => false

/-- A new alive root; the register points at it. -/
def grown (c : Check) (r : Nat) (shape : Shape) (empty : List Nat) : Check :=
  { seen := fun x => if x = r then .root c.next else c.seen x
    root := fun k =>
      if k = c.next then some { alive := true, shape := shape, empty := empty } else c.root k
    next := c.next + 1
    firm := fun x => if x = r then false else c.firm x
    note := fun x => if x = r then {} else c.note x }

/-- The root `k`, a value of the shape `s`, becomes a part of the value of the root `n`: it
is not known alone any more. What pointed at it or into it points into the value of `n`
now, and the looks it holds are held by `n`. -/
def pushed (c : Check) (n k i : Nat) (s : Shape) (one : Root) : Check :=
  { c with
    seen := fun x =>
      match c.seen x with
      | .root j => if j = k then .item [n] s else .root j
      | .item tops t => .item (tops.map (rename k n)) t
      | .loose tops t => .loose (tops.map (rename k n)) t
      | other => other
    root := fun j =>
      if j = k then none
      else
        (c.root j).map fun root =>
          if j = n then
            { root with
              srcs := (root.srcs ++ one.srcs).map (rename k n)
              stale := root.stale || one.stale
              empty := root.empty.filter (· != i) }
          else { root with srcs := root.srcs.map (rename k n) }
    firm := fun x =>
      match c.seen x with
      | .root j => if j = k then false else c.firm x
      | .item tops _ => if k ∈ tops then false else c.firm x
      | .loose tops _ => if k ∈ tops then false else c.firm x
      | _ => c.firm x
    note := fun x => (c.note x).without fun j _ => j == k }

/-- The value of the root `n` may have lost blocks: what pointed into it may point at
freed memory, and so may the looks into it that other values hold. The registers `keep`
names are left as they are: those that hold a look through fixed parts only, when the
block that is lost was not in a fixed part. The parts `spares` names of the block of the
root hold what they held, and the ways the registers `sides` names go are the ways they
went. -/
def changed (c : Check) (n : Nat) (keep : Nat → Bool := fun _ => false)
    (spares sides : Nat → Bool := fun _ => false) : Check :=
  { c with
    seen := fun x =>
      match c.seen x with
      | .item tops t => if n ∈ tops ∧ keep x = false then .gone else .item tops t
      | .loose tops t => if n ∈ tops ∧ keep x = false then .gone else .loose tops t
      | other => other
    root := fun j =>
      (c.root j).map fun root =>
        if j = n then { root.marked n with empty := [], full := root.full.filter spares }
        else root.marked n
    note := fun x =>
      { way := if sides x then (c.note x).way else ((c.note x).without fun j _ => j == n).way
        came := ((c.note x).without fun j i => j == n && !spares i).came } }

/-- A look was taken out of the value of the root `n`: only the parts `spares` names of its
block hold something still for sure. -/
def drained (c : Check) (n : Nat) (spares : Nat → Bool) : Check :=
  { c with
    root := fun j =>
      (c.root j).map fun root =>
        if j = n then { root with full := root.full.filter spares } else root
    note := fun x =>
      { way := (c.note x).way
        came := ((c.note x).without fun j i => j == n && !spares i).came } }

/-- Other parts are known to hold something, and other things are noted. -/
def refilled (c : Check) (full : Nat → List Nat → List Nat) (note : Nat → Note) : Check :=
  { c with
    root := fun j => (c.root j).map fun root => { root with full := full j root.full }
    note := note }

/-- The register holds an address for sure: the part it was read from holds something. -/
def filled (c : Check) (r : Nat) (tops : List Nat) (s : Shape) : Check :=
  (((c.set r (.item tops s)).noted r (c.firm r)).remarked r (c.note r)).refilled
    (fun n full =>
      match (c.note r).came with
      | some (k, i) => if n = k then i :: full else full
      | none => full)
    (((c.set r (.item tops s)).noted r (c.firm r)).remarked r (c.note r)).note

/-- The value of the root `n`, which is the function's own, is locked: every owning part of
its block is fixed from now on. The block is of another shape now, so what pointed into the
value is not known any more, and the looks into it that other values hold are not to be
read. -/
def locked (c : Check) (n : Nat) (root : Root) (shape : Shape) : Check :=
  (c.changed n).put n
    { alive := true, shape := shape, srcs := root.srcs
      stale := root.stale || root.srcs.contains n }

/-- The look the register holds is at a block of another shape than `s`, and of a shape
that cannot be under a block of the shape `s`: the block is not a block of the shape `s`
taken out of a value, and is not under one. -/
def apart (c : Check) (s : Shape) (q : Nat) : Bool :=
  match c.seen q with
  | .item _ u => u != s && !s.holds u
  | .loose _ u => u != s && !s.holds u
  | _ => false

/-- The register `q` points beside what is taken out of the part `i` of the block the
register `a` points at: it is that register itself, or it was reached through another part
of the block of the root. -/
def beside (c : Check) (n a i q : Nat) : Bool :=
  q == a || parted n (c.wayAt a i) (c.note q).way

/-- The register holds a look into values that are all alive. -/
def lively (c : Check) (q : Nat) : Bool :=
  match c.seen q with
  | .item tops _ => tops.all fun t => ((c.root t).map (·.alive)).getD false
  | .loose tops _ => tops.all fun t => ((c.root t).map (·.alive)).getD false
  | _ => false

/-- The way the register `q` goes is not touched when a block of the shape `s` is taken out
of the part `i` of the block the register `a` points at: the register points beside it, or
at a block of a shape that cannot be the block taken nor under it. -/
def wayward (c : Check) (s : Shape) (n a i q : Nat) : Bool :=
  (c.apart s q && c.lively q) || c.beside n a i q

/-- A block taken out of the value of the root `n` is a root of its own: a value of the
shape `s` that holds the looks the value of `n` held. -/
def taken (c : Check) (r n : Nat) (list : Root) (s : Shape) : Check :=
  { seen := fun x => if x = r then .root c.next else c.seen x
    root := fun k =>
      if k = c.next then
        some
          { alive := true, shape := s, srcs := list.srcs
            stale := list.stale || list.srcs.contains n }
      else c.root k
    next := c.next + 1
    firm := fun x => if x = r then false else c.firm x
    note := fun x => if x = r then {} else c.note x }

/-- The part `i` of the block of the root `n` holds nothing. -/
def bared (c : Check) (n : Nat) (root : Root) (i : Nat) : Check :=
  c.put n { root with empty := i :: root.empty }

/-- A part that is fixed gets a block only while the check holds it for empty, and only in
a whole value: so a field that is written once is filled when its object is made. -/
def fills (c : Check) (a : Nat) (list : Root) (shape : Shape) (i : Nat) : Bool :=
  !shape.fixed i ||
    match c.seen a with
    | .root _ => list.empty.contains i
    | _ => false


/-- An address is added to the part `i` of the block `a` points at: a root of the
function's own that becomes a part of the value, or a look. -/
def added (c : Check) (a i v : Nat) : Option Check :=
  match c.inner a with
  | some (n, list, shape) =>
    match shape.part i with
    | some (.own s) =>
      match c.mine v with
      | some (k, one) =>
        if k != n && one.shape == s && c.fills a list shape i then
          some (c.pushed n k i s one)
        else none
      | none => none
    | some (.look s) =>
      match c.node v with
      | some (tops, t) =>
        if t == s then some (c.put n (list.looking tops i)) else none
      | none => none
    | none => none
  | none => none

/-- The part `i` of the whole value the register points at is known to hold something. -/
def brim (c : Check) (a i : Nat) : Check :=
  match c.owner a with
  | some (n, _) => c.refilled (fun j full => if j = n then i :: full else full) c.note
  | none => c

/-- The part `i` of the block the register points at is the part of the last class the
block may be of: every other part that stands for a class is among `others`. -/
def lone (c : Check) (a i : Nat) (others : List Nat) : Bool :=
  match c.node a with
  | some (_, shape) =>
    shape.picked i &&
      (List.range shape.width).all fun j => !shape.picked j || j == i || others.contains j
  | none => false

/-- The block may be held for a block of the shape from now on: the shape names the parts
the locked block has, and when it says the block is of one of several classes, one of the
parts that stand for a class holds something. -/
def locks (root : Root) (shape : Shape) : Bool :=
  shape.flat.plainIn == root.shape.locked.plainIn &&
    (!shape.choice || root.full.any shape.picked)

/-- One act. `none`: the ledger refuses the function. -/
def step (c : Check) : Act → Option Check
  | .make r shape =>
    if shape.choice then none else some (c.grown r shape (List.range shape.width))
  | .made r => some (c.grown r (.list .leaf) [])
  | .copy r s => some (((c.set r (c.seen s)).noted r (c.firm s)).remarked r (c.note s))
  | .clear r => some (c.set r .null)
  | .mark r => some (c.set r .plain)
  | .read r =>
    match c.node r with
    | some _ => some c
    | none => none
  | .peek r =>
    match c.seen r with
    | .null => some c
    | .plain => some c
    | .loose tops _ => if tops.all c.live then some c else none
    | _ =>
      match c.node r with
      | some _ => some c
      | none => none
  | .readAll a i =>
    match c.reach a i with
    | some _ => some c
    | none => none
  | .item r a i =>
    match c.reach a i with
    | some (tops, s) =>
      some (((c.set r (.item tops s)).noted r (c.steady a i)).remarked r
        { way := c.wayAt a i })
    | none => none
  | .field r a i =>
    if c.bare a i then some (c.set r .null)
    else
      match c.reach a i with
      | some (tops, s) =>
        some (((c.set r (if c.brims a i then .item tops s else .loose tops s)).noted r
          (c.steady a i)).remarked r { way := c.wayAt a i, came := c.cameAt a i })
      | none => none
  | .push a i v => (c.added a i v).map (·.brim a i)
  | .store a i v =>
    match c.owner a with
    | some (_, root) =>
      if !root.frozen && root.empty.contains i && (root.shape.part i).isSome then
        match c.seen v with
        | .null => some c
        | _ => (c.added a i v).map (·.brim a i)
      else none
    | none => none
  | .take r a i =>
    match c.inner a with
    | some (n, list, shape) =>
      match shape.part i with
      | some (.own s) =>
        if shape.picked i then none
        else if shape.fixed i then
          if list.lent then none
          else
            some ((c.changed n (c.beside n a i) (c.spared n a i) (c.beside n a i)).taken r n list s)
        else
          some ((c.changed n (fun q => c.firm q || c.apart s q || c.beside n a i q)
            (c.spared n a i) (c.wayward s n a i)).taken r n list s)
      | some (.look s) =>
        match c.views [n] with
        | some srcs => some ((c.drained n (c.spared n a i)).set r (.item srcs s))
        | none => some ((c.drained n (c.spared n a i)).set r .gone)
      | none => none
    | none => none
  | .drop a shape =>
    match c.mine a with
    | some (n, root) =>
      if root.shape == shape then some (c.put n { root with alive := false }) else none
    | none => none
  | .dropIf a shape =>
    match c.seen a with
    | .null => some c
    | _ =>
      match c.mine a with
      | some (n, root) =>
        if root.shape == shape then some (c.put n { root with alive := false }) else none
      | none => none
  | .change a =>
    match c.soft a with
    | some (n, root) => if root.shape == .list .leaf then some (c.changed n) else none
    | none => none
  | .lock a shape =>
    match c.mine a with
    | some (n, root) =>
      if locks root shape then some (c.locked n root shape) else none
    | none => none
  | .bare a i =>
    match c.reach a i with
    | some _ =>
      match c.owner a with
      | some (n, root) => some (c.bared n root i)
      | none => some c
    | none => none
  | .last r a i others =>
    match c.reach a i with
    | some (tops, s) =>
      if c.lone a i others then
        some (((c.set r (.item tops s)).noted r (c.steady a i)).remarked r
          { way := c.wayAt a i })
      else none
    | none => none

def run (c : Check) : List Act → Option Check
  | [] => some c
  | a :: rest => (c.step a).bind fun after => after.run rest

/-- Every block the function knew is freed or given away, but what it was lent. -/
def settled (c : Check) : Bool :=
  (List.range c.next).all fun n =>
    match c.root n with
    | some root => !root.alive || root.lent
    | none => true

end Check

/-- The ledger lets the function pass. -/
def accepts (acts : List Act) : Bool :=
  match Check.initial.run acts with
  | some c => c.settled
  | none => false

end Tz.Ledger
