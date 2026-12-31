import { readInt, readInts } from "../../../shared/shared.js";

readInt();

function main() {
  let last = -1;
  let ways = 0;

  for (const [index, nut] of readInts().entries()) {
    if (nut === 1) {
      ways = last < 0 ? 1 : ways * (index - last);
      last = index;
    }
  }

  console.log(ways);
}

main();
