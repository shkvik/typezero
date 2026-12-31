import { readInt } from "../../../shared/shared.js";

const pixels = readInt();

function main() {
  let rows = 1;

  for (let size = 1; size * size <= pixels; size++) {
    if (pixels % size === 0) {
      rows = size;
    }
  }

  if (rows > 0) {
    console.log(`${rows} ${Math.trunc(pixels / rows)}`);
  }
}

main();
