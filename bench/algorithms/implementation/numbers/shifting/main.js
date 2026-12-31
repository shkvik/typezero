import { readInt } from "../../../shared/shared.js";

const size = readInt();
const numbers = new Array(2 * size).fill(0);

for (let index = 0; index < size; index++) {
  numbers[index] = index + 1;
}

function main() {
  let start = 0;

  for (let step = 2; step <= size; step++) {
    let last = numbers[start];

    for (let place = start + step; place < start + size; place += step) {
      const own = numbers[place];

      numbers[place] = last;
      last = own;
    }

    numbers[start + size] = last;
    start++;
  }

  console.log(numbers.slice(start, start + size).join(" "));
}

main();
