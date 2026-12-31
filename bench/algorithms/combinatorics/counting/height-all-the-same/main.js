import { powerBig, readBigInts } from "../../../shared/shared.js";

const kModulo = 998244353n;
const [rows = 0n, columns = 0n, low = 0n, high = 0n] = readBigInts();
const cells = rows * columns;
const all = powerBig(high - low + 1n, cells, kModulo);
const difference = (high - low) % 2n === 0n ? 1n : 0n;
const half = (kModulo + 1n) / 2n;

console.log(
  String(cells % 2n === 1n ? all : ((all + difference) * half) % kModulo),
);
