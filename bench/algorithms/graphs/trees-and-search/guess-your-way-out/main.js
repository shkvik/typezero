import { readPair } from "../../../shared/shared.js";

const [height, exit] = readPair();

function main() {
  let visited = 0;
  let direction = 0;

  for (let level = height; level > 0; level--) {
    const side = Math.floor((exit - 1) / 2 ** (level - 1)) & 1;

    if (side === direction) {
      visited++;
      direction = 1 - direction;
    } else {
      visited += 2 ** level;
    }
  }

  console.log(visited);
}

main();
