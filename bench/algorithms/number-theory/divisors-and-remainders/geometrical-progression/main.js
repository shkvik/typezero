import { readTriple } from "../../../shared/shared.js";

function gcd(first, second) {
  let a = first;
  let b = second;

  while (b !== 0) {
    [a, b] = [b, a % b];
  }

  return a;
}

function solve(length, low, high) {
  const width = high - low + 1;

  if (length === 1) {
    return width;
  }
  if (length === 2) {
    return width * (width - 1);
  }
  if (length > 24) {
    return 0;
  }

  const powers = [0];

  for (let base = 1; ; base++) {
    let power = 1;

    for (let index = 1; index < length && power <= high; index++) {
      power *= base;
    }

    if (power > high) {
      break;
    }

    powers.push(power);
  }

  let total = 0;

  powers.forEach((top, p) => {
    for (let q = 1; q < p; q++) {
      const bottom = powers[q] ?? 1;

      if (top === 0 || bottom === 0 || gcd(p, q) !== 1) {
        continue;
      }

      total += Math.max(
        0,
        Math.trunc(high / top) - Math.trunc((low + bottom - 1) / bottom) + 1,
      );
    }
  });

  return 2 * total;
}

const [length, low, high] = readTriple();

console.log(solve(length, low, high));
