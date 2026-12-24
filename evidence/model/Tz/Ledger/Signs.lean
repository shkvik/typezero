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
  /-- The value is passed with every part of its block empty: an object that was just made
  and is given to the function that fills it. -/
  fresh : Bool := false
  deriving DecidableEq, Repr

/-- What a function gives back. -/
inductive Gives where
  | nothing
  /-- A new value of the caller's own, of this shape; the looks it holds look into the
  values of these parameters. -/
  | fresh (shape : Shape) (into : List Nat)
  /-- The very value of a parameter: a look at what the caller passed. -/
  | look (param : Nat)
  /-- A look at a block of this shape inside the value of one of these parameters, or at
  such a value itself. -/
  | item (params : List Nat) (shape : Shape)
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

/-- A value that is passed as just made has every part of its block empty. -/
def hollow (root : Root) (param : Param) : Bool :=
  !param.fresh || (List.range param.shape.width).all root.empty.contains

/-- The alive root a register points at, when the root is of the shape the parameter wants
and the function may pass it so. -/
def held (c : Check) (param : Param) (r : Nat) : Option (Option Nat) :=
  match c.owner r with
  | some (n, root) =>
    if root.shape == param.shape && passable root param.pass && viewable root param then
      if hollow root param then some (some n) else none
    else none
  | none => none

/-- What an argument that is only read is: a block of the shape the parameter wants inside
the value of one of these roots, all of them alive. A whole value is such a block too. When
the block holds looks, they can be read. The callee changes nothing under the block, so
two such arguments may be one block, or one may lie inside the other. -/
def sight (c : Check) (param : Param) (r : Nat) : Option (List Nat) :=
  match c.node r with
  | some (tops, s) =>
    if s == param.shape && (!s.hasLooks || tops.all c.clear) then some tops else none
  | none => none

/-- What an argument is, when the callee may change or take it: the alive root it points at
(`some (some n)`). Nothing is noted (`some none`) when the register holds nothing and the
parameter may be nothing, and when the argument is only read. `none`: refused. -/
def argument (c : Check) (param : Param) (r : Nat) : Option (Option Nat) :=
  match c.seen r with
  | .null => if param.nullable then some none else none
  | _ =>
    if param.pass == .read then (c.sight param r).map fun _ => none
    else c.held param r

def arguments (c : Check) : List Param → List Nat → Option (List (Option Nat))
  | [], [] => some []
  | param :: params, r :: rest =>
    match c.argument param r, c.arguments params rest with
    | some slot, some more => some (slot :: more)
    | _, _ => none
  | _, _ => none

/-- What is noted of one argument when it is only read: the roots its block is inside the
value of. -/
def sightOf (c : Check) (param : Param) (r : Nat) : Option (List Nat) :=
  match c.seen r with
  | .null => none
  | _ => if param.pass == .read then c.sight param r else none

/-- What is passed for the parameters that are only read: for each the roots its block is
inside the value of. -/
def sights (c : Check) : List Param → List Nat → List (Option (List Nat))
  | param :: params, r :: rest => c.sightOf param r :: sights c params rest
  | _, _ => []

/-- The root the register points at, when it points at a whole value. -/
def wholeOf (c : Check) (r : Nat) : Option Nat :=
  match c.seen r with
  | .root n => some n
  | _ => none

/-- The roots that are passed whole, by argument: to be read, changed or taken. -/
def wholes (c : Check) (args : List Nat) : List (Option Nat) :=
  args.map c.wholeOf

/-- No root is passed twice to be changed or taken. -/
def distinct : List (Option Nat) → Bool
  | [] => true
  | none :: rest => distinct rest
  | some n :: rest => !rest.contains (some n) && distinct rest



/-- The looks the value of the root holds look only into roots that are passed whole for
the parameters of the list. -/
def sourcedBy (c : Check) (whole : List (Option Nat)) (into : List Nat) (n : Nat) : Bool :=
  match c.root n with
  | some root => root.srcs.all fun s => into.any fun i => whole[i]? == some (some s)
  | none => false

