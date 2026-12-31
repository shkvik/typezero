import { Series } from "../../../shared/series.js";
import { multiply, power, readPair } from "../../../shared/shared.js";

const MODULO = 998244353;
const [length, limit] = readPair();
let size = 1;

while (size <= length + 1) {
  size *= 2;
}

const under = [1, (MODULO - (Math.floor((limit + 1) / 2) % MODULO)) % MODULO];

for (let degree = 0; degree + 2 <= length; degree++) {
  const all = Math.floor((limit + degree) / 2);
  const top = multiply((all + 1) % MODULO, (((all - degree) % MODULO) + MODULO) % MODULO, MODULO);
  const bottom = multiply(degree + 1, degree + 2, MODULO);
  const ratio = multiply(top, power(bottom, MODULO - 2, MODULO), MODULO);

  under.push(multiply(MODULO - under[degree], ratio, MODULO));
}

const over = under.map((value, degree) => ((MODULO - value) * degree) % MODULO);
const series = new Series(2 * size, MODULO);

console.log(series.product(over, series.inverse(under, size), size)[length]);
