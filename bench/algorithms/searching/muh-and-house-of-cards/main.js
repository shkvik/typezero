import { readInt } from "../../shared/shared.js";

const cards = readInt();

function main() {
  let heights = 0;

  for (
    let floors = 1;
    Math.trunc((floors * (3 * floors + 1)) / 2) <= cards;
    floors++
  ) {
    if ((cards + floors) % 3 === 0) {
      heights++;
    }
  }

  console.log(heights);
}

main();
