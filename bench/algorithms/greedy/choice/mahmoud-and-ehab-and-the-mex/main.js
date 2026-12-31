import { readInts, readPair } from "../../../shared/shared.js";

const [, mex] = readPair();
const numbers = readInts();

function main() {
  let operations = numbers.includes(mex) ? 1 : 0;

  for (let number = 0; number < mex; number++) {
    if (!numbers.includes(number)) {
      operations++;
    }
  }

  console.log(operations);
}

main();
