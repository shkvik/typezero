import { minBig, readBigInts, readBigPair } from "../../../shared/shared.js";

const [, liters] = readBigPair();
const costs = readBigInts();

for (let index = 1n; index < BigInt(costs.length); index++) {
  if (index >= 0 && index < costs.length) {
    costs[index] = minBig(costs[index] ?? 0, 2n * (costs[index - 1n] ?? 0));
  }
}

function main() {
  let left = liters;
  let spent = 0n;
  let best = 4000000000000000000n;

  for (let index = BigInt(costs.length) - 1n; index >= 0n; index--) {
    const volume = 1n << index;

    if (volume > 0n) {
      spent += (left / volume) * (costs[index] ?? 0);
      left %= volume;
    }

    best = minBig(best, left > 0n ? spent + (costs[index] ?? 0) : spent);
  }

  console.log(String(best));
}

main();
