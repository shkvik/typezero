import { readInts } from "../../../shared/shared.js";

const [side = 1, x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();

function place(x, y) {
  if (y === 0) {
    return x;
  }

  if (x === side) {
    return side + y;
  }

  return y === side ? 3 * side - x : 4 * side - y;
}

const distance = Math.abs(place(x1, y1) - place(x2, y2));

console.log(Math.min(distance, 4 * side - distance));
