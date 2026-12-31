import { readPair } from "../../../shared/shared.js";

function divisor(a, b) {
  return b === 0 ? a : divisor(b, a % b);
}

const [first, second] = readPair();
const difference = Math.abs(first - second);
function consider(common) {
  return common <= 0 ? 0 : (common - (first % common)) % common;
}

function main() {
  let least = Math.trunc(first / Math.max(1, divisor(first, second))) * second;
  let answer = 0;

  for (let factor = 1; factor * factor <= difference; factor++) {
    if (difference % factor !== 0) {
      continue;
    }

    for (const common of [factor, Math.trunc(difference / factor)]) {
      const shift = consider(common);
      const one = first + shift;
      const other = second + shift;
      const multiple =
        Math.trunc(one / Math.max(1, divisor(one, other))) * other;

      if (multiple < least || (multiple === least && shift < answer)) {
        least = multiple;
        answer = shift;
      }
    }
  }

  console.log(answer);
}

main();
