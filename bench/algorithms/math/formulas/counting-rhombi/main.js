import { readPair } from "../../../shared/shared.js";

const [width, height] = readPair();

function diagonals(size) {
  let count = 0;

  for (let length = 2; length <= size; length += 2) {
    count += size - length + 1;
  }

  return count;
}

console.log(diagonals(width) * diagonals(height));
