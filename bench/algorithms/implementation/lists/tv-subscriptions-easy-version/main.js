import { readInt, readInts, readTriple } from "../../../shared/shared.js";

const tests = readInt();

for (let test = 0; test < tests; test++) {
  const [, , days] = readTriple();
  const shows = readInts();
  let best = days;

  for (let start = 0; start + days <= shows.length; start++) {
    best = Math.min(best, new Set(shows.slice(start, start + days)).size);
  }

  console.log(best);
}
