import { readTriple } from "../../../shared/shared.js";

const [red, green, blue] = readTriple();
const all = red + green + blue;
const most = Math.max(red, green, blue);

console.log(Math.min(Math.trunc(all / 3), all - most));
