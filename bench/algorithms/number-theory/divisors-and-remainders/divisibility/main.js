import { readBigTriple } from "../../../shared/shared.js";

const [divisor, from, to] = readBigTriple();

function floor(value) {
  if (divisor <= 0n) {
    return 0n;
  }

  const part = value / divisor;

  return value % divisor < 0n ? part - 1n : part;
}

console.log(String(floor(to) - floor(from - 1n)));
