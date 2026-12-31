import {
  Factorials,
  multiply,
  power,
  readInt,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const [rows, columns] = readPair();
const [a, b] = readPair();
const days = readInt();
const chance = multiply(a, power(b, kModulo - 2, kModulo), kModulo);
const rest = (1 - chance + kModulo) % kModulo;
const factorials = new Factorials(days, kModulo);
const lost = [];

for (let count = 0; count < columns; count++) {
  const ways = factorials.choose(days, count);
  const hit = multiply(ways, power(chance, count, kModulo), kModulo);
  const left = count <= days ? power(rest, days - count, kModulo) : 0;

  lost.push(multiply(hit, left, kModulo));
}

const sums = [0];

for (const [index, value] of lost.entries()) {
  sums.push((sums[index] + value) % kModulo);
}

function main() {
  let before = new Array(columns + 1).fill(0);

  before[columns] = 1;

  for (let row = 0; row < rows; row++) {
    const now = [0];
    const total = before[columns];
    let cut = 0;

    for (let right = 1; right <= columns; right++) {
      cut =
        (cut + multiply(lost[right - 1], before[right - 1], kModulo)) % kModulo;

      const near = (total - before[columns - right] + kModulo) % kModulo;
      const inside =
        (multiply(near, sums[right], kModulo) - cut + kModulo) % kModulo;
      const value = multiply(lost[columns - right], inside, kModulo);

      now.push((now[right - 1] + value) % kModulo);
    }

    before = now;
  }

  console.log(before[columns]);
}

main();
