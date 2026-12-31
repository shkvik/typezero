import { readInts, readPair } from "../../../shared/shared.js";

const [, justice] = readPair();
const reachable = new Set([0]);

for (const price of readInts()) {
  for (const sum of [...reachable]) {
    reachable.add(sum + price);
  }
}

const sums = [...reachable].sort((first, second) => first - second);

function trade() {
  let price = 0;
  let days = 0;
  let best = 0;

  for (const sum of sums) {
    if (sum > price + justice) {
      if (best === price) {
        return [price, days];
      }

      price = best;
      days++;

      if (sum > price + justice) {
        return [price, days];
      }
    }

    best = sum;
  }

  return best === price ? [price, days] : [best, days + 1];
}

console.log(trade().join(" "));
