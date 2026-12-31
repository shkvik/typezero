import { readInt } from "../../../shared/shared.js";

const count = readInt();

function main() {
  let angles = new Set([0]);

  for (let turn = 0; turn < count; turn++) {
    const own = readInt();
    const next = new Set();

    for (const angle of angles) {
      next.add((angle + own) % 360);
      next.add((angle - own + 360) % 360);
    }

    angles = next;
  }

  console.log(angles.has(0) ? "YES" : "NO");
}

main();
