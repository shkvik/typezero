import { readTriple } from "../../../shared/shared.js";

function smallestFactor(value) {
  for (let factor = 2; factor * factor <= value; factor++) {
    if (value % factor === 0) {
      return factor;
    }
  }

  return value;
}

function highest(floors, reach) {
  const top = Math.min(floors, 2 * reach);

  if (floors === 1 || reach === 0) {
    return 1;
  }
  if (top % 2 === 0) {
    return top;
  }

  const factor = smallestFactor(top);

  return factor > 0 && top - Math.trunc(top / factor) <= reach ? top : top - 1;
}

const [floors, reach, start] = readTriple();

if (start > 0) {
  console.log(
    start * highest(Math.trunc(floors / start), Math.trunc(reach / start)),
  );
}
