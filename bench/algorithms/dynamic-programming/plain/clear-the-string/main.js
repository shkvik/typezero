import { Table, readInt, readText } from "../../../shared/shared.js";

function fewestMoves(text) {
  const length = text.length;
  const best = new Table(length + 1, length + 1, 0);

  for (let from = length - 1; from >= 0; from--) {
    for (let to = from + 1; to <= length; to++) {
      let fewest = 1 + best.get(from + 1, to);

      for (let middle = from + 1; middle < to; middle++) {
        if (text[middle] === text[from]) {
          const parts = best.get(from + 1, middle) + best.get(middle, to);

          fewest = Math.min(fewest, parts);
        }
      }

      best.set(from, to, fewest);
    }
  }

  return best.get(0, length);
}

readInt();
console.log(fewestMoves(readText()));
