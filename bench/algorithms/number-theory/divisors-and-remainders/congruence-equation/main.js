import { multiply, power, readInts } from "../../../shared/shared.js";

const [a = 1, b = 1, modulo = 2, most = 1] = readInts();

function answers() {
  if (modulo <= 1) {
    return 0;
  }

  const inverse = power(a, modulo - 2, modulo);
  const period = modulo * (modulo - 1);
  let value = b;
  let count = 0;

  for (let index = 1; index < modulo; index++) {
    value = multiply(value, inverse, modulo);

    const turns = (((index - value) % modulo) + modulo) % modulo;
    const first = index + (modulo - 1) * turns;

    if (first <= most && period > 0) {
      count += Math.trunc((most - first) / period) + 1;
    }
  }

  return count;
}

console.log(answers());
