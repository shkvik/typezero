import { multiply, power, readInts, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, steps] = readPair();
const numbers = readInts();
const noughts = numbers.filter((number) => number === 0).length;
const ones = size - noughts;
const most = Math.min(noughts, ones);
const width = most + 1;

function product(one, other) {
  const result = new Array(width * width).fill(0);

  for (let row = 0; row < width; row++) {
    for (let middle = 0; middle < width; middle++) {
      const value = one[row * width + middle];

      for (let column = 0; column < width; column++) {
        const cell = row * width + column;
        const sum =
          result[cell] +
          multiply(
            value,
            other[multiply(middle, width, kModulo) + column],
            kModulo,
          );

        result[cell] = sum % kModulo;
      }
    }
  }

  return result;
}

const all = Math.trunc((size * (size - 1)) / 2);
const share = power(all, kModulo - 2, kModulo);

function main() {
  let square = new Array(width * width).fill(0);
  let result = new Array(width * width).fill(0);

  for (let wrong = 0; wrong <= most; wrong++) {
    const worse = (noughts - wrong) * (ones - wrong);
    const better = wrong * wrong;
    const cell = wrong * width + wrong;

    result[cell] = 1;
    square[cell] = multiply(all - worse - better, share, kModulo);

    if (wrong < most) {
      square[cell + 1] = multiply(worse, share, kModulo);
    }

    if (wrong > 0) {
      square[cell - 1] = multiply(better, share, kModulo);
    }
  }

  for (let left = steps; left > 0; left = Math.trunc(left / 2)) {
    if (left % 2 === 1) {
      result = product(result, square);
    }

    square = product(square, square);
  }

  const start = numbers
    .slice(0, noughts)
    .filter((number) => number === 1).length;

  console.log(result[start * width]);
}

main();
