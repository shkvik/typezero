import { readPair } from "../../shared/shared.js";

const [size, rank] = readPair();
const left = [];
const right = [];

function main() {
  let rest = rank - 1;

  for (let number = 1; number < size; number++) {
    const half = 1 << (size - number - 1);

    if (rest < half) {
      left.push(number);
    } else {
      right.push(number);
      rest -= half;
    }
  }

  right.reverse();
  console.log([...left, size, ...right].join(" "));
}

main();
