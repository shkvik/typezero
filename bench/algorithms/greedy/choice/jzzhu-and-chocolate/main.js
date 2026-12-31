import { maxBig, minBig, readBigTriple } from "../../../shared/shared.js";

const [rows, columns, cuts] = readBigTriple();

function largest(first, second) {
  const along = minBig(cuts, first - 1n);
  const rest = cuts - along;

  return rest > second - 1n || rest < 0n || along < 0n
    ? -1n
    : (first / (along + 1n)) * (second / (rest + 1n));
}

console.log(String(maxBig(largest(rows, columns), largest(columns, rows))));
