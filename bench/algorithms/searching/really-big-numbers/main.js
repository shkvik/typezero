import { readBigPair } from "../../shared/shared.js";

function digitSum(value) {
  let sum = 0n;

  for (let rest = value; rest > 0n; rest /= 10n) {
    sum += rest % 10n;
  }

  return sum;
}

const [most, difference] = readBigPair();

function main() {
  let low = 0n;
  let high = most + 1n;

  while (high - low > 1n) {
    const middle = (low + high) / 2n;

    if (middle - digitSum(middle) >= difference) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(String(most - high + 1n));
}

main();
