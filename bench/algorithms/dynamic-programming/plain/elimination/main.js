import { readInt, readPair } from "../../../shared/shared.js";

const [main, additional] = readPair();
const [winners, rounds] = readPair();
const needed = winners * rounds - readInt();

function run() {
  let best = Math.max(0, needed) * additional;

  for (let count = 1; count <= rounds; count++) {
    const left = Math.max(0, needed - count * winners);

    best = Math.min(best, count * main + left * additional);
  }

  console.log(best);
}

run();
