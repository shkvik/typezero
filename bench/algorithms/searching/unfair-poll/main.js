import { maxBig, minBig, readBigInts } from "../../shared/shared.js";

const [rows = 1n, columns = 1n, questions = 0n, x = 1n, y = 1n] = readBigInts();
const order = [];

for (let row = 0n; row < rows; row++) {
  order.push(row);
}

for (let row = rows - 2n; row > 0n; row--) {
  order.push(row);
}

const period = maxBig(1n, BigInt(order.length) * columns);
const counts = new Array(Number(rows * columns)).fill(0n);

function main() {
  let left = questions % period;

  for (const row of order) {
    for (let column = 0n; column < columns; column++) {
      const extra = left > 0n ? 1n : 0n;

      if (
        row * columns + column >= 0 &&
        row * columns + column < counts.length
      ) {
        counts[row * columns + column] += questions / period + extra;
      }
      left--;
    }
  }

  const own = counts[(x - 1n) * columns + y - 1n] ?? 0;
  const most = counts.reduce((best, count) => maxBig(best, count), 0n);
  const least = counts.reduce((best, count) => minBig(best, count), most);

  console.log(`${most} ${least} ${own}`);
}

main();
