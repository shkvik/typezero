import { readPair } from "../../../shared/shared.js";

const [twos, threes] = readPair();

function main() {
  let height = 0;

  while (
    Math.trunc(height / 2) < twos ||
    Math.trunc(height / 3) < threes ||
    Math.trunc(height / 2) + Math.trunc(height / 3) - Math.trunc(height / 6) <
      twos + threes
  ) {
    height++;
  }

  console.log(height);
}

main();
