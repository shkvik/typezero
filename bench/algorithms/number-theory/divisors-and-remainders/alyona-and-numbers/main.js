import { readPair } from "../../../shared/shared.js";

const [first, second] = readPair();

function main() {
  let pairs = 0;

  for (let x = 1; x <= first; x++) {
    pairs += Math.trunc((second + (x % 5)) / 5);
  }

  console.log(pairs);
}

main();
