import { readTriple } from "../../../shared/shared.js";

const [width, height, rings] = readTriple();

function main() {
  let cells = 0;

  for (let ring = 0; ring < rings; ring++) {
    cells += 2 * (width + height - 8 * ring) - 4;
  }

  console.log(cells);
}

main();
