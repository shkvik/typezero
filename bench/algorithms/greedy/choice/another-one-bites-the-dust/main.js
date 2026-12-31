import { readTriple } from "../../../shared/shared.js";

const [a, b, both] = readTriple();
const single = a === b ? 2 * a : 2 * Math.min(a, b) + 1;

console.log(single + 2 * both);
