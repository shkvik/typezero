import { readInts } from "../../../shared/shared.js";

const [a = 1, b = 1, x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();

function band(value, size) {
  if (size <= 0) {
    return 0;
  }

  return value >= 0
    ? Math.trunc(value / size)
    : -Math.trunc((-value + size - 1) / size);
}

const sums = Math.abs(band(x1 + y1, 2 * a) - band(x2 + y2, 2 * a));
const differences = Math.abs(band(x1 - y1, 2 * b) - band(x2 - y2, 2 * b));

console.log(Math.max(sums, differences));
