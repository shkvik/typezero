import { readPair } from "../../../shared/shared.js";

const [cows, minutes] = readPair();

function main() {
  let left = cows;
  let messiness = 0;

  for (let minute = 0; minute < minutes && left > 1; minute++) {
    messiness += 2 * left - 3;
    left -= 2;
  }

  console.log(messiness);
}

main();
