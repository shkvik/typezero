import { readInt } from "../../../shared/shared.js";

const wanted = readInt();

function main() {
  let number = 0;
  let found = 0;

  while (found < wanted) {
    number++;

    let sum = 0;

    for (let rest = number; rest > 0; rest = Math.trunc(rest / 10)) {
      sum += rest % 10;
    }

    if (sum === 10) {
      found++;
    }
  }

  console.log(number);
}

main();
