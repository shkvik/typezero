import { readInt } from "../../../shared/shared.js";

const last = readInt() - 1;

function main() {
  let weight = 0;

  for (let bit = 1; bit <= last; bit *= 2) {
    weight += (Math.trunc(last / bit) - Math.trunc(last / (2 * bit))) * bit;
  }

  console.log(weight);
}

main();
