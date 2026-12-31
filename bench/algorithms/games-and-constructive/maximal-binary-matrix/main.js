import { Table, readPair } from "../../shared/shared.js";

const [size, ones] = readPair();
const matrix = new Table(size, size, 0);

function main() {
  let left = ones;

  for (let row = 0; row < size; row++) {
    for (let column = row; column < size; column++) {
      const price = row === column ? 1 : 2;

      if (matrix.get(row, column) === 0 && left >= price) {
        matrix.set(row, column, 1);
        matrix.set(column, row, 1);
        left -= price;
      }
    }
  }

  if (left > 0) {
    console.log(-1);
  } else {
    for (let row = 0; row < size; row++) {
      const line = new Array(size)
        .fill(0)
        .map((_, column) => matrix.get(row, column));

      console.log(line.join(" "));
    }
  }
}

main();
