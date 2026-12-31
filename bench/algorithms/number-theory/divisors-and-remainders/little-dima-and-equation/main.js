import { readTriple } from "../../../shared/shared.js";

const [a, b, c] = readTriple();
const found = [];

function digitSum(value) {
  let sum = 0;

  for (let rest = value; rest > 0; rest = Math.trunc(rest / 10)) {
    sum += rest % 10;
  }

  return sum;
}

for (let sum = 1; sum <= 81; sum++) {
  let value = b;

  for (let step = 0; step < a; step++) {
    value *= sum;
  }

  value += c;

  if (value > 0 && value < 1000000000 && digitSum(value) === sum) {
    found.push(value);
  }
}

console.log(found.length);
console.log(found.sort((one, other) => one - other).join(" "));
