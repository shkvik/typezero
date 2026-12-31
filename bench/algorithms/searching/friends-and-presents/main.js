import { readInts } from "../../shared/shared.js";

const input = readInts();
const first = input[0];
const second = input[1];
const x = Math.max(1, input[2]);
const y = Math.max(1, input[3]);

function enough(limit) {
  const both = Math.max(1, x * y);
  const own =
    limit - Math.trunc(limit / x) >= first &&
    limit - Math.trunc(limit / y) >= second;

  return own && limit - Math.trunc(limit / both) >= first + second;
}

function main() {
  let low = 0;
  let high = 4_000_000_000;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);

    if (enough(middle)) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(high);
}

main();
