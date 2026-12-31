import { readInt } from "../../../shared/shared.js";

const size = readInt();
const divisors = new Array(size + 1).fill(0);

function main() {
  let count = 0;

  for (let number = 2; number <= size; number++) {
    if (divisors[number] === 0) {
      for (let multiple = 2 * number; multiple <= size; multiple += number) {
        divisors[multiple] += 1;
      }
    }

    if (divisors[number] === 2) {
      count++;
    }
  }

  console.log(count);
}

main();
