import { multiply, power, readPair } from "../../shared/shared.js";

const kModulo = 1000000007;
const [length, letters] = readPair();
const signs = new Array(2 * length + 1).fill(0);
const divisors = [];

signs[1] = 1;

for (let number = 0; number <= 2 * length; number++) {
  divisors.push([]);
}

for (let divisor = 1; divisor <= 2 * length; divisor++) {
  const sign = signs[divisor];

  if (sign === 0) {
    continue;
  }

  for (let number = divisor; number <= 2 * length; number += divisor) {
    divisors[number]?.push(divisor);

    if (number > divisor) {
      signs[number] += -sign;
    }
  }
}

const powers = [1];

for (let index = 1; index <= length; index++) {
  powers.push(multiply(powers[index - 1], letters, kModulo));
}

function coprime(sum, from, to) {
  let count = 0;

  for (const divisor of divisors[sum] ?? []) {
    if (divisor > 0) {
      count +=
        signs[divisor] *
        (Math.trunc(to / divisor) - Math.trunc((from - 1) / divisor));
    }
  }

  return count;
}

function main() {
  let total = 0;

  for (let common = 1; common < length; common++) {
    const most = Math.trunc((length - 1) / common);

    for (let sum = 2; sum <= 2 * most; sum++) {
      const pairs = coprime(
        sum,
        Math.max(1, sum - most),
        Math.min(most, sum - 1),
      );
      const free = Math.max(common, sum * common - length);

      total = (total + multiply(pairs, powers[free], kModulo)) % kModulo;
    }
  }

  const all = power(powers[length], kModulo - 2, kModulo);

  console.log(multiply(total, all, kModulo));
}

main();
