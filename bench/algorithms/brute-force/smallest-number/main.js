import { readInts, readWords } from "../../shared/shared.js";

const start = readInts();
const signs = readWords();

function smallest(numbers, step) {
  if (numbers.length === 1) {
    return numbers[0];
  }

  let best = 1000000000000;

  for (const [i, one] of numbers.entries()) {
    for (const [j, other] of numbers.entries()) {
      if (i < j) {
        const rest = numbers.filter((_, index) => index !== i && index !== j);
        const own = signs[step] === "+" ? one + other : one * other;

        best = Math.min(best, smallest([...rest, own], step + 1));
      }
    }
  }

  return best;
}

console.log(smallest(start, 0));
