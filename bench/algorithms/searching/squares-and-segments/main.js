import { readInt } from "../../shared/shared.js";

function fewestSegments(squares) {
  let side = 0;

  while ((side + 1) * (side + 1) <= squares) {
    side++;
  }

  const rest = squares - side * side;

  if (rest === 0) {
    return 2 * side;
  }

  return rest <= side ? 2 * side + 1 : 2 * side + 2;
}

console.log(fewestSegments(readInt()));
