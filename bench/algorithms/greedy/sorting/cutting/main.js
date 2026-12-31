import { readInts, readPair } from "../../../shared/shared.js";

const [, budget] = readPair();
const numbers = readInts();
const prices = [];

function main() {
  let balance = 0;

  for (let index = 0; index + 1 < numbers.length; index++) {
    balance += numbers[index] % 2 === 0 ? 1 : -1;

    if (balance === 0) {
      prices.push(Math.abs(numbers[index] - numbers[index + 1]));
    }
  }

  let left = budget;
  let cuts = 0;

  for (const price of prices.sort((a, b) => a - b)) {
    if (price > left) {
      break;
    }

    left -= price;
    cuts++;
  }

  console.log(cuts);
}

main();
