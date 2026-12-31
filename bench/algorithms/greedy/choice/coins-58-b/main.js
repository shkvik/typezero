import { readInt } from "../../../shared/shared.js";

const coins = [readInt()];

while (coins[coins.length - 1] > 1) {
  const last = coins[coins.length - 1];
  let factor = 2;

  while (last % factor !== 0) {
    factor++;
  }

  coins.push(Math.trunc(last / factor));
}

console.log(coins.join(" "));
