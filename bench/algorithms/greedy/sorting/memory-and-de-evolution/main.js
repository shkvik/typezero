import { readPair } from "../../../shared/shared.js";

const [large, small] = readPair();

function main() {
  let sides = [small, small, small];
  let seconds = 0;

  while (sides[0] < large) {
    const [, middle = 0, high = 0] = sides;

    sides = [middle, high, Math.min(large, middle + high - 1)];
    sides.sort((a, b) => a - b);
    seconds++;
  }

  console.log(seconds);
}

main();
