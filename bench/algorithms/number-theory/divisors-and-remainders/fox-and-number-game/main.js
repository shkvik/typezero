import { readInt, readInts } from "../../../shared/shared.js";

const count = readInt();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

console.log(count * readInts().reduce((shared, own) => common(shared, own), 0));
