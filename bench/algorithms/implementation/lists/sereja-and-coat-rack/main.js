import { readInt, readInts, readPair } from "../../../shared/shared.js";

const [, fine] = readPair();
const hooks = readInts().sort((a, b) => a - b);
const guests = readInt();
const paid = hooks
  .slice(0, Math.max(0, guests))
  .reduce((sum, price) => sum + price, 0);

console.log(paid - Math.max(0, guests - hooks.length) * fine);
