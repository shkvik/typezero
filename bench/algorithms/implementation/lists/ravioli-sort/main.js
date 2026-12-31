import { readInt, readInts } from "../../../shared/shared.js";

function isSorted(given) {
  const stacks = given;

  while (stacks.length > 0) {
    const slides = stacks.some(
      (height, place) => Math.abs(height - (stacks[place + 1] ?? height)) >= 2,
    );
    if (slides) {
      return false;
    }

    const highest = stacks.reduce((most, height) => Math.max(most, height), 0);

    stacks.splice(stacks.indexOf(highest), 1);
  }

  return true;
}

readInt();
console.log(isSorted(readInts()) ? "YES" : "NO");
