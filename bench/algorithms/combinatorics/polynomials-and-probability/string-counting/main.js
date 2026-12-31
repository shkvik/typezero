import { multiply, readInt, readInts } from "../../../shared/shared.js";

const kModulo = 998244353;
const length = readInt();
const limits = readInts();
const width = Math.trunc(length / 2) + 3;
const cells = width * width;

function main() {
  let ways = [];

  for (let state = 0; state < 9; state++) {
    ways.push(new Array(cells).fill(0));
  }

  for (let first = 0; first < 3; first++) {
    for (let second = 0; second < 3; second++) {
      const x = (first === 1 ? 1 : 0) + (second === 1 ? 1 : 0);
      const y = (first === 2 ? 1 : 0) + (second === 2 ? 1 : 0);
      const count = multiply(
        first === 0 ? 24 : 1,
        second === 0 ? 24 : 1,
        kModulo,
      );

      (ways[first * 3 + second] ?? [])[x * width + y] += count;
    }
  }

  for (let size = 3; size <= length; size++) {
    const next = [];

    for (let state = 0; state < 9; state++) {
      const middle = Math.trunc(state / 3);
      const last = state % 3;
      const shift = last === 1 ? width : last === 2 ? 1 : 0;
      const row = new Array(cells).fill(0);

      for (let before = 0; before < 3; before++) {
        const factor =
          last > 0 ? (before === last ? 0 : 1) : before === 0 ? 23 : 24;
        const source = ways[before * 3 + middle] ?? [];

        if (factor === 0) {
          continue;
        }

        for (let x = 0; x < width && x <= size; x++) {
          for (let y = 0; y < width && x + y <= size; y++) {
            const cell = x * width + y;
            const count = source[cell];

            if (count > 0) {
              row[cell + shift] += count * factor;
            }
          }
        }
      }

      next.push(row.map((count) => count % kModulo));
    }

    ways = next;
  }

  const sums = new Array(cells).fill(0);

  for (const row of ways) {
    for (const [cell, count] of row.entries()) {
      sums[cell] += count;
    }
  }

  for (let x = width - 1; x >= 0; x--) {
    for (let y = width - 1; y >= 0; y--) {
      const cell = x * width + y;
      const right = y + 1 < width ? sums[cell + 1] : 0;
      const below = x + 1 < width ? sums[cell + width] : 0;
      const both = y + 1 < width && x + 1 < width ? sums[cell + width + 1] : 0;
      const sum = sums[cell] + right + below - both;

      sums[cell] = ((sum % kModulo) + kModulo) % kModulo;
    }
  }

  const above = (x, y) => (x < width && y < width ? sums[x * width + y] : 0);
  let total = sums[0];

  for (const [index, limit] of limits.entries()) {
    total += kModulo - above(limit + 1, 0);

    for (const other of limits.slice(index + 1)) {
      total += above(limit + 1, other + 1);
    }
  }

  console.log(total % kModulo);
}

main();
