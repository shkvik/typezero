import { readPair } from "../../shared/shared.js";

const [lines, factor] = readPair();

function written(start) {
  let sum = 0;

  for (let own = start; own > 0 && factor > 1; own = Math.trunc(own / factor)) {
    sum += own;
  }

  return sum;
}

function main() {
  let low = 0;
  let high = lines;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);

    if (written(middle) >= lines) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(high);
}

main();
