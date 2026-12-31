import { readInt, readInts } from "../../shared/shared.js";

function isLosing(first, second) {
  const columns = new Set();
  const diagonals = new Set();

  for (let row = 0; row <= first; row++) {
    let column = 0;

    while (columns.has(column) || diagonals.has(row - column)) {
      column++;
    }

    if (row === first) {
      return column === second;
    }

    columns.add(column);
    diagonals.add(row - column);
  }

  return false;
}

function isFirst(piles) {
  switch (piles.length) {
    case 1:
      return piles[0] !== 0;
    case 2:
      return !isLosing(piles[0] ?? 0, piles[1] ?? 0);
    default:
      return piles.reduce((xor, pile) => xor ^ pile, 0) !== 0;
  }
}

readInt();
console.log(isFirst(readInts()) ? "BitLGM" : "BitAryo");
