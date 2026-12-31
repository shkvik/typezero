import { maxBig, readBigPair } from "../../../shared/shared.js";

const [slope, height] = readBigPair();

function main() {
  let best = 0n;

  for (let y = 0n; y <= height; y++) {
    const x = slope * (height - y);
    const sum = ((x + 1n) * (y + 1n) * (x + y)) / 2n;

    best = maxBig(best, sum);
  }

  console.log(String(best));
}

main();
