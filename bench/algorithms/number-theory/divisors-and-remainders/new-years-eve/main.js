import { readBigPair } from "../../../shared/shared.js";

function largestXor(candies, taken) {
  if (taken === 1n) {
    return candies;
  }

  let ones = 1n;

  while (ones < candies) {
    ones = (ones << 1n) | 1n;
  }

  return ones;
}

const [candies, taken] = readBigPair();

console.log(String(largestXor(candies, taken)));
