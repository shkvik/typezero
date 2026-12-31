import { readInts } from "../../shared/shared.js";

function halves(piece, middle) {
  const parts = [];

  if (piece.from < middle) {
    parts.push({ from: piece.from, to: Math.min(piece.to, middle - 1) });
  }

  if (piece.to > middle) {
    const from = Math.max(piece.from, middle + 1) - middle;

    parts.push({ from, to: piece.to - middle });
  }

  return parts;
}

function longest(first, second, level) {
  const middle = 1 << (level - 1);
  const last = 2 * middle - 1;
  const from = Math.max(first.from, second.from);
  let best = Math.max(0, Math.min(first.to, second.to) - from + 1);

  if (first.from === 1 && first.to === last) {
    return second.to - second.from + 1;
  }

  if (second.from === 1 && second.to === last) {
    return first.to - first.from + 1;
  }

  if (level === 1) {
    return best;
  }

  for (const one of halves(first, middle)) {
    for (const other of halves(second, middle)) {
      const most = Math.min(one.to - one.from, other.to - other.from) + 1;

      if (most > best) {
        best = Math.max(best, longest(one, other, level - 1));
      }
    }
  }

  return best;
}

const [from1 = 0, to1 = 0, from2 = 0, to2 = 0] = readInts();

console.log(longest({ from: from1, to: to1 }, { from: from2, to: to2 }, 30));
