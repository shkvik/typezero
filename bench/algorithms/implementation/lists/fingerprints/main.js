import { readInts, readPair } from "../../../shared/shared.js";

readPair();

const digits = readInts();
const keys = readInts();

console.log(digits.filter((digit) => keys.includes(digit)).join(" "));
