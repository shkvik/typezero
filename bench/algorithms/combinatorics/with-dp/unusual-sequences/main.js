import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [divisor, sum] = readPair();

function primesOf(value) {
  const primes = [];
  let rest = value;

  for (let factor = 2; factor * factor <= rest; factor++) {
    if (rest % factor === 0) {
      primes.push(factor);

      while (rest % factor === 0) {
        rest = Math.trunc(rest / factor);
      }
    }
  }

  if (rest > 1) {
    primes.push(rest);
  }

  return primes;
}

function sequences(whole) {
  const primes = primesOf(whole);
  let total = 0;

  for (let mask = 0; mask < 1 << primes.length; mask++) {
    let part = 1;
    let sign = 1;

    for (const [index, prime] of primes.entries()) {
      if (((mask >> index) & 1) === 1) {
        part *= prime;
        sign = -sign;
      }
    }

    if (part > 0) {
      total += multiply(
        sign,
        power(2, Math.trunc(whole / part) - 1, kModulo),
        kModulo,
      );
    }
  }

  return ((total % kModulo) + kModulo) % kModulo;
}

if (divisor > 0) {
  console.log(sum % divisor === 0 ? sequences(Math.trunc(sum / divisor)) : 0);
}
