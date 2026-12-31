import { readInts, readTriple } from "../../../shared/shared.js";

const [, , money] = readTriple();
const buy = Math.min(1000, ...readInts());
const sell = Math.max(0, ...readInts());

if (buy > 0) {
  console.log(Math.max(money, (money % buy) + Math.trunc(money / buy) * sell));
}
