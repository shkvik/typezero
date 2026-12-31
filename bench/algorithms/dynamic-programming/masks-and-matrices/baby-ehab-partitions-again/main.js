import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts();
const sum = numbers.reduce((total, value) => total + value, 0);

function canSplit() {
  const reached = new Array(sum + 1).fill(0);

  reached[0] = 1;

  for (const value of numbers) {
    for (let total = sum; total >= value; total--) {
      if (reached[total - value] === 1) {
        reached[total] = 1;
      }
    }
  }

  return sum % 2 === 0 && reached[Math.trunc(sum / 2)] === 1;
}

if (canSplit()) {
  const lowest = numbers.map((value) => value & -value);
  const least = Math.min(4096, ...lowest);

  console.log(1);
  console.log(lowest.indexOf(least) + 1);
} else {
  console.log(0);
}
