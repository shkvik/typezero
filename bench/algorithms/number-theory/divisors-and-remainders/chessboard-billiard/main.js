import { readPair } from "../../../shared/shared.js";

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

const [rows, columns] = readPair();

console.log(common(rows - 1, columns - 1) + 1);
