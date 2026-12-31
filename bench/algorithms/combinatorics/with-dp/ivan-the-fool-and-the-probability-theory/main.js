import { readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [rows, columns] = readPair();
const ways = [1, 1];

for (let size = 2; size <= Math.max(rows, columns); size++) {
  ways.push((ways[size - 1] + ways[size - 2]) % kModulo);
}

console.log((2 * (ways[rows] + ways[columns] - 1 + kModulo)) % kModulo);
