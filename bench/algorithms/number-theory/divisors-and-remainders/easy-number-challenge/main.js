import { multiply, readTriple } from "../../../shared/shared.js";

const [a, b, c] = readTriple();
const divisors = new Array(a * b * c + 1).fill(0);

for (let divisor = 1; divisor <= a * b * c; divisor++) {
  for (let number = divisor; number <= a * b * c; number += divisor) {
    divisors[number] += 1;
  }
}

function main() {
  let sum = 0;

  for (let i = 1; i <= a; i++) {
    for (let j = 1; j <= b; j++) {
      for (let k = 1; k <= c; k++) {
        sum += divisors[multiply(multiply(i, j, 1073741824), k, 1073741824)];
      }
    }
  }

  console.log(sum % 1073741824);
}

main();
