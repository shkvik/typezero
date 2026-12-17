import Tz.Language

/-!
The ownership check. It follows the statements and keeps what each variable *may* hold.
Every fact is a yes or no, so joining two ways is `or`, and a loop can only add facts.
-/

namespace Tz

structure Facts (n : Nat) where
  /-- Some run comes here at all. After `stop` it is false. -/
  reached : Bool
  /-- The variable may be empty: not set yet, or given away. -/
  empty : Fin n → Bool
  /-- The variable may own its value. -/
  own : Fin n → Bool
  /-- The variable may be a look itself. An array of looks is not: it owns the array. -/
  ref : Fin n → Bool
  /-- `look x y`: `x`, or an item of it, may look at what `y` owns. -/
  look : Fin n → Fin n → Bool
  /-- The variable may look at a value that was freed or moved. -/
  lost : Fin n → Bool

namespace Facts

def nowhere : Facts n :=
  { reached := false, empty := fun _ => false, own := fun _ => false, ref := fun _ => false,
    look := fun _ _ => false, lost := fun _ => false }

def initial : Facts n :=
  { nowhere with reached := true, empty := fun _ => true }

def join (a b : Facts n) : Facts n :=
  { reached := a.reached || b.reached
    empty := fun x => a.empty x || b.empty x
    own := fun x => a.own x || b.own x
    ref := fun x => a.ref x || b.ref x
    look := fun x y => a.look x y || b.look x y
    lost := fun x => a.lost x || b.lost x }

/-- Every fact of `a` is in `b`. -/
def within (a b : Facts n) : Bool :=
  (!a.reached || b.reached) &&
  (List.finRange n).all fun x =>
    (!a.empty x || b.empty x) && (!a.own x || b.own x) && (!a.ref x || b.ref x) &&
    (!a.lost x || b.lost x) &&
    (List.finRange n).all fun y => !a.look x y || b.look x y

/-- The same facts, computed once and kept in arrays. Only for speed. -/
def kept (a : Facts n) : Facts n :=
  let empty := Vector.ofFn a.empty
  let own := Vector.ofFn a.own
  let ref := Vector.ofFn a.ref
  let lost := Vector.ofFn a.lost
  let look := Vector.ofFn fun x => Vector.ofFn (a.look x)
  { reached := a.reached
    empty := fun x => empty[x]
    own := fun x => own[x]
    ref := fun x => ref[x]
    look := fun x y => look[x][y]
    lost := fun x => lost[x] }

end Facts

/-- What a value on its way into a variable may be. -/
structure Given (n : Nat) where
  empty : Bool := false
  own : Bool := false
  ref : Bool := false
  look : Fin n → Bool := fun _ => false
  lost : Bool := false

namespace Facts

/-- `x` gets a new value and its old one is freed, so who looked at `x` is lost. -/
def put (a : Facts n) (x : Fin n) (v : Given n) : Facts n :=
  { reached := a.reached
    empty := fun z => if z = x then v.empty else a.empty z
    own := fun z => if z = x then v.own else a.own z
    ref := fun z => if z = x then v.ref else a.ref z
    look := fun z y => decide (y ≠ x) && (if z = x then v.look y else a.look z y)
    lost := fun z => if z = x then v.lost || v.look x else a.lost z || a.look z x }

/-- The value of `y` leaves it. Who looked at `y` is lost. -/
def taken (a : Facts n) (y : Fin n) : Facts n :=
  { reached := a.reached
    empty := fun z => if z = y then true else a.empty z
    own := fun z => if z = y then false else a.own z
    ref := a.ref
    look := fun z w => decide (w ≠ y) && a.look z w
    lost := fun z => a.lost z || a.look z y }

def usable (a : Facts n) (x : Fin n) : Bool :=
  !a.empty x && !a.lost x

/-- The array of looks `x` gets items that may look at what `new` says. Who looked at the array
does not know them, so it is lost. So is an array that would look at itself. -/
def gained (a : Facts n) (x : Fin n) (new : Fin n → Bool) : Facts n :=
  { a with
    look := fun z y => a.look z y || (z == x && new y)
    lost := fun z => a.lost z || a.look z x || (z == x && new x) }

