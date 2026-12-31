import { maxBig, readBigInts } from "../../shared/shared.js";

const [rows = 1n, columns = 1n, height = 1n, width = 1n] = readBigInts();
const [start = 0n, x = 0n, y = 0n, z = 1n] = readBigInts();

function heights() {
  if (z <= 0n) {
    return 0n;
  }

  const wide = columns - width + 1n;
  const least = new Array(Number(rows * wide)).fill(0n);
  const queue = new Array(Number(maxBig(rows, columns) + 1n)).fill(0n);
  const line = new Array(Number(columns)).fill(0n);
  let value = start;

  for (let row = 0n; row < rows; row++) {
    let head = 0n;
    let tail = 0n;

    for (let column = 0n; column < columns; column++) {
      if (column >= 0 && column < line.length) {
        line[column] = value;
      }

      while (tail > head && (line[queue[tail - 1n] ?? 0] ?? 0) >= value) {
        tail--;
      }

      if (tail >= 0 && tail < queue.length) {
        queue[tail] = column;
      }
      tail++;

      if ((queue[head] ?? 0) <= column - width) {
        head++;
      }

      if (column >= width - 1n) {
        if (
          row * wide + column - width + 1n >= 0 &&
          row * wide + column - width + 1n < least.length
        ) {
          least[row * wide + column - width + 1n] = line[queue[head] ?? 0] ?? 0;
        }
      }

      value = (value * x + y) % z;
    }
  }

  let total = 0n;

  for (let column = 0n; column < wide; column++) {
    let head = 0n;
    let tail = 0n;

    for (let row = 0n; row < rows; row++) {
      const own = least[row * wide + column] ?? 0;

      while (
        tail > head &&
        (least[(queue[tail - 1n] ?? 0) * wide + column] ?? 0) >= own
      ) {
        tail--;
      }

      if (tail >= 0 && tail < queue.length) {
        queue[tail] = row;
      }
      tail++;

      if ((queue[head] ?? 0) <= row - height) {
        head++;
      }

      if (row >= height - 1n) {
        total += least[(queue[head] ?? 0) * wide + column] ?? 0;
      }
    }
  }

  return total;
}

console.log(String(heights()));
