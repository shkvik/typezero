import { readPair } from "../../shared/shared.js";

const [from, to] = readPair();

function main() {
  let found = -1;

  for (let number = to; number >= from; number--) {
    const digits = `${number}`;

    if (new Set([...digits]).size === digits.length) {
      found = number;
    }
  }

  console.log(found);
}

main();
