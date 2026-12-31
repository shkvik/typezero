import { readInts } from "../../../shared/shared.js";

const numbers = readInts();
const distance = numbers.pop() ?? 0;
const [left = 0, middle = 0, right = 0] = numbers.sort((a, b) => a - b);
const missing = [middle - left, right - middle].map((gap) =>
  Math.max(0, distance - gap),
);

console.log(missing.reduce((sum, gap) => sum + gap, 0));
