import { readBigInts } from "../../../shared/shared.js";

const kModulo = 998244353n;
const [size = 0n, start = 0n, x = 0n, y = 0n, m = 1n, k = 1n] = readBigInts();

function checksum() {
  if (m <= 0n) {
    return 0n;
  }

  const sums = new Array(Number(k + 1n)).fill(0n);
  let value = start;
  let result = 0n;

  for (let index = 1n; index <= size; index++) {
    for (let level = k; level >= 1n; level--) {
      const added = (sums[level] ?? 0) + (sums[level - 1n] ?? 0);

      if (level >= 0 && level < sums.length) {
        sums[level] = (level === 1n ? added + value : added) % kModulo;
      }
    }

    if (0n >= 0 && 0n < sums.length) {
      sums[0n] = ((sums[0n] ?? 0) + value) % kModulo;
    }
    result ^= (sums[k] ?? 0) * index;
    value = (value * x + y) % m;
  }

  return result;
}

console.log(String(checksum()));
