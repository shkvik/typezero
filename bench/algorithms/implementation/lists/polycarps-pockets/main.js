import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const coins = readInts();
const counts = coins.map(
  (coin) => coins.filter((other) => other === coin).length,
);

console.log(Math.max(0, ...counts));
