import { readInt } from "../../../shared/shared.js";

const missing = readInt();

function count(volume) {
  let ways = 0;

  for (let x = 2; x * x * x <= volume; x++) {
    if (volume % x !== 0) {
      continue;
    }

    const rest = Math.trunc(volume / x);
    let y = Math.trunc(Math.trunc(Math.sqrt(rest))) + 1;

    while (y * y > rest) {
      y--;
    }

    for (; y >= x; y--) {
      if (y <= 0) {
        break;
      }

      const z = Math.trunc(rest / y);

      if (z >= x + y) {
        break;
      }

      if (rest % y === 0 && (x + y + z) % 2 === 0) {
        const same = (x === y ? 1 : 0) + (y === z ? 1 : 0);

        ways += same === 2 ? 1 : same === 1 ? 3 : 6;
      }
    }
  }

  return ways;
}

console.log(missing % 3 === 0 ? count(Math.trunc(missing / 3)) : 0);
