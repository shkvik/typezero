import { readInt } from "../../../shared/shared.js";

function main() {
  let place = readInt();
  let row = 1;

  while (place > row) {
    place -= row;
    row++;
  }

  console.log(place);
}

main();
