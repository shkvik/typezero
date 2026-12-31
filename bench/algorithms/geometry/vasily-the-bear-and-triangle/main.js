import { readPair } from "../../shared/shared.js";

const [x, y] = readPair();
const side = Math.abs(x) + Math.abs(y);
const high = y > 0 ? side : -side;

console.log(x > 0 ? `0 ${high} ${side} 0` : `${-side} 0 0 ${high}`);
