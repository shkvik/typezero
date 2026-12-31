import { readInts } from "../../shared/shared.js";

const [have = 0, one = 0, two = 0, three = 0] = readInts();

function main() {
  let best = 100000000000;

  for (let a = 0; a < 4; a++) {
    for (let b = 0; b < 4; b++) {
      for (let c = 0; c < 4; c++) {
        if ((have + a + 2 * b + 3 * c) % 4 === 0) {
          best = Math.min(best, a * one + b * two + c * three);
        }
      }
    }
  }

  console.log(best);
}

main();
