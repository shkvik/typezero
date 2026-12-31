import { readInts } from "../../../shared/shared.js";

const groups = readInts();

function main() {
  let last = 0;

  for (const [color, students] of groups.entries()) {
    if (students > 0) {
      last = Math.max(last, 3 * Math.trunc((students - 1) / 2) + color);
    }
  }

  console.log(last + 30);
}

main();
