import { readInts, readPair } from "../../shared/shared.js";

const [people] = readPair();
const counts = new Array(101).fill(0);

for (const type of readInts()) {
  counts[type] += 1;
}

function main() {
  let days = 0;

  for (let length = 1; length <= 100; length++) {
    const fed = counts.reduce(
      (sum, count) => sum + Math.trunc(count / length),
      0,
    );

    if (fed >= people) {
      days = length;
    }
  }

  console.log(days);
}

main();
