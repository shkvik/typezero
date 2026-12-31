import { readTriple } from "../../shared/shared.js";

const [rows, columns, area] = readTriple();

function main() {
  let total = 0;

  for (let a = 0; 2 * a < rows; a++) {
    for (let b = 0; 2 * b < columns; b++) {
      const whole = (2 * a + 1) * (2 * b + 1);

      if (whole === area) {
        const nested = 2 * (a + 1) * (b + 1) - 1;

        total += nested * (rows - 2 * a) * (columns - 2 * b);
      }

      if (whole >= area) {
        break;
      }

      for (let c = 0; c < a; c++) {
        const step = 2 * (2 * c + 1);

        if ((area - whole) % step === 0) {
          const d = b + Math.trunc((area - whole) / step);

          if (2 * d < columns) {
            total += 2 * (rows - 2 * a) * (columns - 2 * d);
          }
        }
      }
    }
  }

  console.log(total);
}

main();
