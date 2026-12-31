import { readInt } from "../../shared/shared.js";

function fewestOnes(value, length) {
  if (value === 0 || length <= 0) {
    return 0;
  }

  const ones = Number("1".repeat(length));
  if (ones === 0) {
    return 0;
  }

  const whole = Math.trunc(value / ones) * length;
  const rest = value % ones;
  if (rest === 0) {
    return whole;
  }
  if (length === 1) {
    return whole + rest;
  }

  const below = fewestOnes(rest, length - 1);
  const above = length + fewestOnes(ones - rest, length - 1);

  return whole + Math.min(below, above);
}

console.log(fewestOnes(readInt(), 17));
