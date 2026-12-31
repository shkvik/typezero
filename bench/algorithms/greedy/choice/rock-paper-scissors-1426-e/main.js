import { readInt, readTriple } from "../../../shared/shared.js";

readInt();

const [a1, a2, a3] = readTriple();
const [b1, b2, b3] = readTriple();
const least = Math.max(0, a1 - b1 - b3, a2 - b2 - b1, a3 - b3 - b2);
const most = Math.min(a1, b2) + Math.min(a2, b3) + Math.min(a3, b1);

console.log(`${least} ${most}`);
