import { readTriple } from "../../../shared/shared.js";

const [red, green, blue] = readTriple();
const least = Math.min(red, green, blue);

function main() {
  let best = 0;

  for (let mixed = 0; mixed <= Math.min(2, least); mixed++) {
    const single =
      Math.trunc((red - mixed) / 3) +
      Math.trunc((green - mixed) / 3) +
      Math.trunc((blue - mixed) / 3);

    best = Math.max(best, mixed + single);
  }

  console.log(best);
}

main();
