import { readTriple } from "../../../shared/shared.js";

const [teams, first, second] = readTriple();

function main() {
  let left = teams;
  let one = first - 1;
  let other = second - 1;
  let round = 0;

  while (one !== other) {
    one = Math.trunc(one / 2);
    other = Math.trunc(other / 2);
    left = Math.trunc(left / 2);
    round++;
  }

  console.log(left === 1 ? "Final!" : String(round));
}

main();
