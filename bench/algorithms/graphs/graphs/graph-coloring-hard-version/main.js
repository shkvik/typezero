import { Series } from "../../../shared/series.js";
import { multiply, readInt } from "../../../shared/shared.js";

const MODULO = 998244353;
const vertices = readInt();
let whole = 1;

while (whole <= vertices) {
  whole *= 2;
}

const field = new Series(2 * whole, MODULO);
/** Newton's method for the series C with exp(C) = 2C + 1 - x: each step doubles the known terms. */
let known = [0, 1];

for (let size = 4; size <= whole; size *= 2) {
  known = [...known, ...new Array(size / 2).fill(0)];

  const grown = field.exponent(known, size);
  const over = known.map((value, index) => {
    const extra = index === 0 ? 1 : index === 1 ? -1 : 0;

    return (2 * value + extra - grown[index] + 2 * MODULO) % MODULO;
  });
  const under = Array.from(grown, (value, index) => (index === 0 ? 1 : (MODULO - value) % MODULO));
  const step = field.product(over, field.inverse(under, size), size);

  known = known.map((value, index) => (value - step[index] + MODULO) % MODULO);
}

let answer = (2 * known[vertices]) % MODULO;

for (let index = 2; index <= vertices; index++) {
  answer = multiply(answer, index, MODULO);
}

console.log((answer - 2 + MODULO) % MODULO);
