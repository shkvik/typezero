import { power, readPair } from "../../../shared/shared.js";

const [length, limit] = readPair();
const prime = Math.max(1, length + 1);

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

function largest() {
  if (factors(prime)[0] !== prime) {
    return -1;
  }

  const parts = factors(length);

  for (let base = limit - 1; base > 1; base--) {
    const root = parts.every(
      (part) =>
        power(base, Math.trunc(length / Math.max(1, part)), prime) !== 1,
    );

    if (base % prime !== 0 && root) {
      return base;
    }
  }

  return -1;
}

console.log(largest());
