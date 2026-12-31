import { readInt } from "../../shared/shared.js";

const number = readInt();
const triangular = new Set();

for (let row = 1; Math.trunc((row * (row + 1)) / 2) < number; row++) {
  triangular.add(Math.trunc((row * (row + 1)) / 2));
}

const isFunky = [...triangular].some((one) => triangular.has(number - one));

console.log(isFunky ? "YES" : "NO");
