import { readInts } from "../../../shared/shared.js";

const [n = 1, m = 1, i = 1, j = 1, a = 1, b = 1] = readInts();

function main() {
  let best = -1;

  if ((i === 1 || i === n) && (j === 1 || j === m)) {
    best = 0;
  } else if (a > 0 && b > 0 && a <= n - 1 && b <= m - 1) {
    for (const rows of [i - 1, n - i]) {
      for (const columns of [j - 1, m - j]) {
        if (rows % a === 0 && columns % b === 0) {
          const first = Math.trunc(rows / a);
          const second = Math.trunc(columns / b);

          if (first % 2 === second % 2) {
            const steps = Math.max(first, second);

            best = best < 0 ? steps : Math.min(best, steps);
          }
        }
      }
    }
  }

  console.log(best < 0 ? "Poor Inna and pony!" : String(best));
}

main();
