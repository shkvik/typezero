import { readInt } from "../../../shared/shared.js";

function smallestSide(ones) {
  if (ones === 3) {
    return 5;
  }

  let side = 1;

  while (Math.trunc((side * side + 1) / 2) < ones) {
    side += 2;
  }

  return side;
}

console.log(smallestSide(readInt()));
