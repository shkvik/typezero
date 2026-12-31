import { readInt, readInts } from "../../../shared/shared.js";

const size = readInt();
const middle = Math.trunc(size / 2);
const isGood = (row, column) =>
  row === column ||
  row + column === size - 1 ||
  row === middle ||
  column === middle;

const sums = Array.from({ length: size }, (_, row) =>
  readInts()
    .filter((_, column) => isGood(row, column))
    .reduce((sum, value) => sum + value, 0),
);

console.log(sums.reduce((sum, value) => sum + value, 0));
