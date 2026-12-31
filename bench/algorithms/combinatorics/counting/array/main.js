import { Factorials, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const size = readInt();
const ways = new Factorials(2 * size, kModulo).choose(2 * size - 1, size);

console.log((2 * ways - size + kModulo) % kModulo);
