import { readInt } from "../../../shared/shared.js";

const place = readInt();
const numbers = [];

for (let number = 1; number <= 3000; number++) {
  numbers.push(String(number));
}

console.log(numbers.join("").at(place - 1) ?? "");
