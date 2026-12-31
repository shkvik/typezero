import { readInts } from "../../shared/shared.js";

const bags = readInts();
const total = bags.reduce((sum, bag) => sum + bag, 0);

function main() {
  let canShare = false;

  for (let mask = 0; mask < 16; mask++) {
    const part = bags
      .filter((_, index) => ((mask >> index) & 1) === 1)
      .reduce((sum, bag) => sum + bag, 0);

    if (2 * part === total) {
      canShare = true;
    }
  }

  console.log(canShare ? "YES" : "NO");
}

main();
