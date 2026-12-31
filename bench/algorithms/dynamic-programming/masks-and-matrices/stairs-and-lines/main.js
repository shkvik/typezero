import { multiply, readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const widths = readInts();

function product(one, other, size) {
  const result = new Array(size * size).fill(0);

  for (let row = 0; row < size; row++) {
    for (let middle = 0; middle < size; middle++) {
      const value = one[row * size + middle];

      if (value === 0) {
        continue;
      }

      for (let column = 0; column < size; column++) {
        const cell = row * size + column;
        const sum =
          result[cell] +
          multiply(
            value,
            other[multiply(middle, size, kModulo) + column],
            kModulo,
          );

        result[cell] = sum % kModulo;
      }
    }
  }

  return result;
}

function ways(both, height) {
  let free = 0;
  let painted = 1;

  for (let row = 0; row < height; row++) {
    const isClosed = ((both >> row) & 1) === 1;
    const nextFree = row === height - 1 ? 0 : free + painted;

    painted = isClosed ? free : free + painted;
    free = nextFree;
  }

  return painted;
}

function main() {
  let counts = [1];

  for (const [index, width] of widths.entries()) {
    const height = index + 1;
    const size = 1 << height;
    let row = new Array(size).fill(0);

    for (const [mask, count] of counts.entries()) {
      row[mask | Math.trunc(size / 2)] = count;
    }

    let square = new Array(size * size).fill(0);

    for (let left = 0; left < size; left++) {
      for (let right = 0; right < size; right++) {
        square[left * size + right] = ways(left & right, height);
      }
    }

    for (let rest = width; rest > 0; rest = Math.trunc(rest / 2)) {
      if (rest % 2 === 1) {
        const next = new Array(size).fill(0);

        for (const [left, count] of row.entries()) {
          for (let right = 0; right < size; right++) {
            const sum =
              next[right] +
              multiply(
                count,
                square[multiply(left, size, kModulo) + right],
                kModulo,
              );

            next[right] = sum % kModulo;
          }
        }

        row = next;
      }

      if (rest > 1) {
        square = product(square, square, size);
      }
    }

    counts = row;
  }

  console.log(counts[counts.length - 1]);
}

main();
