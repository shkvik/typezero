import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const cells = readInts();

function main() {
  let best = 0;

  for (let from = 0; from < cells.length; from++) {
    for (let to = from; to < cells.length; to++) {
      const ones = cells.filter((cell, index) =>
        index >= from && index <= to ? cell === 0 : cell === 1,
      ).length;

      best = Math.max(best, ones);
    }
  }

  console.log(best);
}

main();