/-- The looks held in a value that is passed look only into what is passed whole for the
parameters the signature names. -/
def sourced (c : Check) (whole : List (Option Nat)) :
    List (Option Nat) → List (Option (List Nat)) → List Param → Bool
  | slot :: roots, sight :: sights, param :: params =>
    (!param.shape.hasLooks ||
      ((match slot with
        | some n => c.sourcedBy whole param.into n
        | none => true) &&
        match sight with
        | some tops => tops.all (c.sourcedBy whole param.into)
        | none => true)) && sourced c whole roots sights params
  | _, _, _ => true

/-- How a root is passed in the call, if it is passed to be changed or taken. -/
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
  (passed roots params k).isSome

/-- The register holds a look that may be passed to be read while the root `t` it looks
into is passed to be changed. The look was read through fixed parts only, from the whole
value of `t` alone. Every part of the block it points at is fixed, and so on all the way
down: the callee can change nothing in it and can take it out of nowhere. The block is not
the value itself, and the value is lent, not given. -/
def pinned (c : Check) (roots : List (Option Nat)) (params : List Param) (param : Param)
    (r t : Nat) : Bool :=
  c.firm r && param.shape.still &&
    (match c.seen r with
      | .item [k] _ => k == t
      | _ => false) &&
    match passed roots params t with
    | some lent => lent.pass == .lent && lent.shape != param.shape
    | none => false

/-- Nothing that is only read is inside a value that is passed to be changed or taken, but
a block in which nothing can be changed, inside a value that is lent. `whole` are all the
parameters of the call. -/
def aside (c : Check) (roots : List (Option Nat)) (whole : List Param) :
    List Param → List Nat → Bool
  | param :: params, r :: rest =>
    (match c.sightOf param r with
      | some tops =>
        tops.all fun t => !roots.contains (some t) || c.pinned roots whole param r t
      | none => true) && aside c roots whole params rest
  | _, _ => true

/-- The state after a call, but for the result. A root that was given away is not known
any more, and what pointed at it points at something that may be freed. What pointed into
a value the callee may have changed does so too, and the looks into such a value are not to
be read. What was only read is as it was. -/
def called (c : Check) (roots : List (Option Nat)) (params : List Param) : Check :=
  { c with
    seen := fun r =>
      match c.seen r with
      | .root k => if given roots params k then .gone else .root k
      | .item tops s =>
        if tops.any (given roots params) || (tops.any (shaken roots params) && !c.firm r) then
          .gone
        else .item tops s
      | .loose tops s =>
        if tops.any (given roots params) || (tops.any (shaken roots params) && !c.firm r) then
          .gone
        else .loose tops s
      | other => other
    root := fun k =>
      if given roots params k then none
      else (c.root k).map fun root =>
        { root with
          stale := root.stale || root.srcs.any (shaken roots params)
          empty := if handed roots params k then [] else root.empty
          full := if handed roots params k then [] else root.full }
    note := fun r => (c.note r).without fun k _ => handed roots params k }

/-- The roots the values that are passed for the parameters of the list are inside. -/
def sources (roots : List (Option Nat)) (sights : List (Option (List Nat)))
    (into : List Nat) : List Nat :=
  into.flatMap fun i =>
    match roots.getD i none with
    | some n => [n]
    | none => (sights.getD i none).getD []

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
    next := c.next + 1
    firm := fun x => if x = into then false else c.firm x
    note := fun x => if x = into then {} else c.note x }

/-- None of the roots is passed to be changed or taken. -/
def unpassed (roots : List (Option Nat)) (tops : List Nat) : Bool :=
  tops.all fun t => !roots.contains (some t)

/-- No root the argument `i` is inside, when it is only read, is passed to be changed or
taken. -/
def apartAt (roots : List (Option Nat)) (sights : List (Option (List Nat))) (i : Nat) : Bool :=
  match sights[i]? with
  | some (some tops) => unpassed roots tops
  | _ => true

