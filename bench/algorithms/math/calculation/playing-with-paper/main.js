import { readPair } from "../../../shared/shared.js";

function ships(a, b) {
  return b === 0 ? 0 : Math.trunc(a / b) + ships(b, a % b);
}

const [a, b] = readPair();

console.log(ships(a, b));
