import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts();
const signs = numbers
  .slice(1)
  .map((number, index) => Math.sign(number - numbers[index]));
const isUnimodal = signs.every(
  (sign, index) => index === 0 || sign <= signs[index - 1],
);

console.log(isUnimodal ? "YES" : "NO");
