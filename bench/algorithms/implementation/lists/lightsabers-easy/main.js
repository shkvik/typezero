import { readInts, readPair } from "../../../shared/shared.js";

const [, colors] = readPair();
const knights = readInts();
const wanted = readInts();
const size = wanted.reduce((sum, count) => sum + count, 0);

function main() {
  let isPossible = false;

  for (let start = 0; start + size <= knights.length; start++) {
    const counts = new Array(colors).fill(0);

    for (const color of knights.slice(start, start + size)) {
      counts[color - 1] += 1;
    }

    if (counts.every((count, index) => count === wanted[index])) {
      isPossible = true;
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
