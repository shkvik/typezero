import { Series } from "../../../shared/series.js";
import { Factorials, multiply, power, readPair } from "../../../shared/shared.js";

const MODULO = 998244353;
const [length, degree] = readPair();
const factorials = new Factorials(degree, MODULO);
let size = 1;
while (size <= degree) {
  size *= 2;
}
const signs = [];
const powers = [];
for (let index = 0; index <= degree; index++) {
  const share = power(factorials.of(index), MODULO - 2, MODULO);
  signs.push(index % 2 === 0 ? share : MODULO - share);
  powers.push(multiply(power(index, degree, MODULO), share, MODULO));
}
const parts = new Series(2 * size, MODULO).product(signs, powers, size);
let falling = 1;
let total = 0;
for (let count = 1; count <= Math.min(degree, length); count++) {
  falling = multiply(falling, (length - count + 1) % MODULO, MODULO);
  const rest = power(length + 1, length - count, MODULO);
  total = (total + multiply(multiply(parts[count], falling, MODULO), rest, MODULO)) % MODULO;
}
console.log(total);
