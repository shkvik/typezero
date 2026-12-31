import { Factorials, multiply, readBigInts } from "../../../shared/shared.js";

const MODULO = 1000000007;
const [length, low, high, xor] = readBigInts();
const count = Number(length);
const most = 2 * count + 2;
const factorials = new Factorials(count, MODULO);

function bitOf(value, bit) {
  return Number((value >> BigInt(bit)) & 1n);
}

/** The arrays with the given xor and a sum up to the limit, bit after bit from the highest one. */
function upTo(limit) {
  let ways = new Array(most + 1).fill(0);

  ways[0] = 1;

  for (let bit = 60; bit >= 0; bit--) {
    const next = new Array(most + 1).fill(0);

    for (const [left, way] of ways.entries()) {
      if (way === 0) {
        continue;
      }

      const room = Math.min(most, 2 * left + bitOf(limit, bit));

      for (let ones = bitOf(xor, bit); ones <= Math.min(room, count); ones += 2) {
        next[room - ones] = (next[room - ones] + multiply(way, factorials.choose(count, ones), MODULO)) % MODULO;
      }
    }

    ways = next;
  }

  return ways.reduce((sum, way) => (sum + way) % MODULO, 0);
}

console.log((upTo(high) - upTo(low - 1n) + MODULO) % MODULO);
