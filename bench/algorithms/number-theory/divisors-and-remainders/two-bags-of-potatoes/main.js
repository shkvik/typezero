import { readTriple } from "../../../shared/shared.js";

const [second, divisor, most] = readTriple();
const answers = [];

if (divisor > 0) {
  const start = divisor - (second % divisor);

  for (let first = start; first + second <= most; first += divisor) {
    answers.push(first);
  }
}

console.log(answers.length === 0 ? "-1" : answers.join(" "));
