import { readInt } from "../../../shared/shared.js";

const games = readInt();
const winners = Array.from({ length: games }, () => readInt());

function isPossible() {
  let watching = 3;

  for (const winner of winners) {
    if (winner === watching) {
      return false;
    }

    watching = 6 - winner - watching;
  }

  return true;
}

console.log(isPossible() ? "YES" : "NO");
