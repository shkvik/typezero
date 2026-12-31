import { readInt } from "../../../shared/shared.js";

const goal = Math.abs(readInt());

function main() {
  let place = 0;
  let jumps = 0;

  while (place < goal || (place - goal) % 2 !== 0) {
    jumps++;
    place += jumps;
  }

  console.log(jumps);
}

main();
