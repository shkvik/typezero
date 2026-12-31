import { readInt, readPair } from "../../../shared/shared.js";

const tests = readInt();

for (let test = 0; test < tests; test++) {
  const [low, high] = readPair();
  const size = high - low + 1;
  const divisors = new Array(high + 1).fill(0);
  let bad = 0;

  for (let divisor = low; divisor <= high; divisor++) {
    for (let number = 2 * divisor; number <= high; number += divisor) {
      bad += divisors[number];
      divisors[number] += 1;
    }
  }

  bad += Math.max(0, Math.trunc(high / 6) - Math.trunc((low + 2) / 3) + 1);
  bad += Math.max(0, Math.trunc(high / 15) - Math.trunc((low + 5) / 6) + 1);
  console.log(Math.trunc((size * (size - 1) * (size - 2)) / 6) - bad);
}
