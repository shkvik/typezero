import { readInts } from "../../../shared/shared.js";

const [a = 1, b = 1, c = 1, d = 1] = readInts();

function next() {
  if (b - a === c - b && c - b === d - c) {
    return 2 * d - c;
  }

  const isGeometric = b * b === a * c && c * c === b * d;

  return isGeometric && c > 0 && (d * d) % c === 0
    ? Math.trunc((d * d) / c)
    : 42;
}

console.log(next());
