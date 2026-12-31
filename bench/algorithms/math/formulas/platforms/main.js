import { readInts } from "../../../shared/shared.js";

const [platforms = 0, jump = 1, step = 1, length = 1] = readInts();

function main() {
  let place = 0;

  for (let index = 0; index < platforms; index++) {
    const start = index * step;

    if (place < start || jump <= 0) {
      break;
    }

    place = Math.max(place, (Math.trunc((start + length) / jump) + 1) * jump);
  }

  console.log(place);
}

main();
