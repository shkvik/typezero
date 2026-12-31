import { readBigPair } from "../../../shared/shared.js";

const [low, high] = readBigPair();
const different = low ^ high;

function allOnes(value) {
  let ones = 0n;

  while (ones < value) {
    ones = ones * 2n + 1n;
  }

  return ones;
}

console.log(String(allOnes(different)));
