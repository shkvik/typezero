import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;

function solve(length, most) {
  const powers = new Array(most + 1).fill(0);
  const mobius = new Array(most + 1).fill(0);
  const isComposite = new Array(2000001).fill(false);
  const primes = [];

  powers[1] = 1;
  mobius[1] = 1;

  for (let value = 2; value <= most; value++) {
    if (isComposite[value] === false) {
      primes.push(value);
      mobius[value] = -1;
      powers[value] = power(value, length, kModulo);
    }

    for (const prime of primes) {
      const next = value * prime;
      if (next > most) {
        break;
      }

      if (next < isComposite.length && next >= 0) {
        isComposite[next] = true;
      }

      powers[next] = multiply(powers[value], powers[prime], kModulo);

      if (prime !== 0 && value % prime === 0) {
        break;
      }

      mobius[next] = -mobius[value];
    }
  }

  const changes = new Array(most + 1).fill(0);

  for (let divisor = 1; divisor <= most; divisor++) {
    const sign = mobius[divisor];
    if (sign === 0) {
      continue;
    }

    for (let times = 1; times * divisor <= most; times++) {
      const grown = powers[times] - powers[times - 1];

      changes[times * divisor] += sign * grown;
    }
  }

  let count = 0;
  let total = 0;

  for (let bound = 1; bound <= most; bound++) {
    count = (((count + changes[bound]) % kModulo) + kModulo) % kModulo;
    total = (total + (count ^ bound)) % kModulo;
  }

  return total;
}

const [length, most] = readPair();

console.log(solve(length, most));
