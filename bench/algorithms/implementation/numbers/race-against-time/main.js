import { readInts } from "../../../shared/shared.js";

const [h = 0, m = 0, s = 0, ...marks] = readInts();
const hands = [(h % 12) * 3600 + m * 60 + s, m * 720 + s * 12, s * 720];
const [from = 0, to = 0] = marks
  .map((hour) => (hour % 12) * 3600)
  .sort((first, second) => first - second);
const between = hands.filter((hand) => from < hand && hand < to);

console.log([0, hands.length].includes(between.length) ? "YES" : "NO");
