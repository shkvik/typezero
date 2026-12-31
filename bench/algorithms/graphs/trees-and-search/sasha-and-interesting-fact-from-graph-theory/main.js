import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;

function powersOf(base, size) {
  const powers = [1];

  for (let index = 0; index < size; index++) {
    powers.push(multiply(powers[index], base, kModulo));
  }

  return powers;
}

function solve(vertices, distance) {
  const factorials = new Factorials(1000000, kModulo);
  const weights = powersOf(distance, vertices);
  const forests = powersOf(vertices, vertices);
  let total = 0;

  for (let edges = 1; edges < vertices && edges <= distance; edges++) {
    const rest = vertices - edges - 1;
    const path = multiply(
      factorials.arrange(vertices - 2, edges - 1),
      factorials.choose(distance - 1, edges - 1),
      kModulo,
    );
    const trees =
      rest === 0 ? 1 : multiply(edges + 1, forests[rest - 1], kModulo);

    total =
      (total +
        multiply(multiply(path, weights[rest], kModulo), trees, kModulo)) %
      kModulo;
  }

  return total;
}

const [vertices, distance] = readPair();

console.log(solve(vertices, distance));
