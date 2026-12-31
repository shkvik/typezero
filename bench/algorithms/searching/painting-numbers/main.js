import { readInt } from "../../shared/shared.js";

const size = readInt();
const gains = [0];

for (let number = 1; number <= size; number++) {
  gains.push(-Math.trunc(size / number));
}

for (let divisor = 1; divisor <= size; divisor++) {
  for (let number = divisor; number <= size; number += divisor) {
    gains[number] += 1;
  }
}

const costs = [];

function main() {
  let sum = 0;

  for (const gain of gains.slice(1).sort((a, b) => b - a)) {
    sum += gain;
    costs.push(sum);
  }

  console.log(costs.join(" "));
}

main();
