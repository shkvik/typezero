import {
  Factorials,
  multiply,
  readInt,
  readInts,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const most = readInt();
const needed = readInts();
const factorials = new Factorials(most, kModulo);

function main() {
  let ways = new Array(most + 1).fill(0);

  ways[0] = 1;

  for (let digit = 9; digit >= 0; digit--) {
    const next = new Array(most + 1).fill(0);

    for (let length = 0; length <= most; length++) {
      let sum = 0;

      for (let count = needed[digit]; count <= length; count++) {
        const places = digit === 0 ? length - 1 : length;

        if (places >= 0) {
          const chosen = factorials.choose(places, count);

          sum =
            (sum + multiply(ways[length - count], chosen, kModulo)) % kModulo;
        }
      }

      next[length] = sum;
    }

    ways = next;
  }

  console.log(ways.slice(1).reduce((sum, count) => (sum + count) % kModulo, 0));
}

main();
