import { readPair, readText } from "../../shared/shared.js";

const [rows, columns] = readPair();
const cake = [];

for (let row = 0; row < rows; row++) {
  cake.push(readText());
}

function main() {
  let cells = 0;

  for (const line of cake) {
    for (let column = 0; column < columns; column++) {
      const isFree = cake.every((other) => other.at(column) !== "S");

      if (isFree || !line.includes("S")) {
        cells++;
      }
    }
  }

  console.log(cells);
}

main();
