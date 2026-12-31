import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [rows, columns, colors] = readTriple();
const factorials = new Factorials(Math.max(rows, colors), kModulo);

function colorings() {
  if (columns === 1) {
    return power(colors, rows, kModulo);
  }

  const middles = [];
  const most = Math.min(rows, colors);
  let total = 0;

  for (let count = 0; count <= most; count++) {
    middles.push(power(count, rows * (columns - 2), kModulo));
  }

  for (let count = 1; count <= most; count++) {
    let onto = 0;

    for (let used = 0; used <= count; used++) {
      const chosen = factorials.choose(count, used);
      const part = multiply(chosen, power(used, rows, kModulo), kModulo);

      onto += (count - used) % 2 === 0 ? part : kModulo - part;
    }

    onto %= kModulo;

    let pairs = 0;

    for (let shared = 0; shared <= count; shared++) {
      const own = count - shared;

      if (count + own > colors) {
        continue;
      }

      const first = factorials.choose(count, shared);
      const second = factorials.choose(colors - count, own);
      const ways = multiply(first, second, kModulo);

      pairs = (pairs + multiply(ways, middles[shared], kModulo)) % kModulo;
    }

    const sides = multiply(multiply(onto, onto, kModulo), pairs, kModulo);

    total =
      (total + multiply(sides, factorials.choose(colors, count), kModulo)) %
      kModulo;
  }

  return total;
}

console.log(colorings());
