import { readInt } from "../../../shared/shared.js";

function main() {
  let left = readInt();
  let height = 0;
  let level = 1;

  while (left >= level) {
    left -= level;
    height++;
    level += height + 1;
  }

  console.log(height);
}

main();
