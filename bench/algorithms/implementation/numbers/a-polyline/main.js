import { readPair } from "../../../shared/shared.js";

const [order, distance] = readPair();

function main() {
  let x = 0;
  let y = 0;
  let rest = distance;
  let side = 1;

  for (let level = 0; level < order; level++) {
    const right = Math.trunc(rest / 2) % 2;
    const up = (rest ^ right) & 1;

    if (up === 0) {
      if (right === 1) {
        x = side - 1 - x;
        y = side - 1 - y;
      }

      const own = x;

      x = y;
      y = own;
    }

    x += side * right;
    y += side * up;
    rest = Math.trunc(rest / 4);
    side *= 2;
  }

  console.log(`${x} ${y}`);
}

main();
