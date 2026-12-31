import { readInt } from "../../../shared/shared.js";

const wanted = readInt();

function digitSum(value) {
  let sum = 0;

  for (let rest = value; rest > 0; rest = Math.trunc(rest / 10)) {
    sum += rest % 10;
  }

  return sum;
}

function isSmith(value) {
  let rest = value;
  let sum = 0;

  for (let factor = 2; factor * factor <= rest; factor++) {
    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
      sum += digitSum(factor);
    }
  }

  if (rest === value) {
    return false;
  }

  return sum + (rest > 1 ? digitSum(rest) : 0) === digitSum(value);
}

function main() {
  let number = 1;
  let found = 0;

  while (found < wanted) {
    number++;

    if (isSmith(number)) {
      found++;
    }
  }

  console.log(number);
}

main();
