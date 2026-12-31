import { readInts, readPair } from "../../shared/shared.js";

const [rows = 0, columns = 0, count = 0, least = 0] = readInts();
const violas = [];

for (let index = 0; index < count; index++) {
  const [row, column] = readPair();

  violas.push({ row, column });
}

function main() {
  let pictures = 0;

  for (let top = 1; top <= rows; top++) {
    for (let bottom = top; bottom <= rows; bottom++) {
      for (let left = 1; left <= columns; left++) {
        for (let right = left; right <= columns; right++) {
          const inside = violas.filter(
            ({ row, column }) =>
              row >= top && row <= bottom && column >= left && column <= right,
          );

          if (inside.length >= least) {
            pictures++;
          }
        }
      }
    }
  }

  console.log(pictures);
}

main();