/-- What a look at `y` may look at: what `y` owns, and everything that `y` may look at. -/
def through (a : Facts n) (y : Fin n) (z : Fin n) : Bool :=
  a.look y z || (a.own y && z == y)

/-- A block is left: its variable is freed. -/
def left (a : Facts n) (x : Fin n) : Facts n :=
  if a.reached then (a.put x { empty := true }).kept else a

/-- One simple statement. `none` is a refusal. -/
def act (a : Facts n) : Act n → Option (Facts n)
  | .make x => some (a.put x { own := true })
  | .move x y =>
    if a.usable y && !a.ref y && x != y then
      some ((a.taken y).put x { own := true, look := a.look y, lost := a.look y y })
    else
      none
  | .look x y =>
    if a.usable y then some (a.put x { ref := true, look := a.through y }) else none
  | .read x _ => if a.usable x then some a else none
  | .give x => if a.usable x && !a.ref x then some (a.put x { empty := true }) else none
  | .gather x y =>
    if a.usable x && !a.ref x && a.usable y then some (a.gained x (a.through y)) else none
  | .spread x y =>
    if a.usable x && !a.ref x && a.usable y then some (a.gained x (a.look y)) else none
  | .clear x => some (a.put x {})
  | .pick x y _ =>
    if a.usable y then some (a.put x { ref := true, look := a.look y }) else none

/-- Everything `f` may read is there, and it is what the code says it is. -/
def ready (a : Facts n) (code : Code n) (f : Nat) : Bool :=
  (List.finRange n).all fun x =>
    !(code.isShared x && code.uses f x) ||
    (a.usable x && (!a.own x || code.owns x) && (!a.ref x || code.refs x) &&
      (List.finRange n).all fun y =>
        !a.look x y || (code.isShared y && code.looks x y))

/-- After a call of `f`: who looked at something that `f` may have changed is lost. -/
def called (a : Facts n) (code : Code n) (f : Nat) : Facts n :=
  { reached := a.reached
    empty := a.empty
    own := fun x => a.own x || (code.isShared x && code.changes f x)
    ref := a.ref
    look := a.look
    lost := fun x => a.lost x || (List.finRange n).any fun y =>
      code.isShared y && code.changes f y && a.look x y }

/-- `b` is what is known after a statement that may have freed the value of `x`. When the
value runs code, that is a call like any other. -/
def disposed (a b : Facts n) (code : Code n) (x : Fin n) : Option (Facts n) :=
  match code.disposer x with
  | none => some b
  | some f =>
    if a.reached && a.own x then
      if b.ready code f then some (b.called code f).kept else none
    else
      some b

/-- One simple statement, with the code that runs after it. -/
def acted (a : Facts n) (code : Code n) (s : Act n) : Option (Facts n) :=
  match a.act s with
  | none => none
  | some b =>
    match s.frees with
    | none => some b
    | some x => a.disposed b code x

/-- A block is left: its variable is freed. -/
def shut (a : Facts n) (code : Code n) (x : Fin n) : Option (Facts n) :=
  a.disposed (a.left x) code x

/-- What the body of `f` starts with. A constant that `f` does not say it reads may be
anything, so reading it is refused. -/
def entry (code : Code n) (f : Nat) : Facts n :=
  { reached := true
    empty := fun x => !code.isShared x || !code.uses f x
    own := fun x => code.isShared x && (!code.uses f x || code.owns x)
    ref := fun x => code.isShared x && (!code.uses f x || code.refs x)
    look := fun x y => code.isShared x && (!code.uses f x || code.looks x y)
    lost := fun x => code.isShared x && !code.uses f x }

end Facts

/-- What is known at each way out of a statement. -/
structure Ways (n : Nat) where
  normal : Facts n := .nowhere
  broken : Facts n := .nowhere
  continued : Facts n := .nowhere

/-- One pass over a loop: the facts at `stop` and the facts that come back to the start. -/
abbrev Pass (n : Nat) := Facts n → Option (Facts n × Facts n)

/-- Repeats the pass until it adds no fact. -/
def settled (pass : Pass n) : Nat → Facts n → Option (Facts n)
  | 0, _ => none
  | passes + 1, start =>
    match pass start with
    | none => none
    | some (out, back) =>
      if back.within start then some out else settled pass passes (start.join back).kept

/-- More passes than there are facts. -/
def enoughPasses (n : Nat) : Nat := n * n + 4 * n + 2

