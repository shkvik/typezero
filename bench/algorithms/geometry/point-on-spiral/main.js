import { readPair } from "../../shared/shared.js";

const [goalX, goalY] = readPair();

function main() {
  let x = 0;
  let y = 0;
  let turns = 0;
  let isFound = goalX === 0 && goalY === 0;

  while (!isFound) {
    const direction = turns % 4;

    for (let step = 0; step < Math.trunc(turns / 2) + 1; step++) {
      x += direction === 0 ? 1 : direction === 2 ? -1 : 0;
      y += direction === 1 ? 1 : direction === 3 ? -1 : 0;

      if (x === goalX && y === goalY) {
        isFound = true;
        break;
      }
    }

    if (!isFound) {
      turns++;
    }
  }

  console.log(turns);
}

main();
