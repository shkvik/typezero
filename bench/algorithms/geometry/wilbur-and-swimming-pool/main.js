import { readInt, readPair } from "../../shared/shared.js";

const count = readInt();
const xs = new Set();
const ys = new Set();

for (let index = 0; index < count; index++) {
  const [x, y] = readPair();

  xs.add(x);
  ys.add(y);
}

const [x1 = 0, x2 = 0] = xs;
const [y1 = 0, y2 = 0] = ys;
const isKnown = xs.size === 2 && ys.size === 2;

console.log(isKnown ? Math.abs(x1 - x2) * Math.abs(y1 - y2) : -1);
