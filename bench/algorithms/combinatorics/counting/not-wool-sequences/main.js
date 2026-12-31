import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000009;
const [length, bits] = readPair();
const all = power(2, bits, kModulo);

function main() {
  let ways = 1;

  for (let index = 1; index <= length; index++) {
    const free = bits < 20 && index >= 1 << bits ? 0 : all - index + kModulo;

    ways = multiply(ways, free % kModulo, kModulo);
  }

  console.log(ways);
}

main();