/-- What the result register holds when the callee gives back a look at a parameter: what
the register of the argument held, or the root that was passed. Nothing is given back of an
argument that is only read and lies inside a value that is passed to be changed. -/
def lookAt (c : Check) (roots : List (Option Nat)) (sights : List (Option (List Nat)))
    (args : List Nat) (i : Nat) : Option Seen :=
  match roots[i]? with
  | some (some n) => some (.root n)
  | _ =>
    match sights[i]?, args[i]? with
    | some (some tops), some r => if unpassed roots tops then some (c.seen r) else none
    | _, _ => none

/-- The roots the value passed for a parameter is inside. -/
def topsAt (roots : List (Option Nat)) (sights : List (Option (List Nat))) (i : Nat) :
    Option (List Nat) :=
  match roots[i]? with
  | some (some n) => some [n]
  | _ =>
    match sights[i]? with
    | some (some tops) => if unpassed roots tops then some tops else none
    | _ => none

/-- The roots the values passed for these parameters are inside. -/
def topsOf (roots : List (Option Nat)) (sights : List (Option (List Nat))) :
    List Nat → Option (List Nat)
  | [] => some []
  | i :: rest =>
    match topsAt roots sights i, topsOf roots sights rest with
    | some part, some more => some (part ++ more.filter fun t => !part.contains t)
    | _, _ => none

/-- What is known of a look a callee gives back into the value of one argument: when the
argument is only read, and what it points at is owned by a part of the block of a root that
is not passed to be changed, so is what is given back. -/
def noteOf (c : Check) (roots : List (Option Nat)) (params : List Param) (args : List Nat) :
    List Nat → Note
  | [i] =>
    match params[i]?, args[i]? with
    | some param, some r =>
      if param.pass == .read then
        { way := c.softWay ((c.note r).without fun k _ => handed roots params k).way }
      else {}
    | _, _ => {}
  | _ => {}

/-- Nothing is passed for the parameter. -/
def absent (c : Check) (args : List Nat) (i : Nat) : Bool :=
  match args[i]? with
  | some r => c.seen r == .null
  | none => false

/-- The state after a call with its result. When the callee gives back a look, the
register points at what was passed, or into its value. A parameter nothing is passed for
has no value to look into: the look that is given back is in the values of the others. -/
def replied (c : Check) (roots : List (Option Nat)) (sights : List (Option (List Nat)))
    (args : List Nat) (params : List Param) (into : Nat) : Gives → Option Check
  | .look i =>
    (c.lookAt roots sights args i).map fun seen =>
      (((c.called roots params).answered into none).set into seen).remarked into
        (c.noteOf roots params args [i])
  | .item names shape =>
    (topsOf roots sights (names.filter fun i => !c.absent args i)).map fun tops =>
      (((c.called roots params).answered into none).set into (.item tops shape)).remarked into
        (c.noteOf roots params args names)
  | .fresh shape names =>
    if names.all (apartAt roots sights) then
      some ((c.called roots params).answered into (some (shape, sources roots sights names)))
    else none
  | .nothing => some ((c.called roots params).answered into none)

/-- The call may be made with these arguments. -/
def fine (c : Check) (params : List Param) (args : List Nat) (roots : List (Option Nat)) :
    Bool :=
  distinct roots && c.aside roots params params args &&
    c.sourced (c.wholes args) roots (c.sights params args) params

/-- A call by the signature, when every argument the callee may change or take is a whole
value. `none`: the ledger refuses the function. -/
def callFlat (c : Check) (sig : Signature) (args : List Nat) (into : Nat) : Option Check :=
  match c.arguments sig.params args with
  | some roots =>
    if c.fine sig.params args roots then
      c.replied roots (c.sights sig.params args) args sig.params into sig.gives
    else none
  | none => none

