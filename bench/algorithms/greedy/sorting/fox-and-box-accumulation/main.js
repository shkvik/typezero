import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const strengths = readInts().sort((a, b) => a - b);

function main() {
  let piles = 1;

  for (const [index, strength] of strengths.entries()) {
    const height = Math.max(0, strength) + 1;

    piles = Math.max(piles, Math.trunc((index + height) / height));
  }

  console.log(piles);
}

main();
