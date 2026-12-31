import { readPair } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [red, green] = readPair();
const least = Math.min(red, green);
const most = Math.max(red, green);
const ways = new Array(least + 1).fill(0);

function main() {
  let used = 0;

  ways[0] = 1;

  for (let level = 1; used + level <= red + green; level++) {
    used += level;

    for (let taken = Math.min(least, used); taken >= level; taken--) {
      const sum = ways[taken] + ways[taken - level];

      ways[taken] = sum >= kModulo ? sum - kModulo : sum;
    }
  }

  let towers = 0;

  for (let taken = Math.max(0, used - most); taken <= least; taken++) {
    towers += ways[taken];
  }

  console.log(towers % kModulo);
}

main();
