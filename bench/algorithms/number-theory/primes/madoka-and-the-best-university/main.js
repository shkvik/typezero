import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;

function gcd(first, second) {
  return second === 0 ? first : gcd(second, first % second);
}

function totients(size) {
  const values = Array.from({ length: size + 1 }, (_, index) => index);

  for (let prime = 2; prime <= size; prime++) {
    if (values[prime] !== prime) {
      continue;
    }

    for (let place = prime; place <= size; place += prime) {
      values[place] = values[place] - Math.trunc(values[place] / prime);
    }
  }

  return values;
}

function solve(total) {
  const phi = totients(total);
  let sum = 0;

  for (let divisor = 1; divisor < total; divisor++) {
    for (let pair = 2 * divisor; pair < total; pair += divisor) {
      const third = total - pair;
      const common = gcd(third, divisor);
      const least =
        common === 0
          ? 0
          : multiply(Math.trunc(third / common), divisor, kModulo);

      sum =
        (sum +
          multiply(least % kModulo, phi[Math.trunc(pair / divisor)], kModulo)) %
        kModulo;
    }
  }

  return sum;
}

console.log(solve(readInt()));
