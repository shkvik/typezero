import { readPair } from "../../shared/shared.js";

const [apartments, inhabited] = readPair();
const free = apartments - inhabited;

console.log(
  `${free === 0 || inhabited === 0 ? 0 : 1} ${Math.min(2 * inhabited, free)}`,
);
