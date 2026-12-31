import { readInt } from "../../../shared/shared.js";

const size = readInt();
const numbers = new Array(size + 1).fill(-1);

for (let number = size; number >= 0; number--) {
  if (numbers[number] >= 0) {
    continue;
  }

  let whole = 1;

  while (whole <= number) {
    whole *= 2;
  }

  const other = number ^ (whole - 1);

  numbers[number] = other;
  numbers[other] = number;
}

console.log(size * (size + 1));
console.log(numbers.join(" "));
