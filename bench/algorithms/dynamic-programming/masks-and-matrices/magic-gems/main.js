import { readBigPair } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [space, split] = readBigPair();

function product(one, other) {
  const wide = new Array(Number(2n * split)).fill(0n);

  for (const [i, a] of one.entries()) {
    for (const [j, b] of other.entries()) {
      if (i + j >= 0 && i + j < wide.length) {
        wide[i + j] = ((wide[i + j] ?? 0) + a * b) % kModulo;
      }
    }
  }

  for (let degree = 2n * split - 1n; degree >= split; degree--) {
    const value = wide[degree] ?? 0;

    if (degree >= 0 && degree < wide.length) {
      wide[degree] = 0n;
    }
    if (degree - 1n >= 0 && degree - 1n < wide.length) {
      wide[degree - 1n] = ((wide[degree - 1n] ?? 0) + value) % kModulo;
    }
    if (degree - split >= 0 && degree - split < wide.length) {
      wide[degree - split] = ((wide[degree - split] ?? 0) + value) % kModulo;
    }
  }

  return wide.slice(0, Number(split));
}

function main() {
  let square = new Array(Number(split)).fill(0n);
  let result = new Array(Number(split)).fill(0n);

  if (1n >= 0 && 1n < square.length) {
    square[1n] = 1n;
  }
  if (0n >= 0 && 0n < result.length) {
    result[0n] = 1n;
  }

  for (let left = space; left > 0n; left /= 2n) {
    if (left % 2n === 1n) {
      result = product(result, square);
    }

    square = product(square, square);
  }

  console.log(
    String(result.reduce((sum, value) => (sum + value) % kModulo, 0n)),
  );
}

main();
