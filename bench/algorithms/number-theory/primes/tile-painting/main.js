import { readInt } from "../../../shared/shared.js";

function colors(length) {
  for (let factor = 2; factor * factor <= length; factor++) {
    if (length % factor === 0) {
      let rest = length;

      while (rest % factor === 0) {
        rest = Math.trunc(rest / factor);
      }

      return rest === 1 ? factor : 1;
    }
  }

  return length;
}

console.log(colors(readInt()));
