import { readInt } from "../../shared/shared.js";

const kNimbers = [
  0, 1, 2, 1, 4, 3, 2, 1, 5, 6, 2, 1, 8, 7, 5, 9, 8, 7, 3, 4, 7, 4, 2, 1, 10, 9,
  3, 6, 11, 12,
];
const size = readInt();
const powers = new Set();

function main() {
  let single = size;
  let nimber = 0;

  for (let base = 2; base * base <= size; base++) {
    if (powers.has(base)) {
      continue;
    }

    let count = 0;

    for (let value = base; value <= size; value *= base) {
      if (value * value <= size) {
        powers.add(value);
      }

      count++;
    }

    single -= count;
    nimber ^= kNimbers[count];
  }

  nimber ^= single % 2;
  console.log(nimber !== 0 ? "Vasya" : "Petya");
}

main();
