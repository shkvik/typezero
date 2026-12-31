import { readBigTriple, readInts } from "../../../shared/shared.js";

const [games, a, b] = readBigTriple();
const choices = Array.from({ length: 6 }, readInts).flat();

function wins(own, other) {
  return (own + 3 - other) % 3 === 1 ? 1n : 0n;
}

/** Where a pair of choices leads in some games and how many points both players get there. */
let jumps = Array.from({ length: 9 }, (_, state) => {
  const own = Math.floor(state / 3);
  const other = state % 3;

  return {
    goal: (choices[state] - 1) * 3 + choices[state + 9] - 1,
    first: wins(own, other),
    second: wins(other, own),
  };
});
let state = Number((a - 1n) * 3n + b - 1n);
let first = 0n;
let second = 0n;

for (let left = games; left > 0n; left /= 2n) {
  if (left % 2n === 1n) {
    const jump = jumps[state];

    state = jump.goal;
    first += jump.first;
    second += jump.second;
  }

  jumps = jumps.map((jump) => {
    const next = jumps[jump.goal];

    return { goal: next.goal, first: jump.first + next.first, second: jump.second + next.second };
  });
}

console.log(`${first} ${second}`);
