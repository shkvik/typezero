import { readTriple } from "../../shared/shared.js";

const [plates, first, second] = readTriple();

function main() {
  let best = 0;

  for (let pieces = 1; pieces <= Math.min(first, second); pieces++) {
    if (Math.trunc(first / pieces) + Math.trunc(second / pieces) >= plates) {
      best = pieces;
    }
  }

  console.log(best);
}

main();
