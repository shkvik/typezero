import { multiply, power, readInt } from "../../../shared/shared.js";

const kModulo = 998244353;
const kHalf = Math.trunc((kModulo + 1) / 2);
const kSixth = power(6, kModulo - 2, kModulo);
const depth = readInt();
const trees = [1];
const sums = [1];

function pairs(count) {
  return multiply(multiply(count, count + 1, kModulo), kHalf, kModulo);
}

function triples(count) {
  const first = multiply(count, count + 1, kModulo);

  return multiply(multiply(first, count + 2, kModulo), kSixth, kModulo);
}

for (let level = 1; level <= depth; level++) {
  const last = trees[level - 1];
  const small = level > 1 ? sums[level - 2] : 0;
  const own = (last + multiply(last, small, kModulo) + pairs(last)) % kModulo;

  trees.push(own);
  sums.push((sums[level - 1] + own) % kModulo);
}

const last = trees[depth - 1];
const small = depth > 1 ? sums[depth - 2] : 0;
const three =
  (triples(last) +
    multiply(pairs(last), small, kModulo) +
    multiply(last, pairs(small), kModulo)) %
  kModulo;

function main() {
  let answer = 2 * (trees[depth] + three) - 1;

  for (let level = 1; level < depth; level++) {
    const split = trees[level] - trees[level - 1] + kModulo;
    const other = trees[depth - 1 - level] - 1 + kModulo;

    answer =
      (answer + multiply(split % kModulo, other % kModulo, kModulo)) % kModulo;
  }

  console.log(answer % kModulo);
}

main();
