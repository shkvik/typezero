import { readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [first = 0, second = 0, range = 0, turns = 0] = readInts();
const width = 2 * range + 1;
const size = 4 * range * turns + 1;

function main() {
  let ways = new Array(size).fill(0);

  ways[0] = 1;

  for (let turn = 0; turn < 2 * turns; turn++) {
    const next = new Array(size).fill(0);
    const most = Math.min(size, (turn + 1) * 2 * range + 1);
    let sum = 0;

    for (let place = 0; place < most; place++) {
      sum += ways[place];

      if (place >= width) {
        sum -= ways[place - width];
      }

      sum %= kModulo;
      next[place] = sum < 0 ? sum + kModulo : sum;
    }

    ways = next;
  }

  const least = Math.max(0, 2 * range * turns + second - first + 1);

  console.log(
    ways.slice(least).reduce((sum, count) => (sum + count) % kModulo, 0),
  );
}

main();
