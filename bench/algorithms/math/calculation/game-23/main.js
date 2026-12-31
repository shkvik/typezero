import { readPair } from "../../../shared/shared.js";

function movesTo(from, to) {
  if (from === to) {
    return 0;
  }
  if (from > to) {
    return -1;
  }

  const moves = [2, 3]
    .map((factor) => movesTo(from * factor, to))
    .find((count) => count >= 0);

  return moves === undefined ? -1 : moves + 1;
}

const [from, to] = readPair();

console.log(movesTo(from, to));
