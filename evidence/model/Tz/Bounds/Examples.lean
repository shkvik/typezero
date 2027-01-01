import Tz.Bounds.Safety

/-!
Programs that the check accepts and programs that it refuses, so that the claim is not empty:
the usual loops pass with their reads bare, and every way to spoil the index is refused.
-/

set_option maxRecDepth 20000

namespace Tz.Bounds.Examples

open Tz.Bounds

def i : Linear := ⟨.value 0, 0⟩
def zero : Linear := ⟨.zero, 0⟩
def lengthOf (a : Nat) : Linear := ⟨.length a, 0⟩
def stepped (by_ : Int) : Stmt := .set 0 ⟨.value 0, by_⟩

def accepted (p : Stmt) : Bool := (check p []).isSome

/-- `for (let i = 0; i < a.length; i++) { a[i] }` -/
def counted : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0)) (.seq (.read 0 i true) (stepped 1)))

example : accepted counted = true := by decide

/-- `for (let i = a.length - 1; i >= 0; i--) { a[i] }` -/
def backwards : Stmt :=
  .seq (.set 0 ⟨.length 0, -1⟩) (.loop (.most zero i) (.seq (.read 0 i true) (stepped (-1))))

example : accepted backwards = true := by decide

/-- `for (let i = 0; i < a.length; i += 3) { a[i] }` -/
def byThree : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0)) (.seq (.read 0 i true) (stepped 3)))

example : accepted byThree = true := by decide

/-- `for (let i = 0; i < a.length && i < b.length; i++) { a[i]; b[i] }`, the second half of
the condition as an `if` inside. -/
def twoLists : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0))
    (.seq (.branch (.less i (lengthOf 1)) (.seq (.read 0 i true) (.read 1 i true)) (.read 0 i true))
      (stepped 1)))

example : accepted twoLists = true := by decide

/-- `if (0 <= i) { if (i < a.length) { a[i] } }` with an unknown `i`. -/
def guarded : Stmt :=
  .branch (.most zero i) (.branch (.less i (lengthOf 0)) (.read 0 i true) (.read 0 i false))
    (.read 0 i false)

example : accepted guarded = true := by decide

/-- `if (i < a.length) { a[i] }`: nothing says that `i` is not below zero. -/
def halfGuarded : Stmt :=
  .branch (.less i (lengthOf 0)) (.read 0 i true) (.read 0 i false)

example : accepted halfGuarded = false := by decide

/-- The array gets shorter before the read. -/
def popped : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0))
    (.seq (.pop 0) (.seq (.read 0 i true) (stepped 1))))

example : accepted popped = false := by decide

/-- Something unknown changes the array before the read. -/
def changedBefore : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0))
    (.seq (.resize 0 0) (.seq (.read 0 i true) (stepped 1))))

example : accepted changedBefore = false := by decide

/-- The same change after the read: the condition is asked again before the next pass. -/
def changedAfter : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0))
    (.seq (.read 0 i true) (.seq (.resize 0 0) (stepped 1))))

example : accepted changedAfter = true := by decide

/-- `a[i + 1]` in the usual loop. -/
def oneFurther : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0))
    (.seq (.read 0 ⟨.value 0, 1⟩ true) (stepped 1)))

example : accepted oneFurther = false := by decide

/-- The index gets an unknown value in the body: `i = j`. -/
def jumped : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0))
    (.seq (.set 0 ⟨.value 1, 0⟩) (.seq (.read 0 i true) (stepped 1))))

example : accepted jumped = false := by decide

/-- A step back in a loop that counts up: the index may go below zero. -/
def backAndForth : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0)) (.seq (.read 0 i true) (stepped (-1))))

example : accepted backAndForth = false := by decide

/-- A pushed array is longer: the last item is there. -/
def pushed : Stmt :=
  .seq (.push 0) (.read 0 ⟨.length 0, -1⟩ true)

example : accepted pushed = true := by decide

/-- The last item of an array that may be empty. -/
def lastOfAny : Stmt :=
  .read 0 ⟨.length 0, -1⟩ true

example : accepted lastOfAny = false := by decide

