import { readText } from "../../shared/shared.js";

const grid = [...readText(), ...readText(), ...readText()];
const words = [];
const isNear = (one, other) =>
  one !== other &&
  Math.abs(Math.trunc(one / 3) - Math.trunc(other / 3)) <= 1 &&
  Math.abs((one % 3) - (other % 3)) <= 1;

for (const [i, a] of grid.entries()) {
  for (const [j, b] of grid.entries()) {
    for (const [k, c] of grid.entries()) {
      if (isNear(i, j) && isNear(j, k) && i !== k) {
        words.push(`${a}${b}${c}`);
      }
    }
  }
}

console.log(words.sort()[0] ?? "");
