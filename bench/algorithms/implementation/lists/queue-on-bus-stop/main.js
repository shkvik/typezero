import { readInts, readPair } from "../../../shared/shared.js";

const [, seats] = readPair();

function main() {
  let buses = 1;
  let taken = 0;

  for (const group of readInts()) {
    if (taken + group > seats) {
      buses++;
      taken = 0;
    }

    taken += group;
  }

  console.log(buses);
}

main();
