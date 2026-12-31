import { readInts, readPair } from "../../../shared/shared.js";

const [, volume] = readPair();
const mugs = readInts();
const sum = mugs.reduce((total, mug) => total + mug, 0);

console.log(sum - Math.max(0, ...mugs) <= volume ? "YES" : "NO");
