import { readPair } from "../../shared/shared.js";

const [price, coin] = readPair();

function main() {
  let count = 1;

  while ((count * price) % 10 !== 0 && (count * price) % 10 !== coin) {
    count++;
  }

  console.log(count);
}

main();
