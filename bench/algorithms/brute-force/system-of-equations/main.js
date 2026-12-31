import { readPair } from "../../shared/shared.js";

const [first, second] = readPair();

function main() {
  let pairs = 0;

  for (let a = 0; a * a <= first; a++) {
    const b = first - a * a;

    if (a + b * b === second) {
      pairs++;
    }
  }

  console.log(pairs);
}

main();
