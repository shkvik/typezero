import { readInts, readPair } from "../../../shared/shared.js";

function changesFor(values, period) {
  let changes = 0;

  for (let start = 0; start < period; start++) {
    const group = values.filter((_, index) => index % period === start);
    const ones = group.filter((value) => value === 1).length;

    changes += Math.min(ones, group.length - ones);
  }

  return changes;
}

const [, period] = readPair();

console.log(changesFor(readInts(), period));
