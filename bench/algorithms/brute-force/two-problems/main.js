import { readInts } from "../../shared/shared.js";

const input = readInts();
const points = input[0];
const minutes = input[1];

function main() {
  let possible = points === 0;

  for (let first = 0; first < minutes; first++) {
    const one = input[2] - first * input[4];

    possible = possible || one === points;

    for (let second = 0; second < minutes; second++) {
      const other = input[3] - second * input[5];

      possible = possible || other === points || one + other === points;
    }
  }

  console.log(possible ? "YES" : "NO");
}

main();
