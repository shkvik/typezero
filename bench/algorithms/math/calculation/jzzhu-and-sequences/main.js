import { readInt, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [x, y] = readPair();
const values = [x, y, y - x, -x, -y, x - y];
const value = values[(readInt() - 1) % 6];

console.log(((value % kModulo) + kModulo) % kModulo);
