import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const pairs = readInts();
const first = pairs.indexOf(1);
const last = pairs.lastIndexOf(1);

function main() {
  let count = 0;

  for (let index = first; index >= 0 && index <= last; index++) {
    const isNear =
      (pairs[index - 1] ?? 0) === 1 && (pairs[index + 1] ?? 0) === 1;

    if ((pairs[index] ?? 0) === 1 || isNear) {
      count++;
    }
  }

  console.log(count);
}

main();
