import { readText } from "../../shared/shared.js";

const word = readText();
const shifts = new Set();

for (let shift = 0; shift < word.length; shift++) {
  shifts.add(`${word.slice(shift)}${word.slice(0, shift)}`);
}

console.log(shifts.size);
