import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, most] = readPair();
const factorials = new Factorials(size, kModulo);
const none = power(most - 1, size, kModulo);

function main() {
  let total = 0;

  for (let bad = 0; bad <= size; bad++) {
    const free = power(most, size - bad, kModulo);
    const row = multiply(free, power(most - 1, bad, kModulo), kModulo);
    const good = power((row - none + kModulo) % kModulo, size, kModulo);
    const part = multiply(factorials.choose(size, bad), good, kModulo);

    total += bad % 2 === 0 ? part : kModulo - part;
  }

  console.log(total % kModulo);
}

main();
