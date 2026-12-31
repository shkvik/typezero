import { readBigInt } from "../../../shared/shared.js";

const players = readBigInt();

function main() {
  let games = 0n;
  let now = 1n;
  let next = 2n;

  while (next <= players) {
    const sum = now + next;

    now = next;
    next = sum;
    games++;
  }

  console.log(String(games));
}

main();
