import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [count, most] = readPair();
const factorials = new Factorials(Math.max(count, most) + 1, kModulo);

function chains(length) {
  const free = power(length + 1, most - length + 1, kModulo);

  return multiply(free, factorials.of(length), kModulo);
}

function main() {
  let total = 1;

  for (let length = 1; length <= Math.min(count, most); length++) {
    const before = length === 1 ? 1 : chains(length - 1);
    const own = (chains(length) - before + kModulo) % kModulo;

    total =
      (total + multiply(own, factorials.arrange(count, length), kModulo)) %
      kModulo;
  }

  console.log(total);
}

main();
