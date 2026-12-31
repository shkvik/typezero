import { minBig, readBigInt } from "../../shared/shared.js";

const candies = readBigInt();

function isEnough(portion) {
  let left = candies;
  let eaten = 0n;

  while (left > 0n) {
    const own = minBig(portion, left);

    eaten += own;
    left -= own;
    left -= left / 10n;
  }

  return eaten >= candies - eaten;
}

function main() {
  let low = 0n;
  let high = candies;

  while (high - low > 1n) {
    const middle = low + (high - low) / 2n;

    if (isEnough(middle)) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(String(high));
}

main();
