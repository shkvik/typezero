import { readPair } from "../../shared/shared.js";

const [balls, baskets] = readPair();
const distance = (basket) => Math.abs(baskets + 1 - 2 * basket);
const order = Array.from({ length: baskets }, (_, index) => index + 1).sort(
  (first, second) =>
    distance(first) === distance(second)
      ? first - second
      : distance(first) - distance(second),
);
const chosen = [];

for (let ball = 0; ball < balls && baskets > 0; ball++) {
  chosen.push(order[ball % baskets] ?? 0);
}

console.log(chosen.join("\n"));
