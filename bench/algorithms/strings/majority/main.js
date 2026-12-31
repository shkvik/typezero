import { multiply, readPair } from "../../shared/shared.js";

const [size, modulo] = readPair();

function rated() {
  if (modulo <= 0) {
    return 0;
  }

  const blocks = [0];
  const diagonals = new Array(2 * size + 2).fill(0);
  const sums = new Array(size + 2).fill(0);
  let two = 1;

  for (let length = 1; length <= size; length++) {
    if (length >= 2) {
      const place = length - 2;
      const before = place > 0 ? sums[place - 1] : 0;

      sums[place] = (before + diagonals[place]) % modulo;
    }

    let broken = 0;

    for (let last = 1; length - 2 * last - 1 > 0; last++) {
      const own = multiply(blocks[last], sums[length - 2 * last - 1], modulo);

      broken += own;
      diagonals[length + last] += own;
    }

    if (length > 2) {
      two = (two * 2) % modulo;
    }

    const own = (((two - broken) % modulo) + modulo) % modulo;

    blocks.push(own);
    diagonals[2 * length] += own;
  }

  return blocks[size];
}

console.log(rated());
