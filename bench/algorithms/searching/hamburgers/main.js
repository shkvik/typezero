import { readInt, readInts, readText } from "../../shared/shared.js";

const recipe = [...readText()];
const needed = ["B", "S", "C"].map(
  (kind) => recipe.filter((letter) => letter === kind).length,
);
const kitchen = readInts();
const prices = readInts();
const rubles = readInt();

function main() {
  let low = 0;
  let high = 10000000000000;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);
    const cost = needed.reduce(
      (sum, count, index) =>
        sum + Math.max(0, count * middle - kitchen[index]) * prices[index],
      0,
    );

    if (cost <= rubles) {
      low = middle;
    } else {
      high = middle;
    }
  }

  console.log(low);
}

main();
