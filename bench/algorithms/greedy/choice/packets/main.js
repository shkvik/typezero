import { readInt } from "../../../shared/shared.js";

function main() {
  let coins = readInt();
  let packets = 0;

  while (coins > 0) {
    coins = Math.trunc(coins / 2);
    packets++;
  }

  console.log(packets);
}

main();
