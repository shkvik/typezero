import { readInts } from "../../shared/shared.js";

const [a = 0, b = 0, c = 0, d = 0] = readInts();
const fours = (count) => "4".repeat(Math.max(0, count));
const sevens = (count) => "7".repeat(Math.max(0, count));
const pairs = (count) => "47".repeat(Math.max(0, count));

function smallest() {
  if (c === d + 1 && a >= c && b >= c) {
    return `${fours(a - c)}${pairs(c)}${sevens(b - c)}`;
  }

  if (c === d && a > c && b >= c) {
    return `${fours(a - c - 1)}${pairs(c)}${sevens(b - c)}4`;
  }

  if (c === d && a === c && b > c) {
    return `7${pairs(c)}${sevens(b - c - 1)}`;
  }

  if (d === c + 1 && a >= d && b >= d) {
    return `7${fours(a - d)}${pairs(c)}${sevens(b - d)}4`;
  }

  return "-1";
}

console.log(smallest());
