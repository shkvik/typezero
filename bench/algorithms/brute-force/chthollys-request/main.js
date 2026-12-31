import { readPair } from "../../shared/shared.js";

const [count, modulo] = readPair();

function main() {
  let sum = 0;

  for (let half = 1; half <= count; half++) {
    let value = half;

    for (let left = half; left > 0; left = Math.trunc(left / 10)) {
      value = value * 10 + (left % 10);
    }

    sum += value;
  }

  console.log(sum % Math.max(1, modulo));
}

main();
