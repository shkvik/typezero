import { readInt } from "../../../shared/shared.js";

const size = readInt();
const numbers = [size];

for (let number = 1; number < size; number++) {
  numbers.push(number);
}

console.log(numbers.join(" "));
