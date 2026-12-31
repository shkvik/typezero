import { readInt } from "../../../shared/shared.js";

const wanted = readInt();

function main() {
  let zeros = 0;
  let number = 0;

  while (zeros < wanted) {
    number += 5;

    for (let left = number; left % 5 === 0; left = Math.trunc(left / 5)) {
      zeros++;
    }
  }

  if (zeros === wanted) {
    console.log(5);
    console.log([0, 1, 2, 3, 4].map((shift) => number + shift).join(" "));
  } else {
    console.log(0);
  }
}

main();
