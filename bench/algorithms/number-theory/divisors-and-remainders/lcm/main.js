import { readInt } from "../../../shared/shared.js";

function divisorCount(value) {
  let count = 0;

  for (let divisor = 1; divisor * divisor <= value; divisor++) {
    if (value % divisor === 0) {
      count += divisor * divisor === value ? 1 : 2;
    }
  }

  return count;
}

console.log(divisorCount(readInt()));
