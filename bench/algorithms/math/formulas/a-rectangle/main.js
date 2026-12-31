import { readBigInts } from "../../../shared/shared.js";

const [x1 = 0n, y1 = 0n, x2 = 0n, y2 = 0n] = readBigInts();
const wide = (x2 - x1) / 2n;
const high = (y2 - y1) / 2n;

console.log(String((wide + 1n) * (high + 1n) + wide * high));