/-- `for (let i = 0; i < a.length; i++) { a[i] = item }` with no check at the write. -/
def filled : Stmt :=
  .seq (.set 0 zero) (.loop (.less i (lengthOf 0)) (.seq (.write 0 i true) (stepped 1)))

example : accepted filled = true := by decide

/-- `a[a.length] = item`: a write at the end, the array grows. -/
def appended : Stmt :=
  .write 0 (lengthOf 0) false

example : accepted appended = true := by decide

/-- The same write without the way that makes the array longer. -/
def appendedBare : Stmt :=
  .write 0 (lengthOf 0) true

example : accepted appendedBare = false := by decide

/-- `a[a.length + 1] = item` would leave a hole. -/
def holed : Stmt :=
  .write 0 ⟨.length 0, 1⟩ false

example : accepted holed = false := by decide

/-- After a write that may have made the array longer the old facts about its length are gone,
and a read by the same index needs its check: `a[i] = item; a[i]` with `0 <= i <= a.length`. -/
def writtenThenRead : Stmt :=
  .branch (.most zero i)
    (.branch (.most i (lengthOf 0)) (.seq (.write 0 i false) (.read 0 i true)) (.read 0 i false))
    (.read 0 i false)

example : accepted writtenThenRead = false := by decide

/-- Sums: the variable 0 is `index`, 1 is `half`, 2 is `start`. -/
def half : Linear := ⟨.value 1, 0⟩
def start : Linear := ⟨.value 2, 0⟩
def further : Linear := ⟨.sum (.value 0) (.value 1), 0⟩

/-- Two halves of one array, as in the number theoretic transform. -/
def bothHalves : Stmt :=
  .seq (.read 0 i true) (.seq (.read 0 further true)
    (.seq (.write 0 i true) (.seq (.write 0 further true) (stepped 1))))

/-- `if (0 <= half) { for (let index = 0; index + half < a.length; index++) { … } }` -/
def butterflies : Stmt :=
  .branch (.most zero half)
    (.seq (.set 0 zero) (.loop (.less further (lengthOf 0)) bothHalves))
    (.read 0 i false)

example : accepted butterflies = true := by decide

/-- The same from `start`: `if (0 <= half && 0 <= start) { for (let index = start; …) }` -/
def butterfliesFrom : Stmt :=
  .branch (.most zero half)
    (.branch (.most zero start)
      (.seq (.set 0 start) (.loop (.less further (lengthOf 0)) bothHalves))
      (.read 0 i false))
    (.read 0 i false)

example : accepted butterfliesFrom = true := by decide

/-- Without `0 <= half`: with a half below zero `index + half < a.length` says nothing about
`index`, and `index + half` may be below zero. -/
def halfUnknown : Stmt :=
  .seq (.set 0 zero) (.loop (.less further (lengthOf 0)) bothHalves)

example : accepted halfUnknown = false := by decide

/-- The half gets another value inside the loop before the reads. -/
def halfChanged : Stmt :=
  .branch (.most zero half)
    (.seq (.set 0 zero) (.loop (.less further (lengthOf 0))
      (.seq (.set 1 ⟨.value 3, 0⟩) bothHalves)))
    (.read 0 i false)

example : accepted halfChanged = false := by decide

/-- `a[index + half + 1]` in the same loop. -/
def halfAndOne : Stmt :=
  .branch (.most zero half)
    (.seq (.set 0 zero) (.loop (.less further (lengthOf 0))
      (.seq (.read 0 ⟨.sum (.value 0) (.value 1), 1⟩ true) (stepped 1))))
    (.read 0 i false)

example : accepted halfAndOne = false := by decide

/-- A step by the half, `index = index + half`: the check does not follow such a step, so the
facts about `index` are gone and the read is refused. -/
def stepByHalf : Stmt :=
  .branch (.most zero half)
    (.seq (.set 0 zero) (.loop (.less further (lengthOf 0))
      (.seq (.read 0 i true) (.set 0 further))))
    (.read 0 i false)

example : accepted stepByHalf = false := by decide

end Tz.Bounds.Examples

#print axioms Tz.Bounds.accepted_is_inside
#print axioms Tz.Bounds.program_is_inside
