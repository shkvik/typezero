import { readInt, readInts } from "../../../shared/shared.js";

const size = readInt();
const numbers = readInts();
const isPossible =
  size % 2 === 1 && numbers[0] % 2 === 1 && numbers[size - 1] % 2 === 1;

console.log(isPossible ? "Yes" : "No");
