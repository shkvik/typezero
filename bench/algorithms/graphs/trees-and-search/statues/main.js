import { readText } from "../../../shared/shared.js";

const board = [
  readText(),
  readText(),
  readText(),
  readText(),
  readText(),
  readText(),
  readText(),
  readText(),
];
const hasStatue = (row, column) => row >= 0 && board[row]?.at(column) === "S";

function main() {
  let places = new Set([56]);

  for (let turn = 0; turn < 8; turn++) {
    const next = new Set();

    for (const place of places) {
      for (
        let row = Math.trunc(place / 8) - 1;
        row <= Math.trunc(place / 8) + 1;
        row++
      ) {
        for (
          let column = (place % 8) - 1;
          column <= (place % 8) + 1;
          column++
        ) {
          const isInside = row >= 0 && row < 8 && column >= 0 && column < 8;

          if (
            isInside &&
            !hasStatue(row - turn, column) &&
            !hasStatue(row - turn - 1, column)
          ) {
            next.add(row * 8 + column);
          }
        }
      }
    }

    places = next;
  }

  console.log(places.size > 0 ? "WIN" : "LOSE");
}

main();
