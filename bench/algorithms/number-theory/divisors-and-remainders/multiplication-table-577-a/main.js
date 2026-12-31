import { readPair } from "../../../shared/shared.js";

const [size, value] = readPair();
const rows = Array.from({ length: size }, (_, index) => index + 1).filter(
  (row) => value % row === 0 && Math.trunc(value / row) <= size,
);

console.log(rows.length);
