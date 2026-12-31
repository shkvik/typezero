import { readInts, readPair } from "../../../shared/shared.js";

const [, rent] = readPair();
const prices = readInts();
const gains = prices.map(
  (price, day) => price - (prices[day + 1] ?? price) - rent,
);

console.log(Math.max(0, ...gains));
