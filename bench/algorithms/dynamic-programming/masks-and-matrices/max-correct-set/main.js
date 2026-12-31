import { readTriple } from "../../../shared/shared.js";

function largest(size, x, y) {
  const period = x + y;
  const window = Math.max(x, y);
  const full = (1 << window) - 1;
  const blocked = (1 << (x - 1)) | (1 << (y - 1));
  let best = new Array(full + 1).fill(-1);
  let next = new Array(full + 1).fill(-1);

  if (period <= 0) {
    return 0;
  }

  best[0] = 0;

  for (let place = 0; place < period; place++) {
    const gain = Math.trunc(size / period) + (place < size % period ? 1 : 0);

    next.fill(-1);

    for (let mask = 0; mask <= full; mask++) {
      const value = best[mask];

      if (value < 0) {
        continue;
      }

      const moved = (mask << 1) & full;

      next[moved] = Math.max(next[moved], value);

      if ((mask & blocked) === 0) {
        next[moved | 1] = Math.max(next[moved | 1], value + gain);
      }
    }

    const old = best;

    best = next;
    next = old;
  }

  return best.reduce((most, value) => Math.max(most, value), 0);
}

const [size, x, y] = readTriple();

console.log(largest(size, x, y));
