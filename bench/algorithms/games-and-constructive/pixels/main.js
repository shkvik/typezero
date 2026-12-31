import { readTriple } from "../../shared/shared.js";

const [a, b, c] = readTriple();
const fights = [
  [a, b],
  [b, c],
  [a, c],
]
  .filter(([x = 0, y = 0]) => x % 2 === y % 2)
  .map(([x = 0, y = 0]) => Math.max(x, y));

console.log(Math.min(a + b + c, ...fights));
