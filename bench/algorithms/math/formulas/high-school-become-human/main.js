import { readPair } from "../../../shared/shared.js";

const [x, y] = readPair();
const isPair = Math.min(x, y) === 2 && Math.max(x, y) === 4;

if (x === y || isPair) {
  console.log("=");
} else if (x > 0 && y > 0) {
  const first = y * Math.log(x);
  const second = x * Math.log(y);

  console.log(first < second ? "<" : ">");
}
