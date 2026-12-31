import { readPair, readTriple } from "../../../shared/shared.js";

const [yellow, blue] = readPair();
const [x, y, z] = readTriple();
const moreYellow = Math.max(0, 2 * x + y - yellow);
const moreBlue = Math.max(0, y + 3 * z - blue);

console.log(moreYellow + moreBlue);
