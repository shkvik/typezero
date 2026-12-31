import { Table, multiply, power, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [wanted, first, second] = readTriple();
const share = power(first + second, kModulo - 2, kModulo);
const chanceA = multiply(first, share, kModulo);
const chanceB = multiply(second, share, kModulo);
const ratio = multiply(first, power(second, kModulo - 2, kModulo), kModulo);
const expected = new Table(wanted + 1, wanted + 1, 0);

for (let letters = wanted; letters >= 1; letters--) {
  for (let pairs = wanted; pairs >= 0; pairs--) {
    if (letters + pairs >= wanted) {
      expected.set(letters, pairs, (letters + pairs + ratio) % kModulo);
    } else {
      const own =
        multiply(chanceA, expected.get(letters + 1, pairs), kModulo) +
        multiply(chanceB, expected.get(letters, pairs + letters), kModulo);

      expected.set(letters, pairs, own % kModulo);
    }
  }
}

console.log(expected.get(1, 0));
