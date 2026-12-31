import { readInt } from "../../../shared/shared.js";

const kHoles = new Map([
  ["0", 1],
  ["4", 1],
  ["6", 1],
  ["8", 2],
  ["9", 1],
  ["a", 1],
  ["b", 2],
  ["d", 1],
]);

function holesIn(value) {
  let holes = 0;

  for (const digit of value.toString(16)) {
    holes += kHoles.get(digit) ?? 0;
  }

  return holes;
}

console.log(holesIn(readInt()));
