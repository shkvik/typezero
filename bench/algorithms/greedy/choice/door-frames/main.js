import { readInt } from "../../../shared/shared.js";

const length = readInt();
const tall = readInt();
const wide = readInt();

function bars(talls, wides) {
  if (talls === 0 && wides === 0) {
    return 0;
  }

  let best = 6;

  for (let a = 0; a <= talls; a++) {
    for (let b = 0; b <= wides; b++) {
      if (a + b > 0 && a * tall + b * wide <= length) {
        best = Math.min(best, 1 + bars(talls - a, wides - b));
      }
    }
  }

  return best;
}

console.log(bars(4, 2));
