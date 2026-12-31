import { readInts, readPair } from "../../../shared/shared.js";

const [, wanted] = readPair();

function main() {
  let stock = 0;
  let given = 0;
  let answer = -1;

  for (const [index, candies] of readInts().entries()) {
    stock += candies;

    const part = Math.min(8, stock);

    stock -= part;
    given += part;

    if (given >= wanted && answer < 0) {
      answer = index + 1;
    }
  }

  console.log(answer);
}

main();
