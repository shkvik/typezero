import { readInt } from "../../../shared/shared.js";

const pebbles = readInt();

function main() {
  let left = pebbles;
  let sum = pebbles;
  let factor = 2;

  while (left > 1) {
    if (factor * factor > left) {
      sum += 1;
      break;
    }

    if (left % factor === 0) {
      left = Math.trunc(left / factor);
      sum += left;
    } else {
      factor++;
    }
  }

  console.log(sum);
}

main();
