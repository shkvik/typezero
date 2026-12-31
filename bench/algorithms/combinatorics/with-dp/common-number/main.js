import { maxBig, minBig, readBigPair } from "../../../shared/shared.js";

const [size, wanted] = readBigPair();

function paths(value) {
  let low = value;
  let high = value % 2n === 0n ? value + 1n : value;
  let count = 0n;

  while (low <= size) {
    count += minBig(size, high) - low + 1n;
    low *= 2n;
    high = 2n * high + 1n;
  }

  return count;
}

function largest(parity) {
  let low = 0n;
  let high = size / 2n + 1n;

  while (high - low > 1n) {
    const middle = (low + high) / 2n;

    if (paths(2n * middle + parity) >= wanted) {
      low = middle;
    } else {
      high = middle;
    }
  }

  return 2n * low + parity;
}

console.log(String(maxBig(largest(0n), largest(1n))));
