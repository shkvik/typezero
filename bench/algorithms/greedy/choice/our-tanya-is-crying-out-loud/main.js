import { readInt } from "../../../shared/shared.js";

const start = readInt();
const divisor = readInt();
const step = readInt();
const split = readInt();

function main() {
  let left = start;
  let spent = 0;

  while (left > 1) {
    if (divisor === 1 || left < divisor) {
      spent += (left - 1) * step;
      break;
    }

    if (divisor > 1) {
      const rest = left % divisor;
      const next = Math.trunc(left / divisor);

      spent += rest * step + Math.min(split, (left - rest - next) * step);
      left = next;
    }
  }

  console.log(spent);
}

main();
