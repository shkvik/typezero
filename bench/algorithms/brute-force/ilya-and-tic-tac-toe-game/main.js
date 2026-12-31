import { readText } from "../../shared/shared.js";

const field = [readText(), readText(), readText(), readText()];
const cell = (row, column) =>
  row >= 0 && column >= 0 ? (field[row]?.at(column) ?? "") : "";
const kSteps = [
  [0, 1],
  [1, 0],
  [1, 1],
  [1, -1],
];

function main() {
  let canWin = false;

  for (let row = 0; row < 4; row++) {
    for (let column = 0; column < 4; column++) {
      for (const [stepRow = 0, stepColumn = 0] of kSteps) {
        const line = [0, 1, 2]
          .map((index) =>
            cell(row + index * stepRow, column + index * stepColumn),
          )
          .sort()
          .join("");

        if (line === ".xx") {
          canWin = true;
        }
      }
    }
  }

  console.log(canWin ? "YES" : "NO");
}

main();
