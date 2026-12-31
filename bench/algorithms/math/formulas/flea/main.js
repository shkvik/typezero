import { readTriple } from "../../../shared/shared.js";

const [length, width, jump] = readTriple();

function starts(size) {
  if (jump <= 0) {
    return 0;
  }

  const last = size - 1;

  return ((last % jump) + 1) * (Math.trunc(last / jump) + 1);
}

console.log(starts(length) * starts(width));
