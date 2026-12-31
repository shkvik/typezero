import { readInts } from "../../shared/shared.js";

const segments = [];

for (let index = 0; index < 4; index++) {
  const [x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();

  segments.push({
    x1: Math.min(x1, x2),
    y1: Math.min(y1, y2),
    x2: Math.max(x1, x2),
    y2: Math.max(y1, y2),
  });
}

const kFar = 2000000000;
const left = Math.min(kFar, ...segments.map((segment) => segment.x1));
const right = Math.max(-kFar, ...segments.map((segment) => segment.x2));
const low = Math.min(kFar, ...segments.map((segment) => segment.y1));
const high = Math.max(-kFar, ...segments.map((segment) => segment.y2));
const has = (x1, y1, x2, y2) =>
  segments.some(
    (segment) =>
      segment.x1 === x1 &&
      segment.y1 === y1 &&
      segment.x2 === x2 &&
      segment.y2 === y2,
  );
const isWhole =
  left < right &&
  low < high &&
  has(left, low, right, low) &&
  has(left, high, right, high) &&
  has(left, low, left, high) &&
  has(right, low, right, high);

console.log(isWhole ? "YES" : "NO");
