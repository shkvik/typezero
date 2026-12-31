import { Factorials, multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 998244353;
const [a, b, c] = readTriple();
const factorials = new Factorials(5000, kModulo);

function bridges(one, other) {
  let ways = 0;

  for (let count = 0; count <= Math.min(one, other); count++) {
    const chosen = factorials.choose(one, count);

    ways =
      (ways + multiply(chosen, factorials.arrange(other, count), kModulo)) %
      kModulo;
  }

  return ways;
}

const first = multiply(bridges(a, b), bridges(b, c), kModulo);

console.log(multiply(first, bridges(a, c), kModulo));
