import { powerBig, readBigInts } from "../../../shared/shared.js";

const MODULO = 1000000007n;
/** The powers of the numbers are taken modulo one less than the prime. */
const ORDER = MODULO - 1n;

function product(one, other) {
  return one.map((row) =>
    [0, 1, 2].map((column) => row.reduce((sum, value, middle) => sum + value * other[middle][column], 0n) % ORDER),
  );
}

const [index, first, second, third, base] = readBigInts();
let square = [
  [1n, 1n, 1n],
  [1n, 0n, 0n],
  [0n, 1n, 0n],
];
let result = [
  [1n, 0n, 0n],
  [0n, 1n, 0n],
  [0n, 0n, 1n],
];
for (let left = index - 3n; left > 0n; left /= 2n) {
  if (left % 2n === 1n) {
    result = product(result, square);
  }
  square = product(square, square);
}
let answer = powerBig(powerBig(base, index % ORDER, MODULO), MODULO - 2n, MODULO);
for (const [place, value] of [third, second, first].entries()) {
  const start = value * powerBig(base, BigInt(3 - place), MODULO);
  answer = (answer * powerBig(start % MODULO, result[0][place], MODULO)) % MODULO;
}
console.log(String(answer));
