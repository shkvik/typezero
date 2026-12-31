import { power, readPair } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [prime, factor] = readPair();

function cycles() {
  if (factor === 0) {
    return prime - 1;
  }

  if (factor === 1 || prime <= 0) {
    return prime;
  }

  let length = 1;

  for (let value = factor; value !== 1; value = (value * factor) % prime) {
    length++;
  }

  return Math.trunc((prime - 1) / Math.max(1, length));
}

console.log(power(prime, cycles(), kModulo));
