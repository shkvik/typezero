import { readInts, readPair } from "../../shared/shared.js";

const [, needed] = readPair();
const steps = new Map();

for (const number of readInts()) {
  let count = 0;

  for (let value = number; ; value = Math.trunc(value / 2)) {
    if (!steps.has(value)) {
      steps.set(value, []);
    }

    steps.get(value)?.push(count);
    count++;

    if (value === 0) {
      break;
    }
  }
}

function main() {
  let best = 1000000;

  for (const [, counts] of steps) {
    if (counts.length >= needed) {
      const cheapest = counts
        .slice()
        .sort((a, b) => a - b)
        .slice(0, needed);

      best = Math.min(
        best,
        cheapest.reduce((sum, count) => sum + count, 0),
      );
    }
  }

  console.log(best);
}

main();
