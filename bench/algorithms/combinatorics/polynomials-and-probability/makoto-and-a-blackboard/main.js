import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [number, steps] = readPair();
const shares = [0];

for (let count = 1; count <= 60; count++) {
  shares.push(power(count, kModulo - 2, kModulo));
}

function expected(prime, count) {
  let values = [1];

  for (let index = 1; index <= count; index++) {
    values.push(multiply(values[index - 1], prime % kModulo, kModulo));
  }

  for (let step = 0; step < steps; step++) {
    let sum = 0;

    values = values.map((value, index) => {
      sum = (sum + value) % kModulo;

      return multiply(sum, shares[index + 1], kModulo);
    });
  }

  return values[count];
}

function main() {
  let rest = number;
  let answer = 1;

  for (let factor = 2; factor * factor <= rest; factor++) {
    let count = 0;

    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
      count++;
    }

    if (count > 0) {
      answer = multiply(answer, expected(factor, count), kModulo);
    }
  }

  if (rest > 1) {
    answer = multiply(answer, expected(rest, 1), kModulo);
  }

  console.log(answer);
}

main();
