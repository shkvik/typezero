import { minBig, readBigTriple } from "../../shared/shared.js";

const [rows, columns, place] = readBigTriple();

function notAbove(value) {
  let count = 0n;

  for (let row = 1n; row <= rows; row++) {
    count += minBig(columns, value / row);
  }

  return count;
}

function valueAt() {
  let low = 1n;
  let high = rows * columns;

  while (low < high) {
    const middle = (low + high) >> 1n;

    if (notAbove(middle) >= place) {
      high = middle;
    } else {
      low = middle + 1n;
    }
  }

  return low;
}

console.log(String(valueAt()));
