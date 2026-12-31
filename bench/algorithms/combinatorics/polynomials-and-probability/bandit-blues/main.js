import { Series } from "../../../shared/series.js";
import { Factorials, multiply, readTriple } from "../../../shared/shared.js";

const MODULO = 998244353;
const [bags, front, back] = readTriple();

function sizeOf(count) {
  let size = 1;
  while (size < count) {
    size *= 2;
  }
  return size;
}

/** The product of x + number for all the numbers of a range. */
function rising(series, from, to) {
  if (from > to) {
    return [1];
  }
  if (from === to) {
    return [from, 1];
  }
  const middle = Math.floor((from + to) / 2);
  return series.product(rising(series, from, middle), rising(series, middle + 1, to), sizeOf(to - from + 2));
}

const picks = front + back - 2;
if (front === 0 || back === 0 || picks > bags - 1) {
  console.log(0);
} else {
  const cycles = rising(new Series(2 * sizeOf(bags + 1), MODULO), 0, bags - 2)[picks];
  console.log(multiply(cycles, new Factorials(picks, MODULO).choose(picks, front - 1), MODULO));
}
