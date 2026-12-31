import { readInt, readInts } from "../../shared/shared.js";

readInt();

const figures = readInts();

function main() {
  let points = 0;
  let isInfinite = false;

  for (let index = 1; index < figures.length; index++) {
    const pair = figures[index - 1] * figures[index];

    if (pair === 6) {
      isInfinite = true;
    }

    points += pair === 2 ? 3 : 4;

    if (
      index > 1 &&
      figures[index - 2] === 3 &&
      figures[index - 1] === 1 &&
      figures[index] === 2
    ) {
      points--;
    }
  }

  if (isInfinite) {
    console.log("Infinite");
  } else {
    console.log("Finite");
    console.log(points);
  }
}

main();
