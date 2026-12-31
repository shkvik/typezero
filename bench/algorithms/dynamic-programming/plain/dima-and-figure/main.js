import { readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [rows, columns] = readPair();
const width = columns + 2;

class Sums {
  constructor(values) {
    this.cells = new Array(width * width).fill(0);

    for (let left = 1; left <= columns; left++) {
      let line = 0;

      for (let right = 1; right <= columns; right++) {
        const cell = left * width + right;

        line += values[cell];
        this.cells[cell] = (this.cells[cell - width] + line) % kModulo;
      }
    }
  }

  of(left1, left2, right1, right2) {
    if (left1 > left2 || right1 > right2) {
      return 0;
    }

    const low = (left1 - 1) * width;
    const high = left2 * width;

    return (
      this.cells[high + right2] -
      this.cells[high + right1 - 1] -
      this.cells[low + right2] +
      this.cells[low + right1 - 1]
    );
  }
}

function main() {
  let wide = new Array(width * width).fill(0);
  let leftIn = new Array(width * width).fill(0);
  let rightIn = new Array(width * width).fill(0);
  let narrow = new Array(width * width).fill(0);
  let total = 0;

  for (let row = 0; row < rows; row++) {
    const both = new Sums(wide);
    const left = new Sums(leftIn);
    const right = new Sums(rightIn);
    const none = new Sums(narrow);

    wide = new Array(width * width).fill(0);
    leftIn = new Array(width * width).fill(0);
    rightIn = new Array(width * width).fill(0);
    narrow = new Array(width * width).fill(0);

    for (let l = 1; l <= columns; l++) {
      for (let r = l; r <= columns; r++) {
        const cell = l * width + r;
        const first = 1 + both.of(l, r, l, r);
        const second = left.of(1, l, l, r) + both.of(1, l - 1, l, r);
        const third =
          right.of(l, r, r, columns) + both.of(l, r, r + 1, columns);
        const fourth =
          none.of(1, l, r, columns) +
          right.of(1, l - 1, r, columns) +
          left.of(1, l, r + 1, columns) +
          both.of(1, l - 1, r + 1, columns);

        wide[cell] = ((first % kModulo) + kModulo) % kModulo;
        leftIn[cell] = ((second % kModulo) + kModulo) % kModulo;
        rightIn[cell] = ((third % kModulo) + kModulo) % kModulo;
        narrow[cell] = ((fourth % kModulo) + kModulo) % kModulo;
        total += first + second + third + fourth;
        total %= kModulo;
      }
    }
  }

  console.log((total + kModulo) % kModulo);
}

main();
