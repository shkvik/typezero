import { readInts } from "../../shared/shared.js";

const [radius = 1, x1 = 0, y1 = 0, x2 = 0, y2 = 0] = readInts();
const squared = (x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2);

function main() {
  let steps = 0;

  while (4 * radius * radius * steps * steps < squared) {
    steps++;
  }

  console.log(steps);
}

main();
