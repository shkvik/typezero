import { readInts } from "../../../shared/shared.js";

const [liters = 0, halves = 0, ones = 0, twos = 0] = readInts();

function main() {
  let ways = 0;

  for (let two = 0; two <= twos && 2 * two <= liters; two++) {
    const rest = liters - 2 * two;
    const least = Math.max(0, rest - Math.trunc(halves / 2));

    ways += Math.max(0, Math.min(ones, rest) - least + 1);
  }

  console.log(ways);
}

main();
