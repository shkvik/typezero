import { readInt, readInts } from "../../../shared/shared.js";

const kFar = 100;
const size = readInt();
const numbers = readInts();
const pairs = numbers.map((sum, index) => {
  const masks = [];

  for (let one = 0; one < index; one++) {
    for (let other = one; other < index; other++) {
      if (numbers[one] + numbers[other] === sum) {
        masks.push((1 << one) | (1 << other));
      }
    }
  }

  return masks;
});
const costs = new Array(1 << size).fill(kFar);

costs[1] = 1;

function ones(mask) {
  let count = 0;

  for (let rest = mask; rest > 0; rest &= rest - 1) {
    count++;
  }

  return count;
}

function main() {
  let best = kFar;

  for (let step = 0; step < size; step++) {
    const bit = 1 << step;
    const next = pairs[step + 1];

    for (let mask = bit; mask < 2 * bit; mask++) {
      const cost = costs[mask];

      if (cost === kFar) {
        continue;
      }

      if (next === undefined) {
        best = Math.min(best, cost);
        continue;
      }

      if (!next.some((pair) => (mask & pair) === pair)) {
        continue;
      }

      const whole = mask | (2 * bit);
      const count = ones(mask);

      costs[whole] = Math.min(costs[whole], Math.max(cost, count + 1));

      for (let rest = mask; rest > 0; rest &= rest - 1) {
        const less = whole ^ (rest & -rest);

        costs[less] = Math.min(costs[less], cost);
      }
    }
  }

  console.log(best === kFar ? -1 : best);
}

main();
