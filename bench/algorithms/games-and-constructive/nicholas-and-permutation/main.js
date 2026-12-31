import { readInt, readInts } from "../../shared/shared.js";

const size = readInt();
const numbers = readInts();
const first = numbers.indexOf(1);
const last = numbers.indexOf(size);

console.log(Math.max(first, last, size - 1 - first, size - 1 - last));
