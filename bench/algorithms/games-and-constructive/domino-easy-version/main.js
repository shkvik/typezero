import { readInt, readTriple } from "../../shared/shared.js";

function isPossible(rows, columns, across) {
  if (rows % 2 === 1) {
    const rest = across - Math.trunc(columns / 2);

    return rest >= 0 && rest % 2 === 0;
  }
  if (columns % 2 === 1) {
    return isPossible(columns, rows, Math.trunc((rows * columns) / 2) - across);
  }

  return across % 2 === 0;
}

for (let left = readInt(); left > 0; left--) {
  const [rows, columns, across] = readTriple();

  console.log(isPossible(rows, columns, across) ? "YES" : "NO");
}
