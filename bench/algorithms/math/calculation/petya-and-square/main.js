import { readTriple } from "../../../shared/shared.js";

const [size, row, column] = readTriple();
const middle = [Math.trunc(size / 2), Math.trunc(size / 2) + 1];

console.log(middle.includes(row) && middle.includes(column) ? "NO" : "YES");
