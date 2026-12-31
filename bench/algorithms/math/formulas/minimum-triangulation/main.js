import { readInt } from "../../../shared/shared.js";

const size = readInt();

function main() {
  let weight = 0;

  for (let vertex = 2; vertex < size; vertex++) {
    weight += vertex * (vertex + 1);
  }

  console.log(weight);
}

main();
