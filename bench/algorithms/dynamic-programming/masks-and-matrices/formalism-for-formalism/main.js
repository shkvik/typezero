import { readInt, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const length = readInt();
const pairs = readInt();
const near = new Array(10).fill(0);

for (let pair = 0; pair < pairs; pair++) {
  const [first, second] = readPair();

  near[first] = near[first] | (1 << second);
  near[second] = near[second] | (1 << first);
}

function main() {
  let ways = new Array(1024).fill(0);

  ways[0] = 1;

  for (let place = 0; place < length; place++) {
    const next = new Array(1024).fill(0);

    for (const [mask, count] of ways.entries()) {
      const own = count % kModulo;

      if (own === 0) {
        continue;
      }

      for (let digit = 0; digit < 10; digit++) {
        if (((mask >> digit) & 1) === 0) {
          const lower = (1 << digit) - 1;

          next[near[digit] & (lower | mask)] += own;
        }
      }
    }

    ways = next;
  }

  console.log(ways.reduce((sum, count) => (sum + count) % kModulo, 0));
}

main();
