import { readInts } from "../../shared/shared.js";

const sticks = readInts().sort((a, b) => a - b);
const gaps = [0, 1].map(
  (place) => sticks[place] + sticks[place + 1] - sticks[place + 2],
);
const best = Math.max(-1000, ...gaps);

console.log(best > 0 ? "TRIANGLE" : best === 0 ? "SEGMENT" : "IMPOSSIBLE");
