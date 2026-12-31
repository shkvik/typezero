import { readInt } from "../../../shared/shared.js";

const number = readInt();

function main() {
  let rest = number;
  let product = 1;
  let most = 0;
  let least = 100;

  for (let factor = 2; factor <= rest; factor++) {
    let count = 0;

    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
      count++;
    }

    if (count > 0) {
      product *= factor;
      most = Math.max(most, count);
      least = Math.min(least, count);
    }
  }

  let steps = 0;
  let whole = 1;

  while (whole < most) {
    whole *= 2;
    steps++;
  }

  if (number > 1 && least < whole) {
    steps++;
  }

  console.log(`${product} ${steps}`);
}

main();
