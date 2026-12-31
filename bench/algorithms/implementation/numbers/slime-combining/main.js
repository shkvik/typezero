import { readInt } from "../../../shared/shared.js";

const count = readInt();
const values = [];

for (let bit = 20; bit >= 0; bit--) {
  if (((count >> bit) & 1) === 1) {
    values.push(bit + 1);
  }
}

console.log(values.join(" "));
