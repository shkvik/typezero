import { readInts } from "../../shared/shared.js";

const [x1 = 0, x2 = 0, from = 0, to = 0] = readInts();

function battle() {
  const turn = to < 0 ? -1 : 1;
  const low = to < 0 ? -to : from;
  const high = to < 0 ? -from : to;
  const gap = (x2 - x1) * turn;

  if (gap >= low && gap <= high) {
    return `FIRST\n${x2}`;
  }

  if (low <= 0 || gap < 0) {
    return "DRAW";
  }

  const rest = gap % (low + high);

  if (rest === 0) {
    return "SECOND";
  }

  if (rest >= low && rest <= high) {
    return `FIRST\n${x1 + rest * turn}`;
  }

  return "DRAW";
}

console.log(battle());
