import { multiply, power, readPair, Table } from "../../../shared/shared.js";

const MODULO = 1000000007;
const SIZE = 52;
const [changes, cut] = readPair();
/** The worlds by the number of changes and the size of the least cut. */
const worlds = new Table(changes + 1, SIZE, 0);
/** The worlds with a cut of this size or a larger one. */
const suffixes = new Table(changes + 1, SIZE + 1, 0);
const inverses = Array.from({ length: SIZE }, (_, index) => power(index, MODULO - 2, MODULO));

/** The ways to make a pair of worlds in a row in place of an edge, by the size of the least cut. */
function pairsOf(used) {
  const result = new Array(SIZE + 1).fill(0);

  for (let size = 1; size < SIZE; size++) {
    for (let left = 0; left < used; left++) {
      const first = suffixes.get(left, size);
      const second = suffixes.get(used - 1 - left, size);

      result[size] = (result[size] + multiply(first, second, MODULO)) % MODULO;
    }
  }

  return result;
}

/** Adds some worlds of so many kinds, each with such changes and such a cut, next to each other. */
function take(used, size, kinds) {
  for (let row = changes; row >= used; row--) {
    for (let column = SIZE - 1; column > size; column--) {
      let choices = 1;
      let total = worlds.get(row, column);

      for (let copies = 1; copies * used <= row && copies * size < column; copies++) {
        choices = multiply(choices, (kinds + copies - 1) % MODULO, MODULO);
        choices = multiply(choices, inverses[copies], MODULO);
        total += multiply(choices, worlds.get(row - copies * used, column - copies * size), MODULO);
      }

      worlds.set(row, column, total % MODULO);
    }
  }
}

function closeRow(row) {
  for (let size = SIZE - 1; size >= 0; size--) {
    suffixes.set(row, size, (suffixes.get(row, size + 1) + worlds.get(row, size)) % MODULO);
  }
}

worlds.set(0, 1, 1);
closeRow(0);

for (let used = 1; used <= changes; used++) {
  const pairs = pairsOf(used);

  for (let size = 1; size < SIZE - 1; size++) {
    const kinds = (pairs[size] - pairs[size + 1] + MODULO) % MODULO;

    if (kinds !== 0) {
      take(used, size, kinds);
    }
  }

  closeRow(used);
}

console.log(worlds.get(changes, cut));
