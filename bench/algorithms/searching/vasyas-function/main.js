import { readPair } from "../../shared/shared.js";

function divisor(a, b) {
  return b === 0 ? a : divisor(b, a % b);
}

function factors(value) {
  const result = [];
  let left = value;

  for (let factor = 2; factor * factor <= left; factor++) {
    if (left % factor === 0) {
      result.push(factor);
    }

    while (left % factor === 0) {
      left = Math.trunc(left / factor);
    }
  }

  if (left > 1) {
    result.push(left);
  }

  return result;
}

function main() {
  let [x, y] = readPair();
  const primes = factors(x);
  let answer = 0;

  while (y > 0) {
    const common = Math.max(1, divisor(x, y));

    x = Math.trunc(x / common);
    y = Math.trunc(y / common);

    let step = y;

    for (const prime of primes) {
      if (prime > 1 && x % prime === 0) {
        step = Math.min(step, y % prime);
      }
    }

    answer += step;
    y -= step;
  }

  console.log(answer);
}

main();
