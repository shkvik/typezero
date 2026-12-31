import { multiply, readBigPair } from "../../../shared/shared.js";

const MODULO = 1000000007;
const [length, letters] = readBigPair();
const base = Number(letters);
const size = base + 1;

function one() {
  return Array.from({ length: size }, (_, row) =>
    Array.from({ length: size }, (_, column) => (row === column ? 1 : 0)),
  );
}

function applied(vector, matrix) {
  const result = new Array(size).fill(0);

  for (const [row, value] of vector.entries()) {
    for (let column = 0; value !== 0 && column < size; column++) {
      result[column] = (result[column] + multiply(value, matrix[row][column], MODULO)) % MODULO;
    }
  }

  return result;
}

function times(first, second) {
  return first.map((row) => applied(row, second));
}

/** The blocks that are longer by the base: each one goes over all the shifts of the shorter ones. */
function nextLevel(level) {
  const prefixes = [one()];
  const suffixes = [one()];

  for (let index = 0; index < base; index++) {
    prefixes.push(times(prefixes[index], level[index]));
    suffixes.push(times(level[base - 1 - index], suffixes[index]));
  }

  return level.map((_, shift) => times(suffixes[base - shift], prefixes[shift]));
}

function letterStep(letter) {
  return one().map((row) => row.map((value, column) => (column === letter ? 1 : value)));
}

const levels = [Array.from({ length: base }, (_, letter) => letterStep(letter))];
const digits = [];

for (let left = length; left > 0n; left /= letters) {
  digits.push(Number(left % letters));

  if (left >= letters) {
    levels.push(nextLevel(levels[levels.length - 1]));
  }
}

let vector = new Array(size).fill(0);
let shift = 0;

vector[base] = 1;

for (const [index, digit] of [...digits.entries()].reverse()) {
  for (let step = 0; step < digit; step++) {
    vector = applied(vector, levels[index][(shift + step) % base]);
  }

  shift += digit;
}

console.log(vector.reduce((sum, value) => (sum + value) % MODULO, 0));
