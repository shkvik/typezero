import { readInt } from "../../../shared/shared.js";

function smallestWith(sum) {
  let left = sum;
  let digits = "";

  for (let digit = 9; digit > 0 && left > 0; digit--) {
    const taken = Math.min(digit, left);

    digits = `${taken}${digits}`;
    left -= taken;
    digit = taken;
  }

  return left === 0 ? digits : "-1";
}

const tests = readInt();

for (let test = 0; test < tests; test++) {
  console.log(smallestWith(readInt()));
}