/-- The state after a call that gave back nothing where the signature lets it: the result
register holds nothing. -/
def callNothingFlat (c : Check) (sig : Signature) (args : List Nat) (into : Nat) :
    Option Check :=
  if sig.orNothing then
    match c.arguments sig.params args with
    | some roots =>
      if c.fine sig.params args roots then
        some (((c.called roots sig.params).answered into none).set into .null)
      else none
    | none => none
  else none

/-- The register points at the root or into its value. -/
def _root_.Tz.Ledger.Seen.points : Seen → Nat → Bool
  | .root j, k => j == k
  | .item names _, k => names.contains k
  | .loose names _, k => names.contains k
  | _, _ => false

/-- The root is alive and no argument of the call points at it or into its value: the
callee cannot change the value, which is after the call what it was before. -/
def calm (c : Check) (args : List Nat) (k : Nat) : Bool :=
  c.live k && !args.any fun a => (c.seen a).points k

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
roots `tops`, and the block is lent to a callee for a change. While the call is judged the
check holds the block for a root of its own that it was lent, and knows nothing of the
values the block may be a part of: nothing can be done with them in the call. -/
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
          { alive := true, shape := s, lent := true
            srcs := c.lookedBy tops, stale := c.dim tops }
      else if tops.contains k then none
      else
        (c.root k).map fun root =>
          if root.srcs.any tops.contains then { root with stale := true } else root
    next := c.next + 1
    firm := fun x => if x = r then false else c.firm x
    note := fun x => if x = r then {} else (c.note x).without fun k _ => tops.contains k }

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

/-- What the state the call was judged in holds for a look through fixed parts is one for
the caller too, unless it points into the block that was held for a root. -/
def told (c : Check) (after : Check) (x : Nat) : Bool :=
  after.firm x && !(after.seen x).points c.next

/-- The root is calm in the call, and so is everything the looks held in its value look
into. -/
def kept (c : Check) (args : List Nat) (k : Nat) : Bool :=
  c.calm args k &&
    match c.root k with
    | some root => root.srcs.all (c.calm args)
    | none => false

/-- The register holds a look into the value of the root `n` at a block of a shape that
cannot be deeper than a block of the shape `s`; the other roots it looks into are calm. -/
def outside (c : Check) (n : Nat) (s : Shape) (args : List Nat) (x : Nat) : Bool :=
  match c.seen x with
  | .item names u => names.all (fun j => j == n || c.calm args j) && !s.holds u
  | .loose names u => names.all (fun j => j == n || c.calm args j) && !s.holds u
  | _ => false

