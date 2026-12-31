import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;

function pathsIn(height) {
  let ways = [1, 1];

  for (let level = 2; level <= height; level++) {
    const most = height - level + 2;
    const both = new Array(most + 1).fill(0);

    for (const [left, first] of ways.entries()) {
      for (const [right, second] of ways.entries()) {
        if (left + right > most) {
          break;
        }

        if (left + right >= 0 && left + right < both.length) {
          both[left + right] += multiply(first, second, kModulo);
        }
      }
    }

    const next = new Array(most + 1).fill(0);

    for (const [count, sum] of both.entries()) {
      const pairs = sum % kModulo;

      if (count >= 0 && count < next.length) {
        next[count] += pairs * (2 * count + 1);
      }
      if (count + 1 >= 0 && count + 1 < next.length) {
        next[count + 1] += pairs;
      }
      if (count - 1 >= 0 && count - 1 < next.length) {
        next[count - 1] += pairs * multiply(count, count - 1, kModulo);
      }
    }

    ways = next.map((value) => value % kModulo);
  }

  return ways[1] ?? 0;
}

console.log(pathsIn(readInt()));
