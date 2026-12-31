import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const size = readInt();

function count(row, columns, sums) {
  if (row >= size) {
    return 1;
  }

  let total = 0;

  for (let column = 0; column < size; column++) {
    const own = 1 << column;
    const sum = row + column;
    const place = 1 << (sum >= size ? sum - size : sum);

    if ((columns & own) === 0 && (sums & place) === 0) {
      total += count(row + 1, columns | own, sums | place);
    }
  }

  return total;
}

function answer() {
  if (size % 2 === 0) {
    return 0;
  }

  let result = multiply(count(1, 1, 1), size, kModulo);

  for (let factor = 2; factor <= size; factor++) {
    result = multiply(result, factor, kModulo);
  }

  return result;
}

console.log(answer());
