import { readInts, readPair } from "../../../shared/shared.js";

const kFar = 1000;
const [rows, columns] = readPair();
const shoes = [];

for (let row = 0; row < rows; row++) {
  shoes.push(...readInts());
}

const masks = 1 << columns;

function main() {
  let costs = new Array(masks).fill(kFar);

  costs[0] = 0;

  for (const [cell, shoe] of shoes.entries()) {
    const column = cell % Math.max(1, columns);
    const bit = 1 << column;
    const next = new Array(masks).fill(kFar);

    for (const [mask, cost] of costs.entries()) {
      if (cost === kFar) {
        continue;
      }

      if ((mask & bit) !== 0) {
        const goal = mask ^ bit;

        next[goal] = Math.min(next[goal], cost);
        continue;
      }

      if (cell + columns < shoes.length) {
        const own = cost + (shoes[cell + columns] === shoe ? 0 : 1);
        const goal = mask | bit;

        next[goal] = Math.min(next[goal], own);
      }

      if (column + 1 < columns && (mask & (2 * bit)) === 0) {
        const own = cost + (shoes[cell + 1] === shoe ? 0 : 1);
        const goal = mask | (2 * bit);

        next[goal] = Math.min(next[goal], own);
      }
    }

    costs = next;
  }

  console.log(costs[0]);
}

main();
