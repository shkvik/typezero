import Tz.Ledger.Check

/-!
What the check knows of a function it calls: its signature. Of each parameter the signature
says how the value is passed and what shape it has, and of the result whether there is one.

A call is judged by the signature alone. The body of the callee is judged apart, against
the same signature.
-/

namespace Tz.Ledger

/-- How a value is passed to a function. -/
inductive Pass where
  /-- The callee takes the value: it frees it, keeps it or gives it back. -/
  | own
  /-- The callee may change the value and must leave it alive. -/
  | lent
  /-- The callee may only read the value. -/
  | read
  deriving DecidableEq, Repr

structure Param where
  pass : Pass
  /-- The shape of the value. -/
  shape : Shape
  /-- The caller may pass nothing for it. -/
  nullable : Bool := false
  /-- The parameters the looks held in the value look into. -/
  into : List Nat := []
  deriving DecidableEq, Repr

/-- What a function gives back. -/
inductive Gives where
  | nothing
  /-- A new value of the caller's own, of this shape; the looks it holds look into the
  values of these parameters. -/
  | fresh (shape : Shape) (into : List Nat)
  /-- The very value of a parameter: a look at what the caller passed. -/
  | look (param : Nat)
  /-- A look at a block of this shape inside the value of a parameter. -/
  | item (param : Nat) (shape : Shape)
  deriving DecidableEq, Repr

/-- The shape of the new value and where its looks look, when the function gives one
back. -/
def Gives.fresh? : Gives → Option (Shape × List Nat)
  | .fresh shape into => some (shape, into)
  | _ => none

structure Signature where
  params : List Param
  gives : Gives
  /-- The function may give back nothing where it says it gives something. -/
  orNothing : Bool := false
  deriving DecidableEq, Repr

namespace Check

/-- The function may pass the root so: what is not its own it cannot give, and what it may
only read it cannot lend for a change. -/
def passable (root : Root) : Pass → Bool
  | .own => !root.lent
  | .lent => !root.frozen
  | .read => true

/-- A value that holds looks is passed only to be read or to be taken, and only while its
looks can be read. -/
def viewable (root : Root) (param : Param) : Bool :=
  !param.shape.hasLooks || (param.pass != .lent && !root.stale)

/-- The alive root a register points at, when the root is of the shape the parameter wants
and the function may pass it so. -/
def held (c : Check) (param : Param) (r : Nat) : Option (Option Nat) :=
  match c.owner r with
  | some (n, root) =>
    if root.shape == param.shape && passable root param.pass && viewable root param then
      some (some n)
    else none
  | none => none

/-- What an argument is: the alive root it points at (`some (some n)`); nothing, when the
register holds nothing and the parameter may be nothing (`some none`). `none`: refused. -/
def argument (c : Check) (param : Param) (r : Nat) : Option (Option Nat) :=
  match c.seen r with
  | .null => if param.nullable then some none else none
  | _ => c.held param r

def arguments (c : Check) : List Param → List Nat → Option (List (Option Nat))
  | [], [] => some []
  | param :: params, r :: rest =>
    match c.argument param r, c.arguments params rest with
    | some slot, some more => some (slot :: more)
    | _, _ => none
  | _, _ => none

/-- No root is passed twice. -/
def distinct : List (Option Nat) → Bool
  | [] => true
  | none :: rest => distinct rest
  | some n :: rest => !rest.contains (some n) && distinct rest

/-- The looks held in a value that is passed look only into what is passed for the
parameters the signature names. -/
def sourced (c : Check) (all : List (Option Nat)) : List (Option Nat) → List Param → Bool
  | some n :: roots, param :: params =>
    (!param.shape.hasLooks ||
      match c.root n with
      | some root => root.srcs.all fun s => param.into.any fun i => all[i]? == some (some s)
      | none => false) && sourced c all roots params
  | none :: roots, _ :: params => sourced c all roots params
  | _, _ => true