/-- `none` is a refusal. -/
def check (code : Code n) : Stmt n → Facts n → Option (Ways n)
  | .skip, a => some { normal := a }
  | .stop, a => some { broken := a }
  | .again, a => some { continued := a }
  | .act s, a =>
    if a.reached then (a.acted code s).map fun after => { normal := after.kept }
    else some { normal := a }
  | .seq s t, a =>
    match check code s a with
    | none => none
    | some first =>
      match check code t first.normal with
      | none => none
      | some second =>
        some { normal := second.normal
               broken := (first.broken.join second.broken).kept
               continued := (first.continued.join second.continued).kept }
  | .ite s t, a =>
    match check code s a, check code t a with
    | some first, some second =>
      some { normal := (first.normal.join second.normal).kept
             broken := (first.broken.join second.broken).kept
             continued := (first.continued.join second.continued).kept }
    | _, _ => none
  | .scope x s, a =>
    match check code s (a.left x) with
    | none => none
    | some ways =>
      match ways.normal.shut code x, ways.broken.shut code x, ways.continued.shut code x with
      | some normal, some broken, some continued =>
        some { normal := normal, broken := broken, continued := continued }
      | _, _, _ => none
  | .loop body step, a =>
    let pass : Pass n := fun start =>
      match check code body start with
      | none => none
      | some first =>
        match check code step (first.normal.join first.continued).kept with
        | none => none
        | some second =>
          some ((first.broken.join second.broken).kept,
                (second.normal.join second.continued).kept)
    (settled pass (enoughPasses n) a).map fun out => { normal := out }
  | .call f, a =>
    if a.reached then
      if a.ready code f then some { normal := (a.called code f).kept } else none
    else
      some { normal := a }

/-- One pass over a loop, the same that `check` makes. -/
def passOver (code : Code n) (body step : Stmt n) : Pass n := fun start =>
  match check code body start with
  | none => none
  | some first =>
    match check code step (first.normal.join first.continued).kept with
    | none => none
    | some second =>
      some ((first.broken.join second.broken).kept,
            (second.normal.join second.continued).kept)

theorem check_loop (code : Code n) (body step : Stmt n) (a : Facts n) :
    check code (.loop body step) a =
      (settled (passOver code body step) (enoughPasses n) a).map fun out => { normal := out } :=
  rfl

/-- What `g` changes, `f` says that it changes. -/
def passes (code : Code n) (f g : Nat) : Bool :=
  (List.finRange n).all fun x =>
    !(code.isShared x && code.changes g x) || code.changes f x

/-- The same for the code that runs when the value of `x` is freed. -/
def freeing (code : Code n) (f : Nat) (x : Fin n) : Bool :=
  match code.disposer x with
  | none => true
  | some g => passes code f g

/-- What the body of `f` may do to the constants: change the ones it says it changes. It
cannot replace them, give them away or make them look elsewhere. -/
def keeps (code : Code n) (f : Nat) : Stmt n → Bool
  | .act (.make x) => (!code.isShared x || code.changes f x) && freeing code f x
  | .act (.move x y) => !code.isShared x && !code.isShared y && freeing code f x
  | .act (.look x _) => !code.isShared x && freeing code f x
  | .act (.read _ _) => true
  | .act (.give x) => !code.isShared x && freeing code f x
  | .act (.gather x _) => !code.isShared x
  | .act (.spread x _) => !code.isShared x
  | .act (.clear x) => !code.isShared x && freeing code f x
  | .act (.pick x _ _) => !code.isShared x && freeing code f x
  | .seq s t => keeps code f s && keeps code f t
  | .ite s t => keeps code f s && keeps code f t
  | .scope x s => !code.isShared x && freeing code f x && keeps code f s
  | .loop body step => keeps code f body && keeps code f step
  | .call g => passes code f g
  | .skip => true
  | .stop => true
  | .again => true

/-- Every body is checked once, by itself, with what is true before any call of it. -/
def Code.isFine (code : Code n) : Bool :=
  (List.range code.functions.length).all fun f =>
    keeps code f (code.body f) && (check code (code.body f) (.entry code f)).isSome

def accepts (code : Code n) (s : Stmt n) : Bool :=
  code.isFine && (check code s .initial).isSome

end Tz
