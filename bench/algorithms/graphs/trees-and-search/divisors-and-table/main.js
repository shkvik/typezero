import { maxBig, readInt, readTriple } from "../../../shared/shared.js";

function factorsOf(values) {
  const factors = new Map();
  const add = (prime) => factors.set(prime, (factors.get(prime) ?? 0) + 1);

  for (const value of values) {
    let left = value;

    for (let prime = 2; prime * prime <= left; prime++) {
      while (left % prime === 0) {
        add(prime);
        left /= prime;
      }
    }

    if (left > 1) {
      add(left);
    }
  }

  return factors;
}

function solve(limit, first, second) {
  const divisors = [1n];
  const strides = [];

  for (const [prime, times] of factorsOf([first, second])) {
    const stride = divisors.length;

    strides.push(stride);

    for (let index = 0; index < stride * times; index++) {
      divisors.push(divisors[index] * BigInt(prime));
    }
  }

  /** The largest divisor of each divisor that is not above the limit. */
  const best = [];
  let count = 0;
  let xor = 0n;

  for (const [index, divisor] of divisors.entries()) {
    let largest = divisor <= limit ? divisor : 1n;

    if (divisor > limit) {
      for (const stride of strides) {
        if (stride <= index && divisor % divisors[index - stride] === 0n) {
          largest = maxBig(largest, best[index - stride]);
        }
      }
    }

    best.push(largest);

    const row = divisor / largest;

    if (row <= limit) {
      count++;
      xor ^= row;
    }
  }

  return `${count} ${xor}`;
}

for (let tests = readInt(); tests > 0; tests--) {
  const [limit, first, second] = readTriple();

  console.log(solve(BigInt(limit), first, second));
}
