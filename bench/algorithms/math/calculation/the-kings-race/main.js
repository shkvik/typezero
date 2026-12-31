import {
  maxBig,
  minBig,
  readBigInt,
  readBigPair,
} from "../../../shared/shared.js";

const size = readBigInt();
const [x, y] = readBigPair();
const white = maxBig(x, y) - 1n;
const black = size - minBig(x, y);

console.log(white <= black ? "White" : "Black");
