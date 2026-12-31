import { readBigPair } from "../../shared/shared.js";

const [from, to] = readBigPair();

function main() {
  let years = 0n;

  for (let length = 2n; length <= 61n; length++) {
    const whole = (1n << length) - 1n;

    for (let bit = 0n; bit < length - 1n; bit++) {
      const year = whole - (1n << bit);

      if (year >= from && year <= to) {
        years++;
      }
    }
  }

  console.log(String(years));
}

main();
