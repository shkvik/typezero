import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts().sort((a, b) => a - b);
const last = numbers.pop() ?? 0;
const first = numbers.shift() ?? 0;

console.log([last, ...numbers, first].join(" "));
