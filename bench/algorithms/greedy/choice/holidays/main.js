import { readInt } from "../../../shared/shared.js";

const days = readInt();
const weeks = Math.trunc(days / 7);
const rest = days % 7;

console.log(2 * weeks + Math.max(0, rest - 5), 2 * weeks + Math.min(2, rest));
