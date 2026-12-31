import { readInt, readWords } from "../../../shared/shared.js";

const count = readInt();
const cards = readWords();
const seen = new Set();

function fits(first, second) {
  return first[0] === second[0] || first[1] === second[1];
}

function isPossible(piles, last, middle, third) {
  if (piles === 1) {
    return true;
  }

  const key = [piles, last, middle, third].join(",");
  if (seen.has(key)) {
    return false;
  }

  seen.add(key);

  const fourth = cards[piles - 4] ?? "";

  if (fits(last, middle) && isPossible(piles - 1, last, third, fourth)) {
    return true;
  }

  return (
    piles > 3 &&
    fits(last, fourth) &&
    isPossible(piles - 1, middle, third, last)
  );
}

const [last = "", middle = "", third = ""] = cards.toReversed();

console.log(isPossible(count, last, middle, third) ? "YES" : "NO");
