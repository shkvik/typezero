import { multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, value, place] = readTriple();

function main() {
  let less = value - 1;
  let greater = size - value;
  let ways = 1;
  let left = 0;
  let right = size;
  let free = size - 1;

  while (left < right) {
    const middle = Math.trunc((left + right) / 2);

    if (middle <= place) {
      if (middle < place) {
        ways = multiply(ways, Math.max(0, less), kModulo);
        less--;
        free--;
      }

      left = middle + 1;
    } else {
      ways = multiply(ways, Math.max(0, greater), kModulo);
      greater--;
      free--;
      right = middle;
    }
  }

  for (let count = 1; count <= free; count++) {
    ways = multiply(ways, count, kModulo);
  }

  console.log(ways);
}

main();
