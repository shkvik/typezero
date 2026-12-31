import { readText } from "../../shared/shared.js";

const rows = [0, 1, 2, 3].map(() => readText());

function black(row, column) {
  return rows[row]?.[column] === "#" ? 1 : 0;
}

function main() {
  let passed = false;

  for (let row = 0; row < 3; row++) {
    for (let column = 0; column < 3; column++) {
      const upper = black(row, column) + black(row, column + 1);
      const lower = black(row + 1, column) + black(row + 1, column + 1);

      passed = passed || upper + lower !== 2;
    }
  }

  console.log(passed ? "YES" : "NO");
}

main();
