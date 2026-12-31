import { readPair } from "../../../shared/shared.js";

const [from, to] = readPair();
const found = [];

for (let twos = 1; twos <= to; twos *= 2) {
  for (let value = twos; value <= to; value *= 3) {
    if (value >= from) {
      found.push(value);
    }
  }
}

console.log(found.length);
