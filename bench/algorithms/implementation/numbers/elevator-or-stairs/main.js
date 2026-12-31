import { readInts } from "../../../shared/shared.js";

const input = readInts();
const own = input[0];
const stairs = Math.abs(own - input[1]);
const waiting = Math.abs(own - input[2]);
const lift = (stairs + waiting) * input[4] + 3 * input[5];

console.log(lift <= stairs * input[3] ? "YES" : "NO");
