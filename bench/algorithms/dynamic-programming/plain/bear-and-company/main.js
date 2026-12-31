import { readInt, readText } from "../../../shared/shared.js";

const kFar = 1000000;

readInt();

const letters = [...readText()];
const kinds = ["V", "K", ""].map((kind) =>
  letters
    .map((_, index) => index)
    .filter((index) => {
      const own = letters[index] ?? "";

      return kind === "" ? own !== "V" && own !== "K" : own === kind;
    }),
);
const sizes = kinds.map((places) => places.length);
const known = new Map();

function movesTo(used, kind) {
  const place = kinds[kind]?.[used[kind]] ?? 0;
  let moves = 0;

  for (const [other, places] of kinds.entries()) {
    for (const own of places.slice(used[other])) {
      if (own < place) {
        moves++;
      }
    }
  }

  return moves;
}

function cheapest(v, k, x, isAfterV) {
  const code = ((v * 80 + k) * 80 + x) * 2 + (isAfterV ? 1 : 0);
  const ready = known.get(code);

  if (ready !== undefined) {
    return ready;
  }

  if (v + k + x === letters.length) {
    return 0;
  }

  const used = [v, k, x];
  let best = kFar;

  if (v < sizes[0]) {
    best = Math.min(best, movesTo(used, 0) + cheapest(v + 1, k, x, true));
  }

  if (k < sizes[1] && !isAfterV) {
    best = Math.min(best, movesTo(used, 1) + cheapest(v, k + 1, x, false));
  }

  if (x < sizes[2]) {
    best = Math.min(best, movesTo(used, 2) + cheapest(v, k, x + 1, false));
  }

  known.set(code, best);

  return best;
}

console.log(cheapest(0, 0, 0, false));
