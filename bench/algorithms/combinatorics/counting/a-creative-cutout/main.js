import { multiply, power, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;
const kHalf = Math.trunc((kModulo + 1) / 2);
const kSixth = power(6, kModulo - 2, kModulo);
const most = readInt();
const times = (a, b) => multiply(a % kModulo, b % kModulo, kModulo);
const last = most % kModulo;
const ones = times(times(last, last + 1), kHalf);
const squares = times(times(last, last + 1), times(2 * last + 1, kSixth));
const base = (times(last + 1, ones) - squares + kModulo) % kModulo;
const sums2 = [0];
const sums4 = [0];
const sums6 = [0];

for (let y = 1; y * y <= most; y++) {
  const square = multiply(y, y, kModulo);
  const fourth = multiply(square, square, kModulo);

  sums2.push((sums2[y - 1] + 2 * square) % kModulo);
  sums4.push((sums4[y - 1] + 2 * fourth) % kModulo);
  sums6.push((sums6[y - 1] + 2 * multiply(fourth, square, kModulo)) % kModulo);
}

function main() {
  let y = sums2.length - 1;
  let total = 0;

  for (let x = 0; x * x <= most; x++) {
    while (x * x + y * y > most) {
      y--;
    }

    const x2 = multiply(x, x, kModulo);
    const x4 = multiply(x2, x2, kModulo);
    const x6 = multiply(x4, x2, kModulo);
    const count = 2 * y + 1;
    const y2 = sums2[y];
    const y4 = sums4[y];
    const first = (multiply(x2, count, kModulo) + y2) % kModulo;
    const second =
      (multiply(x4, count, kModulo) + 2 * multiply(x2, y2, kModulo) + y4) %
      kModulo;
    const third =
      (multiply(x6, count, kModulo) +
        3 * multiply(x4, y2, kModulo) +
        3 * multiply(x2, y4, kModulo) +
        sums6[y]) %
      kModulo;
    const lines = times(times(last + 1, second - first + kModulo), kHalf);
    const cubes = times(2 * third + 3 * (kModulo - second) + first, kSixth);
    const own =
      (multiply(base, count, kModulo) - lines + cubes + kModulo) % kModulo;

    total = (total + (x === 0 ? own : 2 * own)) % kModulo;
  }

  console.log(total);
}

main();
