import { readInt } from "../../../shared/shared.js";

const seen = new Set();

function main() {
  let number = readInt();

  while (!seen.has(number)) {
    seen.add(number);
    number++;

    while (number % 10 === 0 && number > 0) {
      number = Math.trunc(number / 10);
    }
  }

  console.log(seen.size);
}

main();
