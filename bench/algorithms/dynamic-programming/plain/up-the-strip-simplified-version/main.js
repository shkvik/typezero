import { multiply, readPair } from "../../../shared/shared.js";

const [size, modulo] = readPair();

function shifts() {
  if (modulo <= 0) {
    return 0;
  }

  const sums = new Array(size + 2).fill(0);
  let ways = 1;

  sums[size] = 1;

  for (let cell = size - 1; cell >= 1; cell--) {
    ways = sums[cell + 1];

    for (let factor = 2; factor * cell <= size; factor++) {
      const to = Math.min(size, factor * cell + factor - 1);

      ways += sums[multiply(factor, cell, modulo)] - sums[to + 1];
    }

    ways = ((ways % modulo) + modulo) % modulo;
    sums[cell] = (sums[cell + 1] + ways) % modulo;
  }

  return ways;
}

console.log(shifts());
