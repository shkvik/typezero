import { readInt } from "../../../shared/shared.js";

const a = readInt();
const b = readInt();
const c = readInt();

console.log(Math.max(a + b + c, a * b * c, (a + b) * c, a * (b + c)));
