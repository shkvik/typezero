import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [rows, columns] = readPair();
const factorials = new Factorials(rows + columns + 5, kModulo);

function tips(height, end) {
  const left = factorials.choose(end + height - 1, height);
  const right = factorials.choose(columns - end + height - 1, height - 1);

  return multiply(left, right, kModulo);
}

function main() {
  let total = 0;

  for (let height = 1; height < rows; height++) {
    let sum = 0;

    for (let start = 2; start <= columns; start++) {
      sum = (sum + tips(height, start - 1)) % kModulo;
      total =
        (total +
          multiply(sum, tips(rows - height, columns - start + 1), kModulo)) %
        kModulo;
    }
  }

  for (let border = 1; border < columns; border++) {
    const other = columns - border;
    const part = (width, height) => {
      const own = factorials.choose(width + height - 1, height);
      const rest = factorials.choose(
        width + rows - height - 1,
        rows - height - 1,
      );

      return multiply(own, rest, kModulo);
    };
    let sum = 0;

    for (let height = 2; height < rows; height++) {
      sum = (sum + part(other, rows - height + 1)) % kModulo;
      total = (total + multiply(part(border, height), sum, kModulo)) % kModulo;
    }
  }

  console.log((2 * total) % kModulo);
}

main();
