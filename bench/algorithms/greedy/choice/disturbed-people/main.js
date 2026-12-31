import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const lights = readInts();

function main() {
  let turned = 0;

  for (let index = 1; index + 1 < lights.length; index++) {
    if (
      lights[index - 1] === 1 &&
      lights[index] === 0 &&
      lights[index + 1] === 1
    ) {
      lights[index + 1] = 0;
      turned++;
    }
  }

  console.log(turned);
}

main();
