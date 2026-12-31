import { readPair, readText } from "../../../shared/shared.js";

const [rows] = readPair();
const grid = [];

for (let row = 0; row < rows; row++) {
  grid.push(readText());
}

const isPig = (row, column) =>
  row >= 0 && column >= 0 && grid[row]?.at(column) === "P";

function main() {
  let eaten = 0;

  for (const [row, line] of grid.entries()) {
    for (const [column, cell] of [...line].entries()) {
      const hasPig =
        isPig(row - 1, column) ||
        isPig(row + 1, column) ||
        isPig(row, column - 1) ||
        isPig(row, column + 1);

      if (cell === "W" && hasPig) {
        eaten++;
      }
    }
  }

  console.log(eaten);
}

main();
