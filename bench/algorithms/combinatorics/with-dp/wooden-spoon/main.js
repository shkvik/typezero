import { Factorials, multiply, readInt } from "../../../shared/shared.js";

const kModulo = 998244353;
const height = readInt();
const size = 1 << height;
const factorials = new Factorials(size, kModulo);

function main() {
  let sums = new Array(size + 1).fill(1);

  for (let level = height; level >= 1; level--) {
    const half = 1 << (level - 1);
    const orders = (2 * factorials.of(half)) % kModulo;
    const next = [0];

    for (let player = 1; player <= size; player++) {
      const free = size - player - half;
      const others = free >= 0 ? factorials.choose(free, half - 1) : 0;
      const own = multiply(others, orders, kModulo);
      const sum = next[player - 1] + multiply(own, sums[player - 1], kModulo);

      next.push(sum % kModulo);
    }

    sums = next;
  }

  const answers = [];

  for (let player = 1; player <= size; player++) {
    answers.push(sums[player - 1]);
  }

  console.log(answers.join("\n"));
}

main();
