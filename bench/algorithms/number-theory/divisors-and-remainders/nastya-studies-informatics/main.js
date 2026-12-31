import { readInts } from "../../../shared/shared.js";

const [from = 0, to = 0, divisor = 1, multiple = 1] = readInts();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function pairs() {
  if (divisor <= 0 || multiple % divisor !== 0) {
    return 0;
  }

  const product = Math.trunc(multiple / divisor);
  const isInside = (value) => value >= from && value <= to;
  let count = 0;

  for (let a = 1; a * a <= product; a++) {
    if (product % a === 0) {
      const b = Math.trunc(product / a);
      const isGood = isInside(a * divisor) && isInside(b * divisor);

      if (isGood && common(a, b) === 1) {
        count += a === b ? 1 : 2;
      }
    }
  }

  return count;
}

console.log(pairs());
