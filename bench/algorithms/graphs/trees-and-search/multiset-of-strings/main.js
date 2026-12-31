import { Series } from "../../../shared/series.js";
import { multiply, readTriple } from "../../../shared/shared.js";

const MODULO = 998244353;
const [depth, most, wanted] = readTriple();
let size = 1;

while (size <= Math.max(most, wanted)) {
  size *= 2;
}

const field = new Series(2 * size, MODULO);
/** The ways for one string of a level by the largest number of the strings under it. */
let ways = new Array(most + 1).fill(1);

for (let level = 1; level < depth; level++) {
  const sum = ways.reduce((total, count) => total + count) % MODULO;
  const both = field.product(ways, ways, size);
  let rest = multiply(sum, sum, MODULO);

  ways = ways.map((_, value) => {
    const count = (rest + both[value] * (most - value)) % MODULO;

    rest = (rest - both[value] + MODULO) % MODULO;

    return count;
  });
}

console.log(field.product(ways, ways, size)[wanted]);
