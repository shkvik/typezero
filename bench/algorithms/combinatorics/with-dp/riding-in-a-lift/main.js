import { readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [floors = 0, start = 0, secret = 0, trips = 0] = readInts();

function main() {
  let ways = new Array(floors + 1).fill(0);

  ways[start] = 1;

  for (let trip = 0; trip < trips; trip++) {
    const sums = [0];

    for (let floor = 1; floor <= floors; floor++) {
      sums.push((sums[floor - 1] + ways[floor]) % kModulo);
    }

    const next = new Array(floors + 1).fill(0);

    for (let floor = 1; floor <= floors; floor++) {
      if (floor === secret) {
        continue;
      }

      const isBelow = floor < secret;
      const low = isBelow ? 1 : Math.trunc((floor + secret) / 2) + 1;
      const high = isBelow ? Math.trunc((floor + secret - 1) / 2) : floors;
      const sum = sums[high] - sums[low - 1] - ways[floor];

      next[floor] = (sum + 2 * kModulo) % kModulo;
    }

    ways = next;
  }

  console.log(ways.reduce((sum, count) => (sum + count) % kModulo, 0));
}

main();
