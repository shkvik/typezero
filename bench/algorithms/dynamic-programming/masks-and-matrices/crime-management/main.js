import { readText, readWords } from "../../../shared/shared.js";

const MODULO = 12345;
const [crimes, conditions] = readText().split(" ");
const kinds = new Map();

for (let index = 0; index < Number(conditions); index++) {
  const [kind, times] = readWords();

  kinds.set(kind, [...(kinds.get(kind) ?? []), Number(times)]);
}

/** A state is the number of crimes of each kind modulo the product of its conditions. */
const groups = [...kinds.values()];
const cycles = groups.map((list) => list.reduce((product, times) => product * times, 1));
const size = cycles.reduce((product, cycle) => product * cycle, 1);

function product(one, other) {
  return one.map((line) => {
    const result = new Array(size).fill(0);

    for (const [middle, value] of line.entries()) {
      for (let column = 0; value !== 0 && column < size; column++) {
        result[column] = (result[column] + value * other[middle][column]) % MODULO;
      }
    }

    return result;
  });
}

let square = Array.from({ length: size }, () => new Array(size).fill(0));
let row = [new Array(size).fill(0)];

row[0][0] = 1;

for (let state = 0; state < size; state++) {
  let unit = 1;

  for (const cycle of cycles) {
    const own = Math.floor(state / unit) % cycle;

    square[state][own === cycle - 1 ? state - own * unit : state + unit]++;
    unit *= cycle;
  }
}

for (let left = BigInt(crimes); left > 0n; left /= 2n) {
  if (left % 2n === 1n) {
    row = product(row, square);
  }

  if (left > 1n) {
    square = product(square, square);
  }
}

function isFree(state) {
  let rest = state;

  return groups.every((list, index) => {
    const own = rest % cycles[index];

    rest = Math.floor(rest / cycles[index]);

    return list.some((times) => own % times === 0);
  });
}

console.log(row[0].reduce((sum, count, state) => (isFree(state) ? sum + count : sum), 0) % MODULO);
