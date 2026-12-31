import { readBigInts } from "../../../shared/shared.js";

function gifts(all, friends, known, wanted) {
  if (friends <= 0n) {
    return -1n;
  }

  const needed = known + wanted;
  const each = needed / friends + (needed % friends === 0n ? 0n : 1n);

  return each > all / friends ? -1n : each;
}

const [all = 0n, friends = 0n, known = 0n, wanted = 0n] = readBigInts();

console.log(String(gifts(all, friends, known, wanted)));
