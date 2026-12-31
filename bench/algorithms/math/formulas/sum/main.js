import { readPair } from "../../../shared/shared.js";

const [first, second] = readPair();
const digits = [...`${first}${second}`].map((digit) => Number(digit));
const base = Math.max(2, 1 + Math.max(0, ...digits));

function main() {
  let length = 0;
  let carry = 0;
  let [one, other] = [first, second];

  while (one > 0 || other > 0 || carry > 0) {
    const sum = (one % 10) + (other % 10) + carry;

    carry = sum >= base ? 1 : 0;
    one = Math.trunc(one / 10);
    other = Math.trunc(other / 10);
    length++;
  }

  console.log(length);
}

main();