/-- How a root is passed in the call, if it is passed. -/
def passed : List (Option Nat) → List Param → Nat → Option Param
  | some n :: roots, param :: params, k =>
    if n = k then some param else passed roots params k
  | none :: roots, _ :: params, k => passed roots params k
  | _, _, _ => none

/-- The root is given away in the call. -/
def given (roots : List (Option Nat)) (params : List Param) (k : Nat) : Bool :=
  match passed roots params k with
  | some param => param.pass == .own
  | none => false

/-- The value of the root may have lost blocks after the call: the root is given away, or
it is lent for a change and owns something. -/
def shaken (roots : List (Option Nat)) (params : List Param) (k : Nat) : Bool :=
  match passed roots params k with
  | some param => param.pass == .own || (param.pass == .lent && param.shape.owns)
  | none => false

/-- The root is handed to the callee to change or to keep: what the caller knew to be
empty in it may be filled. -/
def handed (roots : List (Option Nat)) (params : List Param) (k : Nat) : Bool :=
  match passed roots params k with
  | some param => param.pass != .read
  | none => false

/-- The state after a call, but for the result. A root that was given away is not known
any more, and what pointed at it points at something that may be freed. What pointed into
a value the callee may have changed does so too, and the looks into such a value are not to
be read. -/
def called (c : Check) (roots : List (Option Nat)) (params : List Param) : Check :=
  { c with
    seen := fun r =>
      match c.seen r with
      | .root k => if given roots params k then .gone else .root k
      | .item tops s => if tops.any (shaken roots params) then .gone else .item tops s
      | .loose tops s => if tops.any (shaken roots params) then .gone else .loose tops s
      | other => other
    root := fun k =>
      if given roots params k then none
      else (c.root k).map fun root =>
        { root with
          stale := root.stale || root.srcs.any (shaken roots params)
          empty := if handed roots params k then [] else root.empty } }

/-- The roots that are passed for the parameters of the list. -/
def sources (roots : List (Option Nat)) (into : List Nat) : List Nat :=
  into.filterMap fun i => roots.getD i none

/-- The result of a call goes into a register: a new root of the caller's own when the
callee gives a value back, and something not to be used when it gives nothing. -/
def answered (c : Check) (into : Nat) (gives : Option (Shape × List Nat)) : Check :=
  { seen := fun x =>
      if x = into then
        match gives with
        | some _ => .root c.next
        | none => .gone
      else c.seen x
    root := fun k =>
      if k = c.next then
        gives.map fun form => { alive := true, shape := form.1, srcs := form.2 }
      else c.root k
    next := c.next + 1 }

/-- The state after a call with its result. When the callee gives back a look, the
register points at the root that was passed, or into its value. -/
def replied (c : Check) (roots : List (Option Nat)) (params : List Param) (into : Nat) :
    Gives → Option Check
  | .look i =>
    match roots[i]? with
    | some (some n) => some (((c.called roots params).answered into none).set into (.root n))
    | _ => none
  | .item i shape =>
    match roots[i]? with
    | some (some n) =>
      some (((c.called roots params).answered into none).set into (.item [n] shape))
    | _ => none
  | .fresh shape names =>
    some ((c.called roots params).answered into (some (shape, sources roots names)))
  | .nothing => some ((c.called roots params).answered into none)

/-- A call by the signature, when every argument is a whole value. `none`: the ledger
refuses the function. -/
def callFlat (c : Check) (sig : Signature) (args : List Nat) (into : Nat) : Option Check :=
  match c.arguments sig.params args with
  | some roots =>
    if distinct roots && c.sourced roots roots sig.params then
      c.replied roots sig.params into sig.gives
    else none
  | none => none

