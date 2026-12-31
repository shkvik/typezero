import { multiply, readPair } from "../../../shared/shared.js";

const [size, given] = readPair();
const modulo = Math.max(1, given);
const factorials = [1];

for (let factor = 1; factor <= size; factor++) {
  factorials.push(multiply(factorials[factor - 1], factor, modulo));
}

function main() {
  let answer = 0;

  for (let length = 1; length <= size; length++) {
    const places = size - length + 1;
    const inner = multiply(factorials[length], places, modulo);

    answer = (answer + multiply(inner, factorials[places], modulo)) % modulo;
  }

  console.log(answer);
}

main();
