import { readBigInt } from "../../../shared/shared.js";

function mostCoins(price) {
  let coin = 3n;

  while (price % coin === 0n) {
    coin *= 3n;
  }

  return price / coin + 1n;
}

console.log(String(mostCoins(readBigInt())));
