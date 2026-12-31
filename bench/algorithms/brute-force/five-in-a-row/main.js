import { readText } from "../../shared/shared.js";

const field = [];

for (let row = 0; row < 10; row++) {
  field.push(readText());
}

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

  for (let row = 0; row < 10; row++) {
    for (let column = 0; column < 10; column++) {
      for (const [stepRow = 0, stepColumn = 0] of kSteps) {
        const line = [0, 1, 2, 3, 4]
          .map((index) =>
            cell(row + index * stepRow, column + index * stepColumn),
          )
          .sort()
          .join("");

        canWin ||= line === ".XXXX";
      }
    }
  }

  console.log(canWin ? "YES" : "NO");
}

main();
