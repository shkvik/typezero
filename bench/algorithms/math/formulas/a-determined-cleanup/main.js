import { readBigPair } from "../../../shared/shared.js";

const [rest, base] = readBigPair();
const digits = [];

function main() {
  let left = rest;

  while (left !== 0n && base > 0n) {
    const digit = ((left % base) + base) % base;

    digits.push(digit);
    left = -(left - digit) / base;
  }

  console.log(String(BigInt(digits.length)));
  console.log(digits.join(" "));
}

main();
