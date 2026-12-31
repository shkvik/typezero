import { multiply, readBigTriple } from "../../../shared/shared.js";

const MODULO = 998244353;
const MASKS = 1024;
const [low, high, limit] = readBigTriple();

/** The set of digits after one more; the noughts in front do not count. */
function extended(mask, digit) {
  return mask === 0 && digit === 0 ? 0 : mask | (1 << digit);
}

function fits(mask) {
  return mask.toString(2).replaceAll("0", "").length <= Number(limit);
}

function total(top) {
  let counts = new Array(MASKS).fill(0);
  let sums = new Array(MASKS).fill(0);
  let border = 0;
  let value = 0;

  for (const own of String(top).split("").map(Number)) {
    const nextCounts = new Array(MASKS).fill(0);
    const nextSums = new Array(MASKS).fill(0);

    for (let mask = 0; mask < MASKS; mask++) {
      for (let digit = 0; digit < 10; digit++) {
        const next = extended(mask, digit);

        nextCounts[next] = (nextCounts[next] + counts[mask]) % MODULO;
        nextSums[next] = (nextSums[next] + sums[mask] * 10 + digit * counts[mask]) % MODULO;
      }
    }

    for (let digit = 0; digit < own; digit++) {
      const next = extended(border, digit);

      nextCounts[next]++;
      nextSums[next] = (nextSums[next] + value * 10 + digit) % MODULO;
    }

    border = extended(border, own);
    value = (multiply(value, 10, MODULO) + own) % MODULO;
    counts = nextCounts;
    sums = nextSums;
  }

  const inside = sums.reduce((sum, own, mask) => (fits(mask) ? sum + own : sum), 0);

  return (inside + (fits(border) ? value : 0)) % MODULO;
}

console.log((total(high) - total(low - 1n) + MODULO) % MODULO);
