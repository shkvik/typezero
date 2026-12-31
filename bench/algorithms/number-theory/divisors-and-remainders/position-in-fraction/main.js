import { readTriple } from "../../../shared/shared.js";

const [over, under, wanted] = readTriple();

function main() {
  let rest = over;
  let place = -1;

  for (let index = 1; index <= under && place < 0; index++) {
    if (under > 0) {
      const digit = Math.trunc((rest * 10) / under);

      rest = (rest * 10) % under;

      if (digit === wanted) {
        place = index;
      }
    }
  }

  console.log(place);
}

main();
