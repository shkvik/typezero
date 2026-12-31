import {
  Factorials,
  multiply,
  power,
  readInt,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const size = readInt();
const factorials = new Factorials(size, kModulo);

function main() {
  let lines = 0;
  let crossed = 0;
  let row = 1;

  for (let left = 0; left < size; left++) {
    const taken = size - left;
    const ways = factorials.choose(size, taken);
    const sign = taken % 2 === 1 ? ways : kModulo - ways;
    const free = power(row, size, kModulo);
    const own = multiply(free, power(3, taken, kModulo), kModulo);
    const mixed = power(row - 1 + kModulo, size, kModulo) - free + kModulo;

    lines = (lines + multiply(sign, own, kModulo)) % kModulo;
    crossed = (crossed + multiply(sign, mixed % kModulo, kModulo)) % kModulo;
    row = (row * 3) % kModulo;
  }

  console.log((2 * lines + 3 * crossed) % kModulo);
}

main();
