import { readBigPair } from "../../shared/shared.js";

const [size, grains] = readBigPair();

if (size <= grains) {
  console.log(String(size));
} else {
  let low = 0n;
  let high = 2000000000n;

  while (high - low > 1n) {
    const middle = (low + high) / 2n;

    if ((middle * (middle + 1n)) / 2n >= size - grains) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(String(grains + high));
}
