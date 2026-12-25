import Tz.Ledger.Commons

/-!
A union of classes in the ledger.

A value of the type `Cat | Dog` is one block in the real memory: either the fields of a
cat or the fields of a dog, and the code decides which by a test. Reading the fields of a
dog out of the block of a cat is a memory error.

The ledger is told so. The value is a block with one part for each class (`pick`); the
part of the class the value was made as holds the fields, the other parts hold nothing.
The block is made with ordinary parts, the fields are put into the part of its class, and
then it is locked into the shape with the parts marked: the ledger lets that be only when
one of those parts holds something. From then on nothing is taken out of such a part and
nothing is put into it. So every value of the shape, wherever it lies, is of one of its
classes (`Fits.choice`, `Fits.choices`).

The test of the class is the test of whether its part holds something (`field`, `test`),
and the fields are reached through what the test found:

- fields that are read with no test before them are read through what may be nothing: the
  ledger refuses, and on the machine it is a touch through nothing;
- a look at a field of a cat lives while the value is not changed, and dies when the cat
  is put out for a dog;
- in the branch where every class but one was ruled out, the code reads the fields of the
  last one with no test (`last`). The ledger lets it be when the parts of all the other
  classes are named as ruled out: one part holds something, so it is this one.

This asks two things of the code that is compiled and of the one who tells it to the
ledger: the test must read what the block was made as, which the code that makes the block
writes, and not a field the program fills; and a class is named as ruled out only where a
test of it was passed on the way.
-/

namespace Tz.Ledger.Examples

/-- `class Cat { tag: Tag }` -/
def cat : Shape := .own .leaf .leaf

/-- `class Dog { tags: Tag[] }` -/
def dog : Shape := .own docs .leaf

/-- A value that will be a `Cat | Dog`, while it is made. -/
def petOpen : Shape := .own cat (.own dog .leaf)

/-- `Cat | Dog` -/
def pet : Shape := .pick cat (.pick dog .leaf)

/-- `class Home { pet: Cat | Dog }` -/
def home : Shape := .own pet .leaf

/-- `new Cat(new Tag())` as a `Cat | Dog`. -/
def vCat : Function :=
  { sig := { params := [], gives := .fresh pet [] }
    body := .all [Act.make 0 petOpen, Act.make 1 cat, Act.make 2 .leaf, Act.store 1 0 2,
      Act.store 0 0 1, Act.lock 0 pet]
    out := 0 }

/-- `new Dog([new Tag()])` as a `Cat | Dog`. -/
def vDog : Function :=
  { sig := { params := [], gives := .fresh pet [] }
    body := .all [Act.make 0 petOpen, Act.make 1 dog, Act.make 2 docs, Act.make 3 .leaf,
      Act.push 2 0 3, Act.store 1 0 2, Act.store 0 1 1, Act.lock 0 pet]
    out := 0 }

/-- `if (pet is Cat) return pet.tag.name; return pet.tags[0].name;`: the first branch reads
the fields of a cat through what the test found; the other reads the fields of a dog with
no test, for a cat is ruled out there. -/
def vNamed : Function :=
  { sig := { params := [seen pet], gives := .nothing }
    body := .all [Act.field 1 0 0,
      .test 1
        (.all [Act.last 2 0 1 [0], Act.item 3 2 0, Act.readAll 3 0])
        (.all [Act.item 3 1 0, Act.read 3])]
    out := 4 }

/-- `pet.tag.name` with no test: the fields of a cat are read whatever the value is. -/
def vBlind : Function :=
  { sig := { params := [seen pet], gives := .nothing }
    body := .all [Act.field 1 0 0, Act.item 3 1 0, Act.read 3], out := 4 }

/-- `pet.tags[0].name` with no test, and no class is named as ruled out. -/
def vUntested : Function :=
  { sig := { params := [seen pet], gives := .nothing }
    body := .all [Act.last 2 0 1 [], Act.item 3 2 0, Act.readAll 3 0], out := 4 }

