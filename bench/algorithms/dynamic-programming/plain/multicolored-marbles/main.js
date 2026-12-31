import { readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const marbles = readInt();

function main() {
  let red = 0;
  let blue = 0;

  for (let index = 0; index < marbles; index++) {
    if (index % 2 === 0) {
      red = (red + blue + 1) % kModulo;
    } else {
      blue = (blue + red + 1) % kModulo;
    }
  }

  console.log((red + blue) % kModulo);
}

main();
