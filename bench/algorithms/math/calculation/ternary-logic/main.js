import { readPair } from "../../../shared/shared.js";

const [a, c] = readPair();

function main() {
  let first = a;
  let second = c;
  let unit = 1;
  let b = 0;

  while (first > 0 || second > 0) {
    b += (((second % 3) - (first % 3) + 3) % 3) * unit;
    first = Math.trunc(first / 3);
    second = Math.trunc(second / 3);
    unit *= 3;
  }

  console.log(b);
}

main();
