import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;

function solve(size, wanted) {
  const factorials = new Factorials(size, kModulo);
  // ways[current * 2 + next]: whether the values place and place + 1 are taken
  let ways = Array.from({ length: 4 }, () => new Array(size + 2).fill(0));

  ways[0]?.fill(1, 0, 1);

  for (let place = 1; place <= size; place++) {
    const next = Array.from({ length: 4 }, () => new Array(size + 2).fill(0));
    // the state before: bit 1 is the value place - 1, bit 0 is the value place
    for (const [state, counts] of ways.entries()) {
      const isBeforeFree = place > 1 && (state & 2) === 0;
      const shifted = (state & 1) * 2;

      for (let good = 0; good < place; good++) {
        const count = counts[good] % kModulo;
        if (count === 0) {
          continue;
        }

        const raise = (target, extra) => {
          const counts = next[target];

          if (counts !== undefined) {
            counts[good + extra] += count;
          }
        };

        raise(shifted, 0);

        if (isBeforeFree) {
          raise(shifted, 1);
        }
        if (place < size) {
          raise(shifted + 1, 1);
        }
      }
    }

    ways = next;
  }

  let result = 0;

  for (let good = wanted; good <= size; good++) {
    const chosen = ways.reduce((sum, counts) => sum + counts[good], 0);
    const all = multiply(chosen % kModulo, factorials.of(size - good), kModulo);
    const part = multiply(all, factorials.choose(good, wanted), kModulo);

    result += (good - wanted) % 2 === 0 ? part : kModulo - part;
  }

  return result % kModulo;
}

const [size, wanted] = readPair();

console.log(solve(size, wanted));
