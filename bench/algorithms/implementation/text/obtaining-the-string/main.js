import { readInt, readText } from "../../../shared/shared.js";

readInt();

function swaps(from, to) {
  const letters = [...from];
  const moves = [];

  for (const [place, wanted] of [...to].entries()) {
    const found = letters.slice(place).indexOf(wanted);
    if (found === -1) {
      return undefined;
    }

    for (let step = place + found; step > place; step--) {
      moves.push(step);
    }

    letters.splice(place + found, 1);
    letters.splice(place, 0, wanted);
  }

  return moves;
}

const from = readText();
const moves = swaps(from, readText());

if (moves === undefined) {
  console.log(-1);
} else {
  console.log(`${moves.length}\n${moves.join(" ")}`);
}
