import { readInts, readPair } from "../../../shared/shared.js";

const [count, best] = readPair();
const sum = readInts().reduce((total, mark) => total + mark, 0);

function main() {
  let more = 0;

  while (2 * (sum + more * best) < (2 * best - 1) * (count + more)) {
    more++;
  }

  console.log(more);
}

main();
