import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [size, patience] = readPair();
const factorials = new Factorials(size, kModulo);
const shares = [1];

function main() {
  let inverse = power(factorials.of(size), kModulo - 2, kModulo);
  const turned = new Array(size + 1).fill(0);

  for (let index = size; index >= 0; index--) {
    turned[index] = inverse;
    inverse = multiply(inverse, index, kModulo);
  }

  let window = 1;
  let good = 1;

  for (let length = 1; length < size; length++) {
    const running = multiply(factorials.of(length - 1), window, kModulo);
    const share = multiply(running, turned[length], kModulo);

    shares.push(share);
    good = (good + share) % kModulo;
    window += share;

    if (length >= patience) {
      window += kModulo - shares[length - patience];
    }

    window %= kModulo;
  }

  const right = multiply(good, factorials.of(size - 1), kModulo);

  console.log((factorials.of(size) - right + kModulo) % kModulo);
}

main();
