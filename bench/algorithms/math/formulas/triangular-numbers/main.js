import { readInt } from "../../../shared/shared.js";

const number = readInt();

function main() {
  let sum = 0;

  for (let row = 1; sum < number; row++) {
    sum += row;
  }

  console.log(sum === number ? "YES" : "NO");
}

main();
