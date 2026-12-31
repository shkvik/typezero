import { multiply, power, readInt, readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const tests = readInt();
const share = power(100, kModulo - 2, kModulo);

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

for (let test = 0; test < tests; test++) {
  const [n = 2, m = 2, startRow = 1, startColumn = 1, ...rest] = readInts();
  const [dirtRow = 1, dirtColumn = 1, chance = 1] = rest;
  const missed = multiply(100 - chance, share, kModulo);
  const first = 2 * (n - 1);
  const second = 2 * (m - 1);
  const period =
    Math.trunc(first / Math.max(1, common(first, second))) * second;
  let row = startRow;
  let column = startColumn;
  let stepRow = 1;
  let stepColumn = 1;
  let product = 1;
  let sum = 0;

  for (let second = 0; second < period; second++) {
    if (row === dirtRow || column === dirtColumn) {
      product = multiply(product, missed, kModulo);
    }

    sum = (sum + product) % kModulo;

    if (row + stepRow < 1 || row + stepRow > n) {
      stepRow = -stepRow;
    }

    if (column + stepColumn < 1 || column + stepColumn > m) {
      stepColumn = -stepColumn;
    }

    row += stepRow;
    column += stepColumn;
  }

  const under = power((1 - product + kModulo) % kModulo, kModulo - 2, kModulo);

  console.log(multiply(sum, under, kModulo));
}
