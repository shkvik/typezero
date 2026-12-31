import { multiply, power, readInt, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const tests = readInt();

for (let test = 0; test < tests; test++) {
  const [size, bits] = readPair();
  const half = power(2, size - 1, kModulo);

  if (size % 2 === 1) {
    console.log(power(half + 1, bits, kModulo));
    continue;
  }

  const same = (half + kModulo - 1) % kModulo;
  const all = (2 * half) % kModulo;
  let ways = 1;
  let free = 1;

  for (let bit = 0; bit < bits; bit++) {
    ways = (multiply(same, ways, kModulo) + free) % kModulo;
    free = multiply(free, all, kModulo);
  }

  console.log(ways);
}
