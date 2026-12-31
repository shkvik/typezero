import { Factorials, multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [height, width, moves] = readTriple();
const factorials = new Factorials(1000, kModulo);
const rows = factorials.choose(height - 1, 2 * moves);
const columns = factorials.choose(width - 1, 2 * moves);

console.log(multiply(rows, columns, kModulo));
