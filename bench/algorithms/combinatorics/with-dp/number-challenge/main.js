import { multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1073741824;
const kSize = 2001;

function gcd(first, second) {
  return second === 0 ? first : gcd(second, first % second);
}

function mobiusUpTo(size) {
  const values = [0, 1];

  for (let value = 2; value <= size; value++) {
    let left = value;
    let sign = 1;

    for (let prime = 2; prime * prime <= left; prime++) {
      if (left % prime === 0) {
        left = Math.trunc(left / prime);
        sign = left % prime === 0 ? 0 : -sign;
      }

      if (sign === 0) {
        break;
      }
    }

    values.push(left > 1 ? -sign : sign);
  }

  return values;
}

const mobius = mobiusUpTo(kSize);

function solve(a, b, c) {
  let total = 0;

  for (let first = 1; first <= a; first++) {
    const isCoprime = Array.from(
      { length: kSize },
      (_, other) => gcd(first, other) === 1,
    );
    const inner = (limit) => {
      let sum = 0;

      for (let index = 1; index <= limit; index++) {
        if (isCoprime[index] === true) {
          sum += Math.trunc(limit / index);
        }
      }

      return sum;
    };
    let sum = 0;

    for (let divisor = 1; divisor <= Math.min(b, c); divisor++) {
      const sign = mobius[divisor] ?? 0;

      if (sign !== 0 && isCoprime[divisor] === true) {
        sum += multiply(
          multiply(sign, inner(Math.trunc(b / divisor)), kModulo),
          inner(Math.trunc(c / divisor)),
          kModulo,
        );
      }
    }

    total =
      (total + multiply(Math.trunc(a / first), sum % kModulo, kModulo)) %
      kModulo;
  }

  return total;
}

const [a, b, c] = readTriple();

console.log(solve(a, b, c));
