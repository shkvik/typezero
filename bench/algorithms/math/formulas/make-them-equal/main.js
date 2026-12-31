import { readInt, readInts } from "../../../shared/shared.js";

function smallestStep(values) {
  const different = [...new Set(values)].sort((a, b) => a - b);
  const [low, middle, high] = different;

  if (low === undefined || middle === undefined) {
    return 0;
  }
  if (high === undefined) {
    const gap = middle - low;

    return gap % 2 === 0 ? Math.trunc(gap / 2) : gap;
  }

  return different.length === 3 && high - middle === middle - low
    ? middle - low
    : -1;
}

readInt();
console.log(smallestStep(readInts()));
