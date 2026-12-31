import { readInt, readInts } from "../../shared/shared.js";

const cubes = Array.from({ length: readInt() }, () => new Set(readInts()));

function canShow(digits, used) {
  const [digit, ...rest] = digits;
  if (digit === undefined) {
    return true;
  }

  return cubes.some(
    (cube, index) =>
      (used & (1 << index)) === 0 &&
      cube.has(digit) &&
      canShow(rest, used | (1 << index)),
  );
}

function longest() {
  let value = 1;

  while (
    canShow(
      [...String(value)].map((digit) => Number(digit)),
      0,
    )
  ) {
    value++;
  }

  return value - 1;
}

console.log(longest());
