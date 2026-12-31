import { readPair } from "../../../shared/shared.js";

const [candles, needed] = readPair();

function main() {
  let left = candles;
  let hours = 0;

  while (left >= needed && needed > 0) {
    hours += needed;
    left -= needed - 1;
  }

  console.log(hours + left);
}

main();
