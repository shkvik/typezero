import { readInts } from "../../../shared/shared.js";

const [, , x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();
const across = Math.abs(x1 - x2);
const down = Math.abs(y1 - y2);
const isFar = across > 4 || down > 4 || across + down >= 7;

console.log(isFar ? "Second" : "First");
