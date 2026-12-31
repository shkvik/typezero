import { readPair } from "../../../shared/shared.js";

const [red, blue] = readPair();
const all = red + blue;

function main() {
  let redSide = 1;
  let blueSide = 1;
  let least = 2 * (all + 1);

  for (let side = 1; side * side <= all; side++) {
    if (red % side === 0) {
      redSide = side;
    }

    if (blue % side === 0) {
      blueSide = side;
    }

    if (all % side === 0) {
      const other = Math.trunc(all / side);

      if (red <= other * redSide || blue <= other * blueSide) {
        least = 2 * (side + other);
      }
    }
  }

  console.log(least);
}

main();
