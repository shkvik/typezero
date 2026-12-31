import { readInt } from "../../../shared/shared.js";

const size = readInt();
const even = "C.".repeat(Math.max(0, Math.trunc(size / 2) + 1)).slice(0, size);
const odd = ".C".repeat(Math.max(0, Math.trunc(size / 2) + 1)).slice(0, size);

console.log(Math.trunc((size * size + 1) / 2));

for (let row = 0; row < size; row++) {
  console.log(row % 2 === 0 ? even : odd);
}
