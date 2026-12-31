import { readInt, readInts } from "../../shared/shared.js";

readInt();

function main() {
  let sum = 0;
  let decider = 0;

  for (const slice of readInts().reverse()) {
    decider = Math.max(decider, slice + sum - decider);
    sum += slice;
  }

  console.log(`${sum - decider} ${decider}`);
}

main();
