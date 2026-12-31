import { readInts } from "../../shared/shared.js";

const [count = 0, least = 0, most = 0, gap = 0] = readInts();
const problems = readInts();

function main() {
  let ways = 0;

  for (let mask = 1; mask < 1 << count; mask++) {
    const chosen = problems.filter((_, index) => ((mask >> index) & 1) === 1);
    const sum = chosen.reduce((total, problem) => total + problem, 0);
    const spread = Math.max(0, ...chosen) - Math.min(1000000, ...chosen);

    if (sum >= least && sum <= most && spread >= gap) {
      ways++;
    }
  }

  console.log(ways);
}

main();
