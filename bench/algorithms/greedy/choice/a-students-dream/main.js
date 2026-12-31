import { readPair } from "../../../shared/shared.js";

const [girlLeft, girlRight] = readPair();
const [boyLeft, boyRight] = readPair();

function isComfortable(girl, boy) {
  return boy >= girl - 1 && boy <= 2 * (girl + 1);
}

const isGood =
  isComfortable(girlLeft, boyRight) || isComfortable(girlRight, boyLeft);

console.log(isGood ? "YES" : "NO");
