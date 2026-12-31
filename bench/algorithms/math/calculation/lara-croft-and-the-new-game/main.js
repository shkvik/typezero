import { readBigTriple } from "../../../shared/shared.js";

const [rows, columns, moves] = readBigTriple();

if (moves < rows) {
  console.log(`${moves + 1n} 1`);
} else if (columns > 1n) {
  const rest = moves - rows;
  const line = rest / (columns - 1n);
  const place = rest % (columns - 1n);

  console.log(
    `${rows - line} ${line % 2n === 0n ? place + 2n : columns - place}`,
  );
}