/-- The state of the caller after a call that was judged with a block inside the value of
the root `n` held for a root that is lent for a change. The callee may have changed what
is under the block: every look into the value of `n` is gone, and the value holds what the
judged call left under the block. What the callee could free is under the block, deeper
than the block: a look into the value at a block of a shape that cannot be there is still
good. So is a look through fixed parts only, wherever it points: the callee takes nothing
out of a fixed part of what it was lent. So is a look at what one part of the block of the
root owns, when the lent block is under another part. Every other look into the value is
gone. Calm roots are what they were, and the rest is what the judged call left. `c` is the
state before the call, `r` the register that points at the block. -/
def relent (c : Check) (r n : Nat) (s : Shape) (args : List Nat) (into : Nat) (after : Check) :
    Check :=
  { seen := fun x =>
      if x = into then c.retold [n] s (after.seen x)
      else
        match c.seen x with
        | .root k => if k = n then .root n else c.retold [n] s (after.seen x)
        | .item names u =>
          if names.any [n].contains then
            if names.all (fun j => j == n || c.calm args j) && (!s.holds u || c.firm x ||
                parted n (c.note r).way (c.note x).way) then
              .item names u
            else .gone
          else c.retold [n] s (after.seen x)
        | .loose names u =>
          if names.any [n].contains then
            if names.all (fun j => j == n || c.calm args j) && (!s.holds u || c.firm x ||
                parted n (c.note r).way (c.note x).way) then
              .loose names u
            else .gone
          else c.retold [n] s (after.seen x)
        | _ => c.retold [n] s (after.seen x)
    root := fun k =>
      if k = n then
        (c.root n).map fun root =>
          { root with
            stale := root.stale || !root.srcs.all (c.calm args)
            empty := []
            full := if within n (c.note r).way then root.full else [] }
      else if c.kept args k then c.root k
      else if k = c.next then none
      else
        (after.root k).map fun root =>
          { root with
            srcs := root.srcs.flatMap (c.unnamed [n])
            stale := root.stale || root.srcs.any [n].contains }
    next := after.next
    firm := fun x =>
      if x = into then false
      else
        match c.seen x with
        | .root k => if k = n then false else c.told after x
        | .item names _ => if names.any [n].contains then c.firm x else c.told after x
        | .loose names _ => if names.any [n].contains then c.firm x else c.told after x
        | _ => c.told after x
    note := fun x =>
      if x = into then {}
      else
        { way :=
            if parted n (c.note r).way (c.note x).way ||
                (c.outside n s args x && within n (c.note x).way) then
              (c.note x).way
            else ((after.note x).without fun k _ => k == n || k == c.next).way
          came :=
            if within n (c.note r).way && within n (c.note x).came then (c.note x).came
            else ((after.note x).without fun k _ => k == n || k == c.next).came } }

/-- The register is passed only to be read. -/
def readOnly (params : List Param) (args : List Nat) (r : Nat) : Bool :=
  (params.zip args).all fun pair => pair.2 != r || pair.1.pass == .read

/-- The register is never passed to be taken. -/
def notGiven (params : List Param) (args : List Nat) (r : Nat) : Bool :=
  (params.zip args).all fun pair => pair.2 != r || pair.1.pass != .own

/-- The root whose value the block of the register is inside, when the block is lent for a
change: the root is one, alive and not frozen, the block holds no looks, some part of it or
of what it owns is not fixed, and the register is passed to be changed and never to be
taken. A block in which nothing can be changed is not lent for a change. -/
def lendable (c : Check) (params : List Param) (args : List Nat) (r : Nat) (tops : List Nat)
    (s : Shape) : Option Nat :=
  match tops with
  | [n] =>
    if (match c.root n with
        | some root => root.alive && !root.frozen
        | none => false) && !s.hasLooks && !s.still && notGiven params args r &&
        !readOnly params args r then some n
    else none
  | _ => none

/-- A call judged with every argument that is a block inside a value and is lent for a
change held for a root: the registers of `left` are looked at one by one, and `flat` judges
the call when all such arguments are whole values. -/
def zoomed (params : List Param) (args : List Nat) (into : Nat) (flat : Check → Option Check) :
    List Nat → Check → Option Check
  | [], c => flat c
  | r :: left, c =>
    match c.seen r with
    | .item tops s =>
      match c.lendable params args r tops s with
      | some n =>
        (zoomed params args into flat left (c.focused r [n] s)).map (c.relent r n s args into)
      | none => zoomed params args into flat left c
    | _ => zoomed params args into flat left c

/-- A call by the signature. An argument that is only read is a whole value or a block
inside a value, and such arguments may lie one inside another. An argument that is lent
for a change is a whole value or a block inside a value. An argument that is taken is a
whole value. `none`: the ledger refuses the function. -/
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
    | .item names shape =>
      match c.node out with
      | some (tops, s) => s == shape && tops.all fun t => names.any fun i => c.isParam t i
      | none => false
    | _ => true

/-- The function may return: what its signature says, or nothing in the result register
with everything freed, when the signature lets it give nothing. -/
def returnsOf (sig : Signature) (out : Nat) (c : Check) : Bool :=
  returns sig.gives out c || (sig.orNothing && c.seen out == .null && c.settled)

end Check

end Tz.Ledger
