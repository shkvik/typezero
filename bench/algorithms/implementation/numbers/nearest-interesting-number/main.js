import { readInt } from "../../../shared/shared.js";

function digitSum(value) {
  return value === 0 ? 0 : (value % 10) + digitSum(Math.trunc(value / 10));
}

function nearest(start) {
  let value = start;

  while (digitSum(value) % 4 !== 0) {
    value++;
  }

  return value;
}

console.log(nearest(readInt()));
