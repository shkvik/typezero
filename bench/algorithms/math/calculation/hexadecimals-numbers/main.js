import { readInt } from "../../../shared/shared.js";

const most = readInt();

function count(value) {
  return value > most ? 0 : 1 + count(value * 10) + count(value * 10 + 1);
}

console.log(count(1));
