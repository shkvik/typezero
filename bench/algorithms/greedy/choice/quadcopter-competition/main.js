import { readPair } from "../../../shared/shared.js";

const [x1, y1] = readPair();
const [x2, y2] = readPair();
const width = Math.max(1, Math.abs(x1 - x2)) + 1;
const height = Math.max(1, Math.abs(y1 - y2)) + 1;

console.log(2 * (width + height));
