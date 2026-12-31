import { readPair } from "../../../shared/shared.js";

const [number, shift] = readPair();

function fewest() {
  for (let count = 1; count <= 100; count++) {
    const rest = number - count * shift;

    if (rest < count) {
      continue;
    }

    let bits = 0;

    for (let left = rest; left > 0; left = Math.trunc(left / 2)) {
      bits += left % 2;
    }

    if (bits <= count) {
      return count;
    }
  }

  return -1;
}

console.log(fewest());
