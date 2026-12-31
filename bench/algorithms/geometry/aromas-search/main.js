import { absBig, minBig, readBigInts, readBigTriple } from "../../shared/shared.js";

const FAR = 40000000000000000n;
const [x0, y0, ax, ay, bx, by] = readBigInts();
const [startX, startY, time] = readBigTriple();
const start = { x: startX, y: startY };
const nodes = [];

for (let [x, y] = [x0, y0]; x <= FAR && y <= FAR; [x, y] = [x * ax + bx, y * ay + by]) {
  nodes.push({ x, y });
}

function distance(one, other) {
  return absBig(one.x - other.x) + absBig(one.y - other.y);
}

let best = 0;

for (const [index, from] of nodes.entries()) {
  for (const [count, to] of nodes.slice(index).entries()) {
    const near = minBig(distance(start, from), distance(start, to));

    if (near + distance(from, to) <= time) {
      best = Math.max(best, count + 1);
    }
  }
}

console.log(best);
