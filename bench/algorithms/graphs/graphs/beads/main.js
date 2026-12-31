import { readPair } from "../../../shared/shared.js";

const [size, index] = readPair();
const beads = new Array(size).fill(-1);

function count(place, isLess, isLessTurned) {
  const other = size - 1 - place;

  if (place > other) {
    return 1;
  }

  let total = 0;

  for (let left = 0; left < 2; left++) {
    for (let right = 0; right < 2; right++) {
      const isFine =
        (beads[place] === -1 || beads[place] === left) &&
        (beads[other] === -1 || beads[other] === right) &&
        (place < other || left === right) &&
        (isLess || left <= right) &&
        (isLessTurned || left <= 1 - right);

      if (isFine) {
        total += counted(
          place + 1,
          isLess || left < right,
          isLessTurned || left < 1 - right,
        );
      }
    }
  }

  return total;
}

const known = new Array(4 * (size + 2)).fill(-1);

function counted(place, isLess, isLessTurned) {
  const cell = place * 4 + (isLess ? 2 : 0) + (isLessTurned ? 1 : 0);

  if (known[cell] < 0) {
    known[cell] = count(place, isLess, isLessTurned);
  }

  return known[cell];
}

function strings() {
  known.fill(-1);

  return counted(0, false, false);
}

function main() {
  let rank = index + 1;

  beads[0] = 0;

  if (strings() < rank) {
    console.log(-1);
  } else {
    for (let place = 1; place < size; place++) {
      beads[place] = 0;

      const own = strings();

      if (own < rank) {
        rank -= own;
        beads[place] = 1;
      }
    }

    console.log(beads.join(""));
  }
}

main();
