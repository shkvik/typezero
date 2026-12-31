import { readInts } from "../../shared/shared.js";

const [a = 0, b = 0, w = 1, x = 1, c = 0] = readInts();

function main() {
  let low = -1;
  let high = 10000000000000;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);
    const taken = middle * x - b;
    const steps = taken > 0 && w > 0 ? Math.trunc((taken - 1) / w) + 1 : 0;

    if (c - middle <= a - steps) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(high);
}

main();
