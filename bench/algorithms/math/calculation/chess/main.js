import { readText } from "../../../shared/shared.js";

function read() {
  const text = readText();

  return {
    column: "abcdefgh".indexOf(text[0] ?? ""),
    row: Number(text[1] ?? "") - 1,
  };
}

function near(one, other) {
  const wide = Math.abs(one.column - other.column);
  const high = Math.abs(one.row - other.row);

  return wide * high === 2 || wide + high === 0;
}

const rook = read();
const knight = read();

function main() {
  let ways = 0;

  for (let column = 0; column < 8; column++) {
    for (let row = 0; row < 8; row++) {
      const place = { column, row };
      const beaten = column === rook.column || row === rook.row;

      if (!beaten && !near(place, rook) && !near(place, knight)) {
        ways++;
      }
    }
  }

  console.log(ways);
}

main();
