import { readInt, readInts } from "../../../shared/shared.js";

const MODULO = 1000000007;

readInt();
const steps = readInts();
readInt();
const bad = readInts();
const size = 2 ** steps.length;
const sums = new Int32Array(size);
const ways = new Int32Array(size);

for (const [index, step] of steps.entries()) {
  const bit = 1 << index;

  for (let mask = 0; mask < bit; mask++) {
    sums[mask | bit] = Math.min(sums[mask] + step, 2000000000);
  }
}

ways[0] = 1;

for (let mask = 1; mask < size; mask++) {
  if (bad.includes(sums[mask])) {
    continue;
  }

  let total = 0;

  for (let left = mask; left !== 0; left &= left - 1) {
    total += ways[mask ^ (left & -left)];
  }

  ways[mask] = total % MODULO;
}

console.log(ways[size - 1]);
