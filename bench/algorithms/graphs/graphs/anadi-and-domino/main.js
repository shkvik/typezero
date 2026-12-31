import { readPair } from "../../../shared/shared.js";

const [vertices, edges] = readPair();
const near = Array.from({ length: vertices }, () => new Set());

for (let index = 0; index < edges; index++) {
  const [first, second] = readPair();

  near[first - 1]?.add(second - 1);
  near[second - 1]?.add(first - 1);
}

function fewestLost() {
  let lost = edges;

  for (const [first, others] of near.entries()) {
    for (const another of near.slice(first + 1)) {
      const common = [...others].filter((vertex) => another.has(vertex));

      lost = Math.min(lost, common.length);
    }
  }

  return lost;
}

console.log(vertices < 7 ? edges : edges - fewestLost());
