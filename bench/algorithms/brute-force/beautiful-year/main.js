import { readInt } from "../../shared/shared.js";

function main() {
  let year = readInt() + 1;

  while (new Set([...String(year)]).size < 4) {
    year++;
  }

  console.log(year);
}

main();
