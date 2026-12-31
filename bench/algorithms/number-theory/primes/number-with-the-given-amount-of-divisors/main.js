import { minBig, readBigInt } from "../../../shared/shared.js";

const kPrimes = [
  2n,
  3n,
  5n,
  7n,
  11n,
  13n,
  17n,
  19n,
  23n,
  29n,
  31n,
  37n,
  41n,
  43n,
  47n,
];
const kMost = 1000000000000000000n;
const wanted = readBigInt();
const best = [kMost];

function search(index, value, divisors, most) {
  if (divisors === wanted) {
    if (0n >= 0 && 0n < best.length) {
      best[0n] = minBig(best[0n] ?? 0, value);
    }
  }

  const prime = kPrimes[index] ?? 0;

  if (divisors >= wanted || prime < 2n) {
    return;
  }

  let next = value;

  for (let count = 1n; count <= most && next <= kMost / prime; count++) {
    next *= prime;
    search(index + 1n, next, divisors * (count + 1n), count);
  }
}

search(0n, 1n, 1n, 60n);
console.log(String(best[0n]));
