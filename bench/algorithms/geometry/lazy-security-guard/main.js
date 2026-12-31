import { readInt } from "../../shared/shared.js";

const blocks = readInt();

function main() {
  let side = 1;

  while (side * side < blocks) {
    side++;
  }

  console.log(side * (side - 1) >= blocks ? 4 * side - 2 : 4 * side);
}

main();
