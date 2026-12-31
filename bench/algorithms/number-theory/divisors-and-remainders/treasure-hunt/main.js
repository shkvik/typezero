import { readInts, readPair } from "../../../shared/shared.js";

const [x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();
const [x, y] = readPair();
const wide = Math.abs(x1 - x2);
const high = Math.abs(y1 - y2);

if (x > 0 && y > 0) {
  const isPossible =
    wide % x === 0 &&
    high % y === 0 &&
    Math.trunc(wide / x) % 2 === Math.trunc(high / y) % 2;

  console.log(isPossible ? "YES" : "NO");
}
