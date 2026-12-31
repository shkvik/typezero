import { readInts, readPair } from "../../../shared/shared.js";

const [cities, home] = readPair();
const criminals = readInts();

function main() {
  let caught = criminals[home - 1];

  for (let distance = 1; distance < cities; distance++) {
    const left = home - 1 - distance;
    const right = home - 1 + distance;
    const isLeft = left >= 0;
    const isRight = right < cities;
    const count =
      (isLeft ? criminals[left] : 0) + (isRight ? criminals[right] : 0);

    if (isLeft && isRight) {
      caught += count === 2 ? 2 : 0;
    } else {
      caught += count;
    }
  }

  console.log(caught);
}

main();
