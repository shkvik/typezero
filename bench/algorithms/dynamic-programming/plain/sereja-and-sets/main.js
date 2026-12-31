import { multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, chosen] = readPair();
const powers = [1];

for (let exponent = 1; exponent <= size * size; exponent++) {
  powers.push((powers[exponent - 1] * 2) % kModulo);
}

function main() {
  let ways = new Array(size + 1).fill(0);

  ways[0] = 1;

  for (let step = 0; step < chosen; step++) {
    const next = new Array(size + 1).fill(0);

    for (let end = 1; end <= size; end++) {
      let sum = 0;

      for (let last = 0; last < end; last++) {
        const own = powers[end - last] - 1;
        const free = powers[last * (end - last)];

        sum =
          (sum + multiply(multiply(ways[last], own, kModulo), free, kModulo)) %
          kModulo;
      }

      next[end] = sum;
    }

    ways = next;
  }

  let total = 0;

  for (const [last, count] of ways.entries()) {
    total =
      (total +
        multiply(
          count,
          powers[multiply(last, size - last, kModulo)],
          kModulo,
        )) %
      kModulo;
  }

  console.log(total);
}

main();
