import { readInts, readPair } from "../../../shared/shared.js";

const minutes = readInts();
const wrong = readInts();
const [good, bad] = readPair();

function main() {
  let score = 100 * good - 50 * bad;

  for (const [index, minute] of minutes.entries()) {
    const points = 500 * (index + 1);
    const own =
      points - Math.trunc((minute * points) / 250) - 50 * wrong[index];

    score += Math.max(Math.trunc((3 * points) / 10), own);
  }

  console.log(score);
}

main();
