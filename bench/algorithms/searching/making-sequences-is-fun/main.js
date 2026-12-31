import { readTriple } from "../../shared/shared.js";

const [money, start, price] = readTriple();

function longest() {
  let left = price > 0 ? Math.trunc(money / price) : 0;
  let number = start;
  let length = 0;

  while (true) {
    const digits = String(number).length;
    let next = 1;

    for (let index = 0; index < digits; index++) {
      next *= 10;
    }

    if (digits <= 0) {
      return length;
    }

    const count = Math.min(next - number, Math.trunc(left / digits));

    length += count;
    left -= count * digits;

    if (number + count < next) {
      return length;
    }

    number = next;
  }
}

console.log(longest());
