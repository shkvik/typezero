import { readInt, readInts } from "../../../shared/shared.js";

readInt();

function main() {
  let length = 0;
  let last = 2000000000;

  for (const limit of readInts().sort((a, b) => b - a)) {
    last = Math.max(0, Math.min(limit, last - 1));
    length += last;
  }

  console.log(length);
}

main();
