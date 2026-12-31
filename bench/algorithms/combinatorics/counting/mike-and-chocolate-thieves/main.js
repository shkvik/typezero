import { readInt } from "../../../shared/shared.js";

const wanted = readInt();

function ways(most) {
  let count = 0;

  for (let factor = 2; factor * factor * factor <= most; factor++) {
    count += Math.trunc(most / (factor * factor * factor));
  }

  return count;
}

function main() {
  let low = 0;
  let high = 10000000000000000;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);

    if (ways(middle) >= wanted) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(ways(high) === wanted ? high : -1);
}

main();
