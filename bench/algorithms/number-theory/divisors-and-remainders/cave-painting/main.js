import { readBigPair } from "../../../shared/shared.js";

const [number, limit] = readBigPair();

function main() {
  let distinct = true;

  for (let divisor = 1n; divisor <= limit && distinct; divisor++) {
    distinct = number % divisor === divisor - 1n;
  }

  console.log(distinct ? "Yes" : "No");
}

main();
