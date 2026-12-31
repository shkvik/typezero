import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const numbers = readInts().sort((a, b) => b - a);
const factors = numbers.map((number) => {
  let rest = number;
  let count = 0;

  for (let factor = 2; factor * factor <= rest; factor++) {
    while (rest % factor === 0) {
      rest = Math.trunc(rest / factor);
      count++;
    }
  }

  return rest > 1 ? count + 1 : count;
});
const primes = factors.filter((count) => count === 1).length;

function smallest(index, left, tops, leaves) {
  const number = numbers[index] ?? 0;

  if (index === numbers.length) {
    return numbers.length - primes + leaves + (tops > 1 ? 1 : 0);
  }

  let best = smallest(
    index + 1,
    [...left, number],
    tops + 1,
    leaves + (factors[index] ?? 0),
  );

  for (const [place, rest] of left.entries()) {
    if (number > 0 && rest % number === 0) {
      const next = left.map((own, other) =>
        other === place ? Math.trunc(rest / number) : own,
      );

      best = Math.min(
        best,
        smallest(index + 1, [...next, number], tops, leaves),
      );
    }
  }

  return best;
}

console.log(smallest(0, [], 0, 0));
