import { readInt, readInts } from "../../../shared/shared.js";

function main() {
  let left = readInt();
  const pages = readInts();
  let day = 0;

  while (true) {
    left -= pages[day % 7];

    if (left <= 0) {
      break;
    }

    day++;
  }

  console.log((day % 7) + 1);
}

main();
