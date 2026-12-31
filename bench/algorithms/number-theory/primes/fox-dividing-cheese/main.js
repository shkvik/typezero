import { readPair } from "../../../shared/shared.js";

const [first, second] = readPair();

function split(weight) {
  const counts = [];
  let rest = weight;

  for (const factor of [2, 3, 5]) {
    let count = 0;

    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
      count++;
    }

    counts.push(count);
  }

  counts.push(rest);

  return counts;
}

const one = split(first);
const other = split(second);
const steps = one
  .slice(0, 3)
  .reduce((sum, count, index) => sum + Math.abs(count - other[index]), 0);

console.log(one[3] === other[3] ? steps : -1);
