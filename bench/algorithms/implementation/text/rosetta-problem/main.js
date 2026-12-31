import { readInt } from "../../../shared/shared.js";

function main() {
  let rest = readInt();
  let ones = 0;

  while (rest > 0) {
    if (rest % 8 === 1) {
      ones++;
    }

    rest = Math.trunc(rest / 8);
  }

  console.log(ones);
}

main();