/-- The state after a call that gave back nothing where the signature lets it: the result
register holds nothing. -/
def callNothingFlat (c : Check) (sig : Signature) (args : List Nat) (into : Nat) : Option Check :=
  if sig.orNothing then
    match c.arguments sig.params args with
    | some roots =>
      if distinct roots && c.sourced roots roots sig.params then
        some (((c.called roots sig.params).answered into none).set into .null)
      else none
    | none => none
  else none

/-- The root is alive and no argument of the call is it: the callee cannot reach its
value, which is after the call what it was before. -/
def calm (c : Check) (args : List Nat) (k : Nat) : Bool :=
  c.live k && !args.any fun a => c.seen a == .root k

/-- What the looks held in the values of these roots look into. -/
def lookedBy (c : Check) (tops : List Nat) : List Nat :=
  tops.flatMap fun t =>
    match c.root t with
    | some root => root.srcs
    | none => []

/-- The looks held in the values of these roots are not all to be read, or some of them
look into these very values. -/
def dim (c : Check) (tops : List Nat) : Bool :=
  tops.any fun t =>
    match c.root t with
    | some root => root.stale || root.srcs.any tops.contains
    | none => true

/-- The register `r` points at a block of the shape `s` inside the value of one of the
roots `tops`, and the block is passed to a callee to be read. While the call is judged the
check holds the block for a root of its own, lent to it to be read, and knows nothing of
the values the block may be a part of: nothing can be done with them in the call. -/
def focused (c : Check) (r : Nat) (tops : List Nat) (s : Shape) : Check :=
  { seen := fun x =>
      if x = r then .root c.next
      else
        match c.seen x with
        | .root k => if tops.contains k then .gone else .root k
        | .item names u => if names.any tops.contains then .gone else .item names u
        | .loose names u => if names.any tops.contains then .gone else .loose names u
        | other => other
    root := fun k =>
      if k = c.next then
        some
          { alive := true, shape := s, lent := true, frozen := true
            srcs := c.lookedBy tops, stale := c.dim tops }
      else if tops.contains k then none
      else
        (c.root k).map fun root =>
          if root.srcs.any tops.contains then { root with stale := true } else root
    next := c.next + 1 }

/-- The root is one of `tops`, or it is calm in the call. -/
def still (c : Check) (tops args : List Nat) (k : Nat) : Bool :=
  tops.contains k || c.calm args k

/-- The root is known after the call as it was known before it: it is one of `tops`, or
it is calm and the looks its value holds look into what is still. -/
def restored (c : Check) (tops args : List Nat) (k : Nat) : Bool :=
  tops.contains k ||
    (c.calm args k &&
      match c.root k with
      | some root => root.srcs.all (c.still tops args)
      | none => false)

/-- The roots that stand for a root of the state the call was judged in: the roots `tops`
for the root the block was held for. -/
def unnamed (c : Check) (tops : List Nat) (j : Nat) : List Nat :=
  if j = c.next then tops else [j]

/-- What the state the call was judged in says of a register, said of the state of the
caller. -/
def retold (c : Check) (tops : List Nat) (s : Shape) : Seen → Seen
  | .root j => if j = c.next then .item tops s else if tops.contains j then .gone else .root j
  | .item names u =>
    if names.any tops.contains then .gone else .item (names.flatMap (c.unnamed tops)) u
  | .loose names u =>
    if names.any tops.contains then .gone else .loose (names.flatMap (c.unnamed tops)) u
  | other => other

