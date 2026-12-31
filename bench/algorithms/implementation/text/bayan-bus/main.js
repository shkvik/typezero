import { readInt } from "../../../shared/shared.js";

const people = readInt();
const seats = [[], [], [], []];

function main() {
  let taken = 0;

  for (let column = 0; column < 11; column++) {
    for (let row = 0; row < 4; row++) {
      if (row === 2 && column > 0) {
        continue;
      }

      seats[row]?.push(taken < people ? "O" : "#");
      taken++;
    }
  }

  const line = (row) => (seats[row] ?? []).join(".");

  console.log("+------------------------+");
  console.log(`|${line(0)}.|D|)`);
  console.log(`|${line(1)}.|.|`);
  console.log(`|${line(2)}.......................|`);
  console.log(`|${line(3)}.|.|)`);
  console.log("+------------------------+");
}

main();
