import { readInt } from "../../../shared/shared.js";

const exponent = readInt();

function main() {
  let value = 1;

  for (let index = 1; index <= exponent; index++) {
    value = index === 13 ? 8092 : 2 * value;
  }

  console.log(value);
}

main();
