import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts().sort((a, b) => a - b);
const least = [];

for (const number of numbers) {
  if (!least.some((first) => first > 0 && number % first === 0)) {
    least.push(number);
  }
}

console.log(least.length);
