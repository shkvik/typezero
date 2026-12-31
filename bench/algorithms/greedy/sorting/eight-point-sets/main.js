import { readPair } from "../../../shared/shared.js";

const points = new Set();
const xs = [];
const ys = [];

for (let index = 0; index < 8; index++) {
  const [x, y] = readPair();

  xs.push(x);
  ys.push(y);
  points.add(`${x} ${y}`);
}

const rows = [...new Set(xs)].sort((a, b) => a - b);
const columns = [...new Set(ys)].sort((a, b) => a - b);
const isMiddle = points.has(`${rows[1] ?? 0} ${columns[1] ?? 0}`);
const isFine =
  points.size === 8 && rows.length === 3 && columns.length === 3 && !isMiddle;

console.log(isFine ? "respectable" : "ugly");
