import { Factorials, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const moves = readInt();
const factorials = new Factorials(2 * moves + 2, kModulo);
const states = factorials.choose(2 * moves + 2, moves + 1);

console.log((states + kModulo - 1) % kModulo);
