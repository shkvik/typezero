import {
  Table,
  readInts,
  readText,
  readTriple,
} from "../../../shared/shared.js";

const kFar = 1000000;
const [count, start, wanted] = readTriple();
const candies = readInts();
const colors = [...readText()];
const order = candies
  .map((_, index) => index)
  .sort((a, b) => candies[a] - candies[b]);
const times = new Table(count, wanted + 1, kFar);

function main() {
  let best = kFar;

  for (const box of order) {
    const own = candies[box];

    times.set(box, Math.min(wanted, own), Math.abs(box + 1 - start));

    for (const before of order) {
      if (candies[before] >= own) {
        break;
      }

      if (colors[before] === colors[box]) {
        continue;
      }

      for (let sum = 0; sum <= wanted; sum++) {
        const time = times.get(before, sum) + Math.abs(box - before);
        const goal = Math.min(wanted, sum + own);

        if (time < times.get(box, goal)) {
          times.set(box, goal, time);
        }
      }
    }

    best = Math.min(best, times.get(box, wanted));
  }

  console.log(best >= kFar ? -1 : best);
}

main();
