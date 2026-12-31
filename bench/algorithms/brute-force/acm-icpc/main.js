import { readInts } from "../../shared/shared.js";

const scores = readInts();
const total = scores.reduce((sum, score) => sum + score, 0);

function main() {
  let isPossible = false;

  for (let mask = 0; mask < 64; mask++) {
    const team = scores.filter((_, index) => ((mask >> index) & 1) === 1);

    if (team.length === 3) {
      isPossible ||= 2 * team.reduce((sum, score) => sum + score, 0) === total;
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
