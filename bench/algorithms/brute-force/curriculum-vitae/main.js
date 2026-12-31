import { readInt, readInts } from "../../shared/shared.js";

readInt();

const games = readInts();
const kept = [...games, 0].map((_, split) => {
  const failures = games.slice(0, split).filter((game) => game === 0);
  const successes = games.slice(split).filter((game) => game === 1);

  return failures.length + successes.length;
});

console.log(Math.max(0, ...kept));
