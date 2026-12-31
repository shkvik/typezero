import { readInt } from "../../../shared/shared.js";

function main() {
  let left = readInt();
  let lovely = 1;

  for (let factor = 2; factor * factor <= left; factor++) {
    if (left % factor === 0) {
      lovely *= factor;
    }

    while (left % factor === 0) {
      left = Math.trunc(left / factor);
    }
  }

  console.log(lovely * left);
}

main();
