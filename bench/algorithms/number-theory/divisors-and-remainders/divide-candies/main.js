import { readPair } from "../../../shared/shared.js";

const [size, parts] = readPair();
const counts = new Array(parts).fill(0);
for (let number = 1; number <= parts; number++) {
  counts[(number * number) % parts] += Math.floor(size / parts) + (number <= size % parts ? 1 : 0);
}
let pairs = 0n;
for (let rest = 0; rest < parts; rest++) {
  pairs += BigInt(counts[rest]) * BigInt(counts[(parts - rest) % parts]);
}
console.log(String(pairs));