/-- The state of the caller after a call that was judged with a block held for a root:
the roots `tops` and what looks into them are what they were before the call, and the rest
is what the judged call left. `c` is the state before the call. -/
def unfocused (c : Check) (tops : List Nat) (s : Shape) (args : List Nat) (into : Nat)
    (after : Check) : Check :=
  { seen := fun x =>
      if x = into then c.retold tops s (after.seen x)
      else
        match c.seen x with
        | .root k => if tops.contains k then .root k else c.retold tops s (after.seen x)
        | .item names u =>
          if names.any tops.contains then
            if names.all (c.still tops args) then .item names u else .gone
          else c.retold tops s (after.seen x)
        | .loose names u =>
          if names.any tops.contains then
            if names.all (c.still tops args) then .loose names u else .gone
          else c.retold tops s (after.seen x)
        | _ => c.retold tops s (after.seen x)
    root := fun k =>
      if c.restored tops args k then
        (c.root k).map fun root =>
          { root with stale := root.stale || !root.srcs.all (c.still tops args) }
      else if k = c.next then none
      else
        (after.root k).map fun root =>
          { root with
            srcs := root.srcs.flatMap (c.unnamed tops)
            stale := root.stale || root.srcs.any tops.contains }
    next := after.next }

/-- The register is passed only to be read. -/
def readOnly (params : List Param) (args : List Nat) (r : Nat) : Bool :=
  (params.zip args).all fun pair => pair.2 != r || pair.1.pass == .read

/-- A call judged with every argument that is a block inside a value held for a root: the
registers of `left` are looked at one by one, and `flat` judges the call when all of them
are whole values. -/
def zoomed (params : List Param) (args : List Nat) (into : Nat) (flat : Check → Option Check) :
    List Nat → Check → Option Check
  | [], c => flat c
  | r :: left, c =>
    match c.seen r with
    | .item tops s =>
      if tops.all c.live && readOnly params args r then
        (zoomed params args into flat left (c.focused r tops s)).map
          (c.unfocused tops s args into)
      else zoomed params args into flat left c
    | _ => zoomed params args into flat left c

/-- A call by the signature. An argument is a whole value, or a block inside a value that
is passed to be read. `none`: the ledger refuses the function. -/
def call (c : Check) (sig : Signature) (args : List Nat) (into : Nat) : Option Check :=
  zoomed sig.params args into (fun inner => inner.callFlat sig args into) args c

/-- The state after a call that gave back nothing where the signature lets it. -/
def callNothing (c : Check) (sig : Signature) (args : List Nat) (into : Nat) : Option Check :=
  zoomed sig.params args into (fun inner => inner.callNothingFlat sig args into) args c

/-- The root is the value of this parameter. -/
def isParam (c : Check) (n i : Nat) : Bool :=
  match c.root n with
  | some root => root.param == some i
  | none => false

/-- The function may return: everything is freed but what it was lent and what it gives
back, and what it gives back is in the register `out`, a root of its own of the shape the
signature says, whose looks can be read and look into the parameters the signature
names. -/
def finished (gives : Option (Shape × List Nat)) (out : Nat) (c : Check) : Bool :=
  match gives with
  | none => c.settled
  | some (shape, names) =>
    match c.mine out with
    | some (n, root) =>
      root.shape == shape &&
        (!shape.hasLooks ||
          (!root.stale &&
            root.srcs.all fun s => c.live s && names.any fun i => c.isParam s i)) &&
        (List.range c.next).all fun k =>
          k == n ||
            match c.root k with
            | some other => !other.alive || other.lent
            | none => true
    | none => false

/-- The function may return what its signature says: besides `finished`, a look that is
given back is in the result register, and it is the parameter the signature names or a
block inside its value. -/
def returns (gives : Gives) (out : Nat) (c : Check) : Bool :=
  finished gives.fresh? out c &&
    match gives with
    | .look i =>
      match c.seen out with
      | .root n => c.isParam n i
      | _ => false
    | .item i shape =>
      match c.seen out with
      | .item tops s => s == shape && tops.all fun t => c.live t && c.isParam t i
      | _ => false
    | _ => true

/-- The function may return: what its signature says, or nothing in the result register
with everything freed, when the signature lets it give nothing. -/
def returnsOf (sig : Signature) (out : Nat) (c : Check) : Bool :=
  returns sig.gives out c || (sig.orNothing && c.seen out == .null && c.settled)

end Check

end Tz.Ledger
