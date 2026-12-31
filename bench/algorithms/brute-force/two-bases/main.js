import { readInts, readPair } from "../../shared/shared.js";

function readNumber() {
  const [, base] = readPair();

  return readInts().reduce((value, digit) => value * base + digit, 0);
}

const x = readNumber();
const y = readNumber();

console.log(x < y ? "<" : x > y ? ">" : "=");
