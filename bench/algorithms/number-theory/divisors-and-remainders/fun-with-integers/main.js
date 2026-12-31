import { readInt } from "../../../shared/shared.js";

const limit = readInt();

function main() {
  let score = 0;

  for (let factor = 2; 2 * factor <= limit; factor++) {
    score += factor * (Math.trunc(limit / factor) - 1);
  }

  console.log(4 * score);
}

main();
