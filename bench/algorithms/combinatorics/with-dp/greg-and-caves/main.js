import { Table, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [rows, columns] = readPair();
const shapes = new Table(rows + 2, columns + 1, 0);

for (let height = 1; height <= rows; height++) {
  let sum = 0;
  let double = 0;

  for (let width = 2; width <= columns; width++) {
    sum = (sum + shapes.get(height - 1, width)) % kModulo;
    double = (double + sum) % kModulo;
    shapes.set(height, width, (double + 1) % kModulo);
  }
}

function main() {
  let total = 0;

  for (let row = 1; row <= rows; row++) {
    for (let width = 2; width <= columns; width++) {
      const below =
        shapes.get(rows - row + 1, width) -
        shapes.get(rows - row, width) +
        kModulo;
      const own = multiply(shapes.get(row, width), below % kModulo, kModulo);

      total = (total + multiply(own, columns - width + 1, kModulo)) % kModulo;
    }
  }

  console.log(total);
}

main();
