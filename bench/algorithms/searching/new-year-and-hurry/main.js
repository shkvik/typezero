import { readPair } from "../../shared/shared.js";

const [problems, road] = readPair();

function main() {
  let solved = 0;

  while (
    solved < problems &&
    Math.trunc((5 * (solved + 1) * (solved + 2)) / 2) <= 240 - road
  ) {
    solved++;
  }

  console.log(solved);
}

main();
