import { multiply, readInt } from "../../shared/shared.js";

const kModulo = 998244353;
const size = readInt();
const taken = [1];
const counts = [];

for (let index = 1; index <= size; index++) {
  taken.push(multiply(taken[index - 1], size - index + 1, kModulo));
}

const all = taken[size];
const length = multiply(all, size, kModulo);
const half = Math.trunc((kModulo + 1) / 2);

function main() {
  let answer = multiply(multiply(length, length + 1, kModulo), half, kModulo);

  for (let common = 0; common <= size - 2; common++) {
    const before = common > 0 ? 2 * taken[common - 1] : 0;
    const count = taken[common + 1] - taken[common] + before + kModulo;

    counts.push(count % kModulo);
    answer -= multiply(common, count % kModulo, kModulo);
  }

  answer -= multiply(size - 1, all, kModulo);

  for (const [index, count] of counts.entries()) {
    const own = all - count - (index === 0 ? 1 : 0) + kModulo;

    answer -= multiply(size + index, own % kModulo, kModulo);
  }

  console.log(((answer % kModulo) + kModulo) % kModulo);
}

main();
