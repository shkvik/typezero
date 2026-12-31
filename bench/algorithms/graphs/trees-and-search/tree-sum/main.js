import { multiply, power, readInt } from "../../../shared/shared.js";

const kModulo = 998244353;

function solve(count) {
  if (count % 2 === 1) {
    return 0;
  }

  const factorials = [1];
  const inverses = new Array(count + 1).fill(0);

  for (let index = 1; index <= count; index++) {
    factorials.push(multiply(factorials[index - 1], index, kModulo));
  }

  inverses[count] = power(factorials[count], kModulo - 2, kModulo);

  for (let index = count; index > 0; index--) {
    inverses[index - 1] = multiply(inverses[index], index, kModulo);
  }

  const trees = factorials.map((_, size) => power(size, size - 1, kModulo));
  let total = 0;

  for (let size = 1; size < count; size++) {
    const ways = multiply(
      multiply(factorials[count - 2], inverses[size - 1], kModulo),
      inverses[count - size - 1],
      kModulo,
    );
    const pairs = multiply(trees[size], trees[count - size], kModulo);
    const sign = size % 2 === 0 ? 1 : -1;

    total =
      (total +
        multiply(sign, multiply(ways, pairs, kModulo), kModulo) +
        kModulo) %
      kModulo;
  }

  return total;
}

console.log(solve(readInt()));
