import { readPair } from "../../../shared/shared.js";

const [number, divisor] = readPair();

if (divisor > 0) {
  console.log((Math.trunc(number / divisor) + 1) * divisor);
}
