import { multiply, power, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;

function costs(people, degree) {
  const ways = new Array(degree + 1).fill(0);

  ways[0] = 1;

  for (let row = 1; row <= degree; row++) {
    for (let parts = row; parts >= 1; parts--) {
      ways[parts] =
        (multiply(ways[parts], parts, kModulo) + ways[parts - 1]) % kModulo;
    }

    ways[0] = 0;
  }

  let total = 0;
  let falling = 1;

  for (let parts = 1; parts <= Math.min(people, degree); parts++) {
    falling = multiply(falling, people - parts + 1, kModulo);

    const term = multiply(ways[parts], falling, kModulo);

    total =
      (total + multiply(term, power(2, people - parts, kModulo), kModulo)) %
      kModulo;
  }

  return total;
}

const [people, degree] = readPair();

console.log(costs(people, degree));
