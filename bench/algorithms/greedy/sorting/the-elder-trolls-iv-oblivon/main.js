import { minBig, readBigInts } from "../../../shared/shared.js";

const [x = 1n, y = 1n, z = 1n, strokes = 0n] = readBigInts();
const [small = 0n, middle = 0n, large = 0n] = [x, y, z].sort((a, b) =>
  Number(a - b),
);
const first = minBig(small - 1n, strokes / 3n);
const second = minBig(middle - 1n, (strokes - first) / 2n);
const third = minBig(large - 1n, strokes - first - second);

console.log(String((first + 1n) * (second + 1n) * (third + 1n)));
