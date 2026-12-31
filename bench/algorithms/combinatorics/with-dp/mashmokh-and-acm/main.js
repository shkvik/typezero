import { readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [most, length] = readPair();

function main() {
  let ways = new Array(most + 1).fill(1);

  for (let step = 1; step < length; step++) {
    const next = new Array(most + 1).fill(0);

    for (let number = 1; number <= most; number++) {
      for (let multiple = number; multiple <= most; multiple += number) {
        next[multiple] += ways[number];
      }
    }

    ways = next.map((count) => count % kModulo);
  }

  console.log(ways.slice(1).reduce((sum, count) => (sum + count) % kModulo, 0));
}

main();
