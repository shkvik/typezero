import { readInts, readPair } from "../../shared/shared.js";

readPair();

const first = readInts().sort((a, b) => a - b);
const second = readInts().sort((a, b) => a - b);
const both = first.find((digit) => second.includes(digit));
const one = first[0];
const other = second[0];

console.log(both ?? Math.min(one, other) * 10 + Math.max(one, other));
