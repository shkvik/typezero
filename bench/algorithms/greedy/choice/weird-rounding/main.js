import { readWords } from "../../../shared/shared.js";

const [number = "0", power10 = "1"] = readWords();
const wanted = Number(power10);

function main() {
  let zeroes = 0;
  let removed = 0;

  for (const digit of [...number].reverse()) {
    if (zeroes === wanted) {
      break;
    }

    if (digit === "0") {
      zeroes++;
    } else {
      removed++;
    }
  }

  console.log(zeroes === wanted ? removed : number.length - 1);
}

main();
