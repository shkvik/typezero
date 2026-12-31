import { readInts } from "../../shared/shared.js";

const holes = readInts();

function scoreFrom(start) {
  const stones = holes[start] ?? 0;
  if (stones === 0) {
    return 0;
  }

  return holes
    .map((count, hole) => {
      const distance = (hole - start + 13) % 14;
      const extra = distance < stones % 14 ? 1 : 0;

      return (hole === start ? 0 : count) + Math.trunc(stones / 14) + extra;
    })
    .filter((count) => count % 2 === 0)
    .reduce((sum, count) => sum + count, 0);
}

console.log(Math.max(0, ...holes.map((_, start) => scoreFrom(start))));
