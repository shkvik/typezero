import { readInts } from "../../../shared/shared.js";

const [x = 1, y = 1, from = 1, to = 1] = readInts();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

const step = Math.trunc(x / Math.max(1, common(x, y))) * y;

if (step > 0) {
  console.log(Math.trunc(to / step) - Math.trunc((from - 1) / step));
}
