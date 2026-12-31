import { readTriple } from "../../shared/shared.js";

const [logs, length, least] = readTriple();

function canGnaw() {
  for (let factor = 1; factor * factor <= length; factor++) {
    if (length % factor === 0) {
      const isSmall = factor >= least && factor < length;
      const isLarge = Math.trunc(length / factor) >= least && factor > 1;

      if (isSmall || isLarge) {
        return true;
      }
    }
  }

  return false;
}

console.log(logs % 2 === 1 && canGnaw() ? "Timur" : "Marsel");
