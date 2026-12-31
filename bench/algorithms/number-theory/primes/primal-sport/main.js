import { readInt } from "../../../shared/shared.js";

const last = readInt();
const largest = new Array(last + 1).fill(0);

for (let factor = 2; factor <= last; factor++) {
  if (largest[factor] === 0) {
    for (let multiple = 2 * factor; multiple <= last; multiple += factor) {
      largest[multiple] = factor;
    }
  }
}

function main() {
  let best = last;

  for (let middle = last - largest[last] + 1; middle <= last; middle++) {
    if (largest[middle] > 0) {
      best = Math.min(best, middle - largest[middle] + 1);
    }
  }

  console.log(best);
}

main();
