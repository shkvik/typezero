import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const coins = readInts().sort((a, b) => b - a);
const all = coins.reduce((sum, coin) => sum + coin, 0);

function main() {
  let own = 0;
  let taken = 0;

  while (2 * own <= all) {
    own += coins[taken];
    taken++;
  }

  console.log(taken);
}

main();
