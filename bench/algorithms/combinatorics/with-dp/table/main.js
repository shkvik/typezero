import { Factorials, multiply, powerBig, readBigTriple } from "../../../shared/shared.js";

const MODULO = 1000000007;
const [size, columns, most] = readBigTriple();
const points = Number(most);
const factorials = new Factorials(Number(size), MODULO);
let ways = new Array(points + 1).fill(0);

ways[0] = 1;

for (let column = 0n; column < size; column++) {
  const repeats = (columns - column + size - 1n) / size;
  const fills = [];

  for (let count = 0; count <= size; count++) {
    const chosen = BigInt(factorials.choose(Number(size), count));

    fills.push(Number(powerBig(chosen, repeats, BigInt(MODULO))));
  }

  const next = new Array(points + 1).fill(0);

  for (let sum = 0; sum <= Math.min(points, Number((column + 1n) * size)); sum++) {
    for (let count = 0; count <= Math.min(Number(size), sum); count++) {
      next[sum] = (next[sum] + multiply(ways[sum - count], fills[count], MODULO)) % MODULO;
    }
  }

  ways = next;
}

console.log(ways[points]);
