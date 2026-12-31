import { readBigPair } from "../../../shared/shared.js";

function resistors(a, b) {
  return b === 0n ? 0n : a / b + resistors(b, a % b);
}

const [a, b] = readBigPair();

console.log(String(resistors(a, b)));
