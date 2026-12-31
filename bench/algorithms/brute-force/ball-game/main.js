import { readInt } from "../../shared/shared.js";

const kids = readInt();
const thrown = [];

function main() {
  let place = 0;

  for (let step = 1; step < kids; step++) {
    place = (place + step) % Math.max(1, kids);
    thrown.push(place + 1);
  }

  console.log(thrown.join(" "));
}

main();
