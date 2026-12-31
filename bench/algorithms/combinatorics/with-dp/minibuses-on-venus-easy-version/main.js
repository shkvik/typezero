import { powerBig, readBigTriple } from "../../../shared/shared.js";

const [digits, size, limit] = readBigTriple();
const base = Number(size);
const modulo = Number(limit);

/** Adds up two sets of digits modulo the base; the products are kept in two parts, so they fit into doubles. */
function product(one, other) {
  const high = new Float64Array(2 * base);
  const low = new Float64Array(2 * base);

  for (let i = 0; i < base; i++) {
    const top = Math.floor(one[i] / 32768);
    const bottom = one[i] % 32768;

    for (let j = 0; j < base; j++) {
      high[i + j] += top * other[j];
      low[i + j] += bottom * other[j];
    }

    if (i % 128 === 127) {
      for (let place = 0; place < 2 * base; place++) {
        high[place] %= modulo;
        low[place] %= modulo;
      }
    }
  }

  return Array.from({ length: base }, (_, place) => {
    const top = (high[place] + high[place + base]) % modulo;

    return (top * 32768 + (low[place] % modulo) + (low[place + base] % modulo)) % modulo;
  });
}

/** The numbers by the sum of their digits, if only some digits are allowed. */
function sums(allowed) {
  let square = allowed;
  let result = new Array(base).fill(0);

  result[0] = 1;

  for (let left = digits; left > 0n; left /= 2n) {
    if (left % 2n === 1n) {
      result = product(result, square);
    }

    square = product(square, square);
  }

  return result;
}

const halves = new Array(base).fill(-1);
const allowed = [];

for (let digit = 0; digit < base; digit++) {
  halves[(2 * digit) % base] = digit;
  allowed.push((2 * digit) % base === 0 ? 0 : 1);
}

const all = sums(new Array(base).fill(1));
const free = sums(allowed);
const rest = Number(digits % size);
let total = Number(powerBig(size, digits, limit));

for (const [sum, half] of halves.entries()) {
  const moved = (sum + rest * (base - half)) % base;

  total += modulo - (half < 0 ? all[sum] : free[moved]);
}

console.log(total % modulo);
