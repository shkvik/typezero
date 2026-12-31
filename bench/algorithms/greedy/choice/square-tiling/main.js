import { readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();
const cells = Array.from({ length: rows }, () => new Array(columns).fill(""));

function colorAt(row, column) {
  return cells[row]?.[column] ?? "none";
}

function smallest(row, column, hasLeft) {
  const near = [colorAt(row - 1, column), colorAt(row, column + 1), hasLeft ? colorAt(row, column - 1) : "none"];
  return [..."ABCDEF"].find((letter) => !near.includes(letter));
}

function paintSquare(row, column) {
  const letter = smallest(row, column, true);
  let size = 1;
  while (
    colorAt(row + size, column) === "" &&
    colorAt(row, column + size) === "" &&
    smallest(row, column + size, false) === letter
  ) {
    size++;
  }
  for (let down = row; down < row + size; down++) {
    cells[down].fill(letter, column, column + size);
  }
}

for (let row = 0; row < rows; row++) {
  for (let column = 0; column < columns; column++) {
    if (colorAt(row, column) === "") {
      paintSquare(row, column);
    }
  }
}
console.log(cells.map((line) => line.join("")).join("\n"));
