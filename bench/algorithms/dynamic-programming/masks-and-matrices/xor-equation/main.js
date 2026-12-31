import { readBigPair } from "../../../shared/shared.js";

function pairs(sum, xor) {
  const both = sum - xor;

  if (both < 0n || both % 2n === 1n || ((both / 2n) & xor) !== 0n) {
    return 0n;
  }

  let count = 1n;

  for (let left = xor; left > 0n; left >>= 1n) {
    count <<= left & 1n;
  }

  return both === 0n ? count - 2n : count;
}

const [sum, xor] = readBigPair();

console.log(String(pairs(sum, xor)));
