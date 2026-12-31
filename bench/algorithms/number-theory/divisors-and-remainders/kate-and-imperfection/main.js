import { readInt } from "../../../shared/shared.js";

const size = readInt();
const largest = new Array(size + 1).fill(1);

for (let divisor = 1; divisor <= size; divisor++) {
  for (let multiple = 2 * divisor; multiple <= size; multiple += divisor) {
    largest[multiple] = divisor;
  }
}

console.log(
  largest
    .slice(2)
    .sort((a, b) => a - b)
    .join(" "),
);
