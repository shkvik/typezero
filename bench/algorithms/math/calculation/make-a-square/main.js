import { readText } from "../../../shared/shared.js";

const digits = [...readText()].map((digit) => "0123456789".indexOf(digit));

function main() {
  let best = -1;

  for (let mask = 1; mask < 1 << digits.length; mask++) {
    const taken = digits.filter((_, index) => ((mask >> index) & 1) === 1);

    if (taken[0] === 0) {
      continue;
    }

    const value = taken.reduce((number, digit) => number * 10 + digit, 0);
    const root = Math.trunc(Math.round(Math.sqrt(value)));

    if (root * root === value) {
      const removed = digits.length - taken.length;

      best = best === -1 ? removed : Math.min(best, removed);
    }
  }

  console.log(best);
}

main();
