import { readInt } from "../../../shared/shared.js";

const count = readInt();
const near = Math.min(count, 11);
const sums = new Set();

for (let one = 0; one <= near; one++) {
  for (let five = 0; one + five <= near; five++) {
    for (let ten = 0; one + five + ten <= near; ten++) {
      const fifty = near - one - five - ten;

      sums.add(one + 5 * five + 10 * ten + 50 * fifty);
    }
  }
}

console.log(sums.size + 49 * (count - near));
