import { readTriple } from "../../shared/shared.js";

const LOSES = "Stas";
const WINS = "Masha";
const DRAWS = "Missing";
const [boxes, items, limit] = readTriple();

/** If there are too many ways to put the items into the boxes. */
function isOver(own, count) {
  return own ** count >= limit;
}

/** The outcome when only items can be put: the game goes on until the ways are over. */
function lastLine(own) {
  return (limit - own - 1) % 2 === 0 ? LOSES : WINS;
}

function outcome() {
  if (items === 1 && isOver(boxes, 2)) {
    return lastLine(boxes);
  }

  const most = Math.ceil(Math.sqrt(limit));
  /** The outcomes for so many boxes, first with one item more and then with the own items. */
  let below = [];

  for (let count = 30; count >= items; count--) {
    const row = [];

    for (let own = most; own >= boxes; own--) {
      if (isOver(own, count)) {
        continue;
      }

      const next = [row[own + 1], below[own]];

      if (own === 1 && isOver(2, count)) {
        row[own] = DRAWS;
      } else if (count === 1 && own === most) {
        row[own] = lastLine(own);
      } else if (next.includes(LOSES)) {
        row[own] = WINS;
      } else {
        row[own] = next.includes(DRAWS) ? DRAWS : LOSES;
      }
    }

    below = row;
  }

  return below[boxes];
}

console.log(outcome());
