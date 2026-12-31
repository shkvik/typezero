import { readInts, readPair } from "../../../shared/shared.js";

const [size, times] = readPair();
const numbers = readInts();
const lengths = new Array(301).fill(0);
const rounds = Math.min(size, times);

for (let round = 0; round < rounds; round++) {
  for (const number of numbers) {
    let best = 0;

    for (let last = 0; last <= number; last++) {
      best = Math.max(best, lengths[last]);
    }

    lengths[number] = best + 1;
  }
}

const counts = numbers.map(
  (number) => numbers.filter((other) => other === number).length,
);
const longest = lengths.reduce((best, length) => Math.max(best, length), 0);

console.log(longest + (times - rounds) * Math.max(0, ...counts));
