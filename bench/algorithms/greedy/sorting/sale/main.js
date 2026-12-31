import { readInts, readPair } from "../../../shared/shared.js";

const [, most] = readPair();
const prices = readInts()
  .sort((a, b) => a - b)
  .slice(0, Math.max(0, most));

console.log(prices.reduce((sum, price) => sum - Math.min(0, price), 0));
