import { readPair } from "../../../shared/shared.js";

function gcd(first, second) {
  return second === 0 ? first : gcd(second, first % second);
}

function stops(restaurants, gap, a, b) {
  const circle = restaurants * gap;
  const found = [];

  for (const shift of [a + b, a - b, b - a, -a - b]) {
    for (let index = 0; index <= restaurants; index++) {
      const step = shift + index * gap;

      if (step > 0) {
        const common = gcd(step, circle);

        found.push(common === 0 ? 1 : Math.trunc(circle / common));
      }
    }
  }

  return found;
}

const [restaurants, gap] = readPair();
const [a, b] = readPair();
const all = stops(restaurants, gap, a, b).sort((one, other) => one - other);

console.log(all.at(0) ?? 1, all.at(-1) ?? 1);
