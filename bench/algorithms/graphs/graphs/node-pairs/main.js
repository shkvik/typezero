import { readInt } from "../../../shared/shared.js";

const pairs = readInt();
const nodes = [0];

for (let count = 1; count <= pairs; count++) {
  let best = 2 * count;

  for (let size = 2; Math.trunc((size * (size - 1)) / 2) <= count; size++) {
    best = Math.min(
      best,
      nodes[count - Math.trunc((size * (size - 1)) / 2)] + size,
    );
  }

  nodes.push(best);
}

const least = nodes[pairs];

console.log(`${least} ${Math.trunc((least * (least - 1)) / 2) - pairs}`);
