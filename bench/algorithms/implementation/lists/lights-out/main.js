import { readInts } from "../../../shared/shared.js";

const presses = [0, 1, 2].map(() => readInts());

function pressed(row, column) {
  return presses[row]?.[column] ?? 0;
}

for (let row = 0; row < 3; row++) {
  let line = "";

  for (let column = 0; column < 3; column++) {
    const aside = pressed(row, column - 1) + pressed(row, column + 1);
    const along = pressed(row - 1, column) + pressed(row + 1, column);

    line += (pressed(row, column) + aside + along) % 2 === 0 ? "1" : "0";
  }

  console.log(line);
}
