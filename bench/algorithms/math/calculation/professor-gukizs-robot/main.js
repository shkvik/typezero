import { readPair } from "../../../shared/shared.js";

const [x1, y1] = readPair();
const [x2, y2] = readPair();

console.log(Math.max(Math.abs(x1 - x2), Math.abs(y1 - y2)));
