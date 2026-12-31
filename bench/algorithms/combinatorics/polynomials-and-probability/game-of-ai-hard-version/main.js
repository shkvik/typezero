import { Series } from "../../../shared/series.js";
import { multiply, readPair } from "../../../shared/shared.js";

/** The power of the equation and its slope, both in the place of a series. */
function partsOf(series, root, size) {
  const grown = series.exponent(root, size);
  const inner = series.product(root, grown, size);
  const left = series.fromOne(inner);
  const share = series.inverse(left, size);
  const whole = series.product(series.product(root, inner, size), share, size);
  const wide = series.product(root, series.sum(grown, inner), size);
  const first = series.product(inner, left, size);
  const both = series.product(series.sum(first, wide), share, size);

  return { power: series.exponent(whole, size), slope: series.product(both, share, size) };
}

function shifted(values) {
  return [0, ...values.slice(0, -1)];
}

function answers(most, modulo) {
  let size = 1;

  while (size <= most) {
    size *= 2;
  }

  const series = new Series(2 * size, modulo);
  let root = [0, 1];

  while (root.length < size) {
    const next = 2 * root.length;
    const wide = [...root, ...new Array(root.length).fill(0)];
    const parts = partsOf(series, wide, next);
    const goal = shifted(parts.power);
    const bend = series.fromOne(series.product(goal, parts.slope, next));
    const gap = goal.map((own, index) => (own - wide[index] + modulo) % modulo);

    root = series.sum(wide, series.product(gap, series.inverse(bend, next), next));
  }

  const parts = partsOf(series, root, size);
  const under = series.fromOne(series.product(shifted(parts.power), parts.slope, size));

  return series.inverse(series.product(parts.power, under, size), size);
}

const [most, modulo] = readPair();
const found = answers(Math.max(2, most), modulo);
const lines = [];
let factorial = 1;

for (let index = 1; index <= most; index++) {
  factorial = multiply(factorial, index, modulo);
  lines.push(multiply(factorial, found[index], modulo));
}

console.log(lines.join("\n"));
