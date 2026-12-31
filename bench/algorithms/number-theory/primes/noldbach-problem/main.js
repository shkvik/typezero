import { readPair } from "../../../shared/shared.js";

function primesUpTo(limit) {
  const primes = [];

  for (let value = 2; value <= limit; value++) {
    if (primes.every((prime) => value % prime !== 0)) {
      primes.push(value);
    }
  }

  return primes;
}

const [limit, wanted] = readPair();
const primes = primesUpTo(limit);
const known = new Set(primes);
const sums = primes
  .slice(1)
  .map((prime, index) => prime + (primes[index] ?? 0) + 1);
const found = sums.filter((sum) => known.has(sum)).length;

console.log(found >= wanted ? "YES" : "NO");
