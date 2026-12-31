import { readInt, readText } from "../../shared/shared.js";

readInt();

const digits = [...readText()].map((digit) => "0123456789".indexOf(digit));
const rows = digits.map((digit) =>
  digit === 0 ? 3 : Math.trunc((digit - 1) / 3),
);
const columns = digits.map((digit) => (digit === 0 ? 1 : (digit - 1) % 3));

function main() {
  let numbers = 0;

  for (let up = -3; up <= 3; up++) {
    for (let left = -2; left <= 2; left++) {
      const isInside = rows.every((row, index) => {
        const nextRow = row + up;
        const nextColumn = columns[index] + left;

        return (
          nextRow >= 0 &&
          nextColumn >= 0 &&
          ((nextRow <= 2 && nextColumn <= 2) ||
            (nextRow === 3 && nextColumn === 1))
        );
      });

      if (isInside) {
        numbers++;
      }
    }
  }

  console.log(numbers === 1 ? "YES" : "NO");
}

main();