/-- `if (pet is Cat) pet.tags[0].name`: the test is for a cat, the fields are of a dog. -/
def vCrossed : Function :=
  { sig := { params := [seen pet], gives := .nothing }
    body := .all [Act.field 1 0 0,
      .test 1 .skip (.all [Act.field 2 0 1, Act.item 3 2 0, Act.readAll 3 0])]
    out := 4 }

/-- `home.pet = pet`: the old value is taken out and freed, the new one is put in. -/
def vMoved : Function :=
  { sig := { params := [lent home, given pet], gives := .nothing }
    body := .all [Act.take 2 0 0, Act.drop 2 pet, Act.push 0 0 1], out := 3 }

def variants : List Function := [vCat, vDog, vNamed, vBlind, vCrossed, vMoved, vUntested]

/-- `const home = new Home(new Cat(…)); named(home.pet); home.pet = new Dog(…);
named(home.pet);` -/
def vMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 home, .call 0 [] 1, Act.push 0 0 1, Act.item 2 0 0,
      .call 2 [2] 9, .call 1 [] 3, .call 5 [0, 3] 9, Act.item 2 0 0, .call 2 [2] 9,
      Act.drop 0 home]
    out := 9 }

/-- A dog is given to the code that reads the fields of a cat with no test. -/
def vBlindMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 1 [] 0, .call 3 [0] 9, Act.drop 0 pet], out := 9 }

/-- A cat is given to the code that reads the fields of a dog with no test. -/
def vUntestedMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 6 [0] 9, Act.drop 0 pet], out := 9 }

/-- A cat is given to the code that tests for a cat and then reads the fields of a dog. -/
def vCrossedMain : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, .call 4 [0] 9, Act.drop 0 pet], out := 9 }

/-- `const tag = home.pet.tag; home.pet = new Dog(…); tag.name;`: a look at a field of the
cat is kept over the change of the value. -/
def vLookAcrossMove : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 home, .call 0 [] 1, Act.push 0 0 1, Act.item 2 0 0,
      Act.field 4 2 0, .test 4 .stop (.all [Act.item 5 4 0, .call 1 [] 3, .call 5 [0, 3] 9,
        Act.read 5]),
      Act.drop 0 home]
    out := 9 }

/-- A value is made in the shape of the union at once: it is of no class yet. -/
def vBorn : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 pet, .call 2 [0] 9, Act.drop 0 pet], out := 9 }

/-- A value is held for one of the union while none of its parts holds anything. -/
def vHollow : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [Act.make 0 petOpen, Act.lock 0 pet, .call 2 [0] 9, Act.drop 0 pet]
    out := 9 }

/-- The fields of the cat are taken out of a value of the union, which is then read. -/
def vEmptied : Function :=
  { sig := { params := [], gives := .nothing }
    body := .all [.call 0 [] 0, Act.take 1 0 0, Act.drop 1 cat, .call 2 [0] 9,
      Act.drop 0 pet]
    out := 9 }

example : Program.allPass [vCat, vDog, vNamed] = true := by native_decide
example : vMoved.passes (Program.of variants).sigs = true := by native_decide
example : vMain.passes (Program.of variants).sigs = true := by native_decide
example : breaksProgram (variants ++ [vMain]) 7 = false := by native_decide
example : vBlind.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vBlindMain]) 7 = true := by native_decide
example : vUntested.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vUntestedMain]) 7 = true := by native_decide
example : vCrossed.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vCrossedMain]) 7 = true := by native_decide
example : vLookAcrossMove.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vLookAcrossMove]) 7 = true := by native_decide
example : vBorn.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vBorn]) 7 = true := by native_decide
example : vHollow.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vHollow]) 7 = true := by native_decide
example : vEmptied.passes (Program.of variants).sigs = false := by native_decide
example : breaksProgram (variants ++ [vEmptied]) 7 = true := by native_decide

end Tz.Ledger.Examples
