import { readInts, readPair } from "../../../shared/shared.js";

const [, total] = readPair();
const times = readInts();
const failed = times.map((time, index) => {
  const before = times.slice(0, index).sort((a, b) => b - a);
  let sum = before.reduce((part, other) => part + other, time);
  let count = 0;

  for (const other of before) {
    if (sum <= total) {
      break;
    }

    sum -= other;
    count++;
  }

  return count;
});

console.log(failed.join(" "));
