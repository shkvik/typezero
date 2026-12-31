import { readBigInts } from "../../../shared/shared.js";

/** What a second does with the place, the speed, the time and the unit. */
const STEP = [
  [2n, 1n, 1n, 0n, 1n, 2n],
  [1n, 2n, 0n, 1n, 1n, 2n],
  [1n, 1n, 1n, 0n, 1n, 2n],
  [1n, 1n, 0n, 1n, 1n, 2n],
  [0n, 0n, 0n, 0n, 1n, 1n],
  [0n, 0n, 0n, 0n, 0n, 1n],
];

const [size, sx, sy, dx, dy, time] = readBigInts();

function product(one, other) {
  return one.map((row) =>
    row.map((_, column) => row.reduce((sum, own, middle) => sum + own * other[middle][column], 0n) % size),
  );
}

let square = STEP;
let result = STEP.map((row, index) => row.map((_, column) => (index === column ? 1n : 0n)));

for (let left = time; left > 0n; left /= 2n) {
  if (left % 2n === 1n) {
    result = product(result, square);
  }

  square = product(square, square);
}

const start = [sx - 1n, sy - 1n, dx, dy, 0n, 1n].map((value) => ((value % size) + size) % size);

function coordinate(row) {
  return (start.reduce((sum, own, index) => sum + own * result[row][index], 0n) % size) + 1n;
}

console.log(`${coordinate(0)} ${coordinate(1)}`);
