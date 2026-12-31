import { readBigInt } from "../../../shared/shared.js";

const rubles = readBigInt();
const plastic = readBigInt();
const glass = readBigInt();
const returned = readBigInt();
const spent = glass - returned;

function main() {
  let left = rubles;
  let liters = 0n;

  if (plastic > 0n && spent > 0n) {
    if (spent <= plastic && left >= glass) {
      liters = (left - glass) / spent + 1n;
      left -= liters * spent;
    }

    console.log(String(liters + left / plastic));
  }
}

main();
