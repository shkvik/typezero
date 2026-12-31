import { readPair } from "../../../shared/shared.js";

const [size, most] = readPair();
const kMoved = [1, 0, 1, 2, 9];

function main() {
  let total = 0;
  let ways = 1;

  for (let count = 0; count <= most; count++) {
    total += ways * kMoved[count];
    ways = Math.trunc((ways * (size - count)) / (count + 1));
  }

  console.log(total);
}

main();
