import { readInts } from "../../shared/shared.js";

const [size = 1, x = 1, y = 1, wanted = 1] = readInts();
const walls = [x - 1, size - y, size - x, y - 1];

function lit(time) {
  let count = 2 * time * (time + 1) + 1;

  for (const [index, gap] of walls.entries()) {
    const over = Math.max(0, time - gap);
    const corner = Math.max(0, time - gap - walls[(index + 1) % 4] - 1);

    count += Math.trunc((corner * (corner + 1)) / 2) - over * over;
  }

  return count;
}

function main() {
  let low = -1;
  let high = 100000;

  while (high - low > 1) {
    const middle = Math.trunc((low + high) / 2);

    if (lit(middle) >= wanted) {
      high = middle;
    } else {
      low = middle;
    }
  }

  console.log(high);
}

main();
