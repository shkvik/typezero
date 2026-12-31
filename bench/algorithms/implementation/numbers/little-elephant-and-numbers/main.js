import { readInt } from "../../../shared/shared.js";

const value = readInt();
const digits = new Set(String(value));

function hasCommon(divisor) {
  return [...String(divisor)].some((digit) => digits.has(digit));
}

function countGood() {
  let good = 0;

  for (let divisor = 1; divisor * divisor <= value; divisor++) {
    if (value % divisor !== 0) {
      continue;
    }

    const pair = new Set([divisor, Math.trunc(value / divisor)]);

    for (const one of pair) {
      good += hasCommon(one) ? 1 : 0;
    }
  }

  return good;
}

console.log(countGood());
