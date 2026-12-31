import { readInts } from "../../../shared/shared.js";

const numbers = readInts();
const from = numbers[4] ?? 0;
const to = numbers[5] ?? 0;
const smallest = Math.min(...numbers.slice(0, 4)) ?? 0;

console.log(Math.max(0, Math.min(to, smallest - 1) - from + 1));
