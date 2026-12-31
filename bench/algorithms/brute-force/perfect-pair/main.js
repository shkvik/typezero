import { maxBig, minBig, readBigTriple } from "../../shared/shared.js";

function moves(first, second, wanted) {
  let low = minBig(first, second);
  let high = maxBig(first, second);

  if (high >= wanted) {
    return 0n;
  }
  if (high <= 0n) {
    return -1n;
  }

  let count = low < 0n ? (-low + high - 1n) / high : 0n;

  low += count * high;

  while (maxBig(low, high) < wanted) {
    if (low < high) {
      low += high;
    } else {
      high += low;
    }

    count++;
  }

  return count;
}

const [first, second, wanted] = readBigTriple();

console.log(String(moves(first, second, wanted)));
