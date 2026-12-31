import { readPair } from "../../../shared/shared.js";

const [first, second] = readPair();

function main() {
  let product = 1;

  for (let factor = 2; factor <= Math.min(first, second); factor++) {
    product *= factor;
  }

  console.log(product);
}

main();
