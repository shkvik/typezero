import { readInt } from "../../shared/shared.js";

const people = readInt();

function main() {
  let safe = 1;

  while (people % 2 === 0 && safe * 2 <= people) {
    safe *= 2;
  }

  console.log(Math.trunc((people - safe) / 2));
}

main();
