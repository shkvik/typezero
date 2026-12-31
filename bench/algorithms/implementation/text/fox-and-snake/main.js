import { readPair } from "../../../shared/shared.js";

const [rows, columns] = readPair();

for (let row = 0; row < rows; row++) {
  const dots = ".".repeat(Math.max(0, columns - 1));

  if (row % 2 === 0) {
    console.log("#".repeat(Math.max(0, columns)));
  } else {
    console.log(row % 4 === 1 ? `${dots}#` : `#${dots}`);
  }
}
