import { readInts, readPair } from "../../../shared/shared.js";

const [, diameter] = readPair();
const points = readInts();
const kept = points.map(
  (low) =>
    points.filter((point) => point >= low && point <= low + diameter).length,
);

console.log(points.length - Math.max(0, ...kept));
