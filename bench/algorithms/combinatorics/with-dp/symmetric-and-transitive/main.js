import { readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const size = readInt();

function main() {
  let row = [1];

  for (let step = 0; step < size; step++) {
    const next = [row[row.length - 1]];

    for (const [index, own] of row.entries()) {
      next.push((next[index] + own) % kModulo);
    }

    row = next;
  }

  console.log((row[row.length - 1] - row[0] + kModulo) % kModulo);
}

main();
