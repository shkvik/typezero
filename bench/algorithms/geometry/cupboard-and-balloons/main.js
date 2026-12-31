import { readPair } from "../../shared/shared.js";

const [radius, height] = readPair();

if (radius > 0) {
  const rows = Math.trunc(height / radius);
  const rest = height % radius;
  const hasThree = 4 * rest * rest >= 3 * radius * radius;

  console.log(2 * rows + (hasThree ? 3 : 2 * rest >= radius ? 2 : 1));
}
