import { readInt } from "../../../shared/shared.js";

const number = readInt();

function main() {
  let best = number - 1;

  for (let other = 1; other < number; other++) {
    let a = number;
    let b = other;
    let steps = 0;

    while (b > 0) {
      const rest = a % b;

      steps += Math.trunc(a / b);
      a = b;
      b = rest;
    }

    if (a === 1) {
      best = Math.min(best, steps - 1);
    }
  }

  console.log(best);
}

main();
