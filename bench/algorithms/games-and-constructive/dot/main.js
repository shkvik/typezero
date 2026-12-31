import { readInts, readPair } from "../../shared/shared.js";

const [x = 0, y = 0, count = 0, limit = 0] = readInts();
const vectors = Array.from({ length: count }, () => readPair());
const known = new Map();

function isWon(atX, atY) {
  if (atX * atX + atY * atY > limit * limit) {
    return true;
  }

  const key = (atX + 1000) * 10000 + atY + 1000;
  const saved = known.get(key);
  if (saved !== undefined) {
    return saved;
  }

  const result = vectors.some(
    (vector) => !isWon(atX + vector[0], atY + vector[1]),
  );

  known.set(key, result);

  return result;
}

console.log(isWon(x, y) ? "Anton" : "Dasha");
