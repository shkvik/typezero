import { readInts, readPair } from "../../../shared/shared.js";

const [students] = readPair();
const puzzles = readInts().sort((a, b) => a - b);

function main() {
  let best = 1000;

  for (let start = 0; start + students <= puzzles.length; start++) {
    const gap = puzzles[start + students - 1] - puzzles[start];

    best = Math.min(best, gap);
  }

  console.log(best);
}

main();
