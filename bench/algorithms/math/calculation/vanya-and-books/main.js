import { readInt } from "../../../shared/shared.js";

const books = readInt();

function main() {
  let digits = 0;

  for (let start = 1; start <= books; start *= 10) {
    digits += books - start + 1;
  }

  console.log(digits);
}

main();
