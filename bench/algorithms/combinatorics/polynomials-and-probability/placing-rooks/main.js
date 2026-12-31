import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [size, pairs] = readPair();
const factorials = new Factorials(size, kModulo);

if (pairs >= size) {
  console.log(0);
} else if (pairs === 0) {
  console.log(factorials.of(size));
} else {
  const rows = size - pairs;
  let onto = 0;

  for (let free = 0; free < rows; free++) {
    const chosen = factorials.choose(rows, free);
    const ways = multiply(chosen, power(rows - free, size, kModulo), kModulo);

    onto += free % 2 === 0 ? ways : kModulo - ways;
  }

  const lines = (2 * factorials.choose(size, rows)) % kModulo;

  console.log(multiply(lines, onto % kModulo, kModulo));
}
