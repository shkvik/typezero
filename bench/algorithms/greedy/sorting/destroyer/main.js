import { readInt, readInts } from "../../../shared/shared.js";

function isPossible(reports) {
  const counts = new Map();

  for (const report of reports) {
    counts.set(report, (counts.get(report) ?? 0) + 1);
  }

  return [...counts].every(
    ([report, count]) => report === 0 || (counts.get(report - 1) ?? 0) >= count,
  );
}

const tests = readInt();

for (let test = 0; test < tests; test++) {
  readInt();
  console.log(isPossible(readInts()) ? "YES" : "NO");
}
