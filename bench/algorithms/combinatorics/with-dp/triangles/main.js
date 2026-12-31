import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 1000000009;

function routes(levels) {
  let half = 2;
  let product = 1;
  let power = 4;

  for (let level = 4; level <= levels; level += 2) {
    product = multiply(product, power - 3 + kModulo, kModulo);
    power = (power * 2) % kModulo;
    half = (half + 4 * product) % kModulo;
  }

  return (2 * ((multiply(half, half, kModulo) + 1) % kModulo)) % kModulo;
}

console.log(routes(readInt()));
