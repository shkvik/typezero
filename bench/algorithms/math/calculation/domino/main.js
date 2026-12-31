import { readInt, readPair } from "../../../shared/shared.js";

const count = readInt();

function main() {
  let upper = 0;
  let lower = 0;
  let hasMixed = false;

  for (let index = 0; index < count; index++) {
    const [x, y] = readPair();

    upper += x;
    lower += y;

    if ((x + y) % 2 === 1) {
      hasMixed = true;
    }
  }

  if (upper % 2 === 0 && lower % 2 === 0) {
    console.log(0);
  } else {
    console.log(upper % 2 === lower % 2 && hasMixed ? 1 : -1);
  }
}

main();
