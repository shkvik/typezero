import { powerBig, readBigInts } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [rows = 0n, columns = 0n, colors = 0n, height = 0n, width = 0n] =
  readBigInts();
const [ax = 0n, ay = 0n, bx = 0n, by = 0n] = readBigInts();
const isSame = ax === bx && ay === by;
const free = rows * columns - (isSame ? 0n : height * width);

console.log(String(powerBig(colors, free, kModulo)));
