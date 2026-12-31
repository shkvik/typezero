import { readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();
const seen = new Array(Math.max(0, 20 * columns + 1)).fill(false);
const distinct = [0];

function main() {
  let found = 0;

  for (let factor = 1; factor < 20; factor++) {
    for (let column = 1; column <= columns; column++) {
      const exponent = factor * column;

      if (
        exponent >= 0 &&
        exponent < seen.length &&
        !(seen[exponent] ?? true)
      ) {
        seen[exponent] = true;
        found++;
      }
    }

    distinct.push(found);
  }

  const taken = new Array(Math.max(0, rows + 1)).fill(false);
  let answer = 1;

  for (let base = 2; base <= rows; base++) {
    if (taken[base] ?? true) {
      continue;
    }

    let powers = 0;

    for (let value = base; value <= rows; value *= base) {
      if (value >= 0 && value < taken.length) {
        taken[value] = true;
      }

      powers++;
    }

    answer += distinct[powers];
  }

  console.log(answer);
}

main();
