import { readBigPair } from "../../../shared/shared.js";

const [limit, sum] = readBigPair();

function choose(all, taken) {
  if (taken < 0n || taken > all) {
    return 0n;
  }

  let ways = 1n;

  for (let index = 1n; index <= taken; index++) {
    ways = (ways * (all - index + 1n)) / index;
  }

  return ways;
}

function numbers(ones) {
  const end = limit + 2n;
  let left = ones;
  let count = 0n;

  for (let bit = 42n; bit >= 0n; bit--) {
    if (((end >> bit) & 1n) === 1n) {
      count += choose(bit, left);
      left--;
    }
  }

  return count;
}

function main() {
  let ones = 1n;
  let rest = sum;

  while (rest % 2n === 0n) {
    rest /= 2n;
    ones++;
  }

  console.log(
    String(rest === 1n ? numbers(ones) - (sum === 1n ? 1n : 0n) : 0n),
  );
}

main();
