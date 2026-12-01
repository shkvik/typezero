"""Programs that check the strict heap itself.

A program of the user cannot free memory by hand, so the checks stand in a module of the
library: the step puts this text in place of `tz:list` in a copy of the library and
builds small programs that call one function each.
"""

from dataclasses import dataclass

kModule = """import {
  Raw,
  allocate,
  putUnit,
  reallocate,
  release,
  unitAt,
} from "tz:unsafe";

@Unsafe({
  uses: [UnsafeUse.Memory],
  reason: "the check reads a block after it is freed",
})
export function readAfterFree(): int {
  const cells = allocate<uint8>(24);

  putUnit(cells, 3, 41);
  release(cells);

  return unitAt(cells, 3);
}

@Unsafe({
  uses: [UnsafeUse.Memory],
  reason: "the check writes into a block after it is freed",
})
export function writeAfterFree(): int {
  const cells = allocate<uint8>(24);

  release(cells);
  putUnit(cells, 3, 41);

  return 0;
}

@Unsafe({
  uses: [UnsafeUse.Memory],
  reason: "the check reads after the end of a block",
})
export function readPastEnd(): int {
  const cells = allocate<uint8>(32);

  putUnit(cells, 31, 7);

  const read = unitAt(cells, 32);

  release(cells);

  return read;
}

@Unsafe({
  uses: [UnsafeUse.Memory],
  reason: "the check frees a block two times",
})
export function freeTwice(): int {
  const cells = allocate<uint8>(24);

  release(cells);
  release(cells);

  return 0;
}

@Unsafe({
  uses: [UnsafeUse.Memory],
  reason: "the check reads the old place of a block that has grown",
})
export function readOldPlace(): int {
  const cells = allocate<uint8>(20);

  putUnit(cells, 0, 5);

  const more = reallocate(cells, 22);
  const read = unitAt(cells, 0);

  release(more);

  return read;
}

@Unsafe({
  uses: [UnsafeUse.Memory],
  reason: "the check stays inside its blocks",
})
export function readInside(): int {
  let total = 0;

  for (let size = 1; size < 70000; size = size * 3 + 1) {
    let cells = allocate<uint8>(size);

    putUnit(cells, 0, 3);
    putUnit(cells, size - 1, 4);
    cells = reallocate(cells, size * 2);
    putUnit(cells, size * 2 - 1, 5);
    total += unitAt(cells, 0) + unitAt(cells, size - 1);
    total += unitAt(cells, size * 2 - 1);
    release(cells);
  }

  return total;
}
"""


@dataclass(frozen=True)
class Check:
    """`name` is a function of the module. `prints` is what the program prints when it
    does nothing wrong; None means the strict heap has to stop it."""

    name: str
    what: str
    prints: str | None = None

    def program(self) -> str:
        return (
            f'import {{ {self.name} }} from "tz:list";\n\nconsole.log({self.name}());\n'
        )


kChecks = (
    Check("readAfterFree", "a read of a freed block"),
    Check("writeAfterFree", "a write into a freed block"),
    Check("readPastEnd", "a read after the end of a block"),
    Check("freeTwice", "a block freed two times"),
    Check("readOldPlace", "a read of the old place of a block that has grown"),
    Check("readInside", "reads and writes inside blocks of many sizes", "121"),
)
