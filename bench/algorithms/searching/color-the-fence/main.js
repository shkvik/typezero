import { readInt, readInts } from "../../shared/shared.js";

const paint = readInt();
const prices = readInts();
const least = Math.max(1, Math.min(1_000_000, ...prices));

function main() {
  let left = paint;
  const digits = [];

  for (let length = Math.trunc(paint / least); length > 0; length--) {
    for (let digit = 9; digit > 0; digit--) {
      const price = prices[digit - 1];

      if (left - price >= (length - 1) * least) {
        digits.push(digit);
        left -= price;
        break;
      }
    }
  }

  console.log(digits.length === 0 ? "-1" : digits.join(""));
}

main();
