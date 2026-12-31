import { readInts } from "../../../shared/shared.js";

const have = readInts();
const needed = readInts();

function main() {
  let extra = 0;
  let missing = 0;

  for (const [index, count] of have.entries()) {
    const gap = count - needed[index];

    if (gap > 0) {
      extra += Math.trunc(gap / 2);
    } else {
      missing -= gap;
    }
  }

  console.log(extra >= missing ? "Yes" : "No");
}

main();
